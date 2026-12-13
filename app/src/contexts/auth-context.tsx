import {
  createContext,
  use,
  useCallback,
  useEffect,
  useMemo,
  useRef,
  useState,
  type PropsWithChildren,
} from 'react';

import { authApi, configureApiAuth } from '@/lib/api-client';
import { getSecureItemAsync, setSecureItemAsync } from '@/lib/storage';
import type {
  AuthOrganization,
  AuthRole,
  AuthUser,
  LoginCredentials,
  PermissionCode,
  SessionContextPayload,
} from '@/types/auth';

const TOKEN_STORAGE_KEY = 'stableway.session_token';
const ORG_STORAGE_KEY = 'stableway.organization_id';

interface AuthContextValue {
  isLoading: boolean;
  isAuthenticated: boolean;
  token: string | null;
  user: AuthUser | null;
  organization: AuthOrganization | null;
  organizations: AuthOrganization[];
  role: AuthRole | null;
  permissions: PermissionCode[];
  signIn: (credentials: LoginCredentials) => Promise<void>;
  signOut: () => Promise<void>;
  refreshSession: () => Promise<void>;
  switchOrganization: (organizationId: string) => Promise<void>;
  can: (permission: PermissionCode) => boolean;
  canAny: (permissions: PermissionCode[]) => boolean;
  canAll: (permissions: PermissionCode[]) => boolean;
}

const AuthContext = createContext<AuthContextValue | null>(null);

export function SessionProvider({ children }: PropsWithChildren) {
  const [isLoading, setIsLoading] = useState(true);
  const [token, setToken] = useState<string | null>(null);
  const [sessionData, setSessionData] = useState<SessionContextPayload | null>(
    null,
  );

  const tokenRef = useRef<string | null>(null);
  const orgIdRef = useRef<string | null>(null);
  const refreshingRef = useRef(false);

  const clearSessionState = useCallback(async () => {
    tokenRef.current = null;
    orgIdRef.current = null;
    setToken(null);
    setSessionData(null);
    await Promise.all([
      setSecureItemAsync(TOKEN_STORAGE_KEY, null),
      setSecureItemAsync(ORG_STORAGE_KEY, null),
    ]);
  }, []);

  const applySessionPayload = useCallback(
    async (nextToken: string, payload: SessionContextPayload) => {
      tokenRef.current = nextToken;
      orgIdRef.current = payload.organization.id;
      setToken(nextToken);
      setSessionData(payload);
      await Promise.all([
        setSecureItemAsync(TOKEN_STORAGE_KEY, nextToken),
        setSecureItemAsync(ORG_STORAGE_KEY, payload.organization.id),
      ]);
    },
    [],
  );

  const refreshSession = useCallback(async () => {
    const activeToken = tokenRef.current;
    if (!activeToken || refreshingRef.current) {
      return;
    }

    refreshingRef.current = true;
    try {
      const payload = await authApi.fetchSession(orgIdRef.current);
      await applySessionPayload(activeToken, payload);
    } catch {
      await clearSessionState();
    } finally {
      refreshingRef.current = false;
    }
  }, [applySessionPayload, clearSessionState]);

  useEffect(() => {
    configureApiAuth({
      getToken: () => tokenRef.current,
      getOrganizationId: () => orgIdRef.current,
      onUnauthorized: () => {
        void clearSessionState();
      },
      onForbidden: () => {
        void refreshSession();
      },
    });
  }, [clearSessionState, refreshSession]);

  useEffect(() => {
    let active = true;

    async function hydrateSession() {
      try {
        const [storedToken, storedOrgId] = await Promise.all([
          getSecureItemAsync(TOKEN_STORAGE_KEY),
          getSecureItemAsync(ORG_STORAGE_KEY),
        ]);

        if (!active) {
          return;
        }

        if (!storedToken) {
          return;
        }

        tokenRef.current = storedToken;
        orgIdRef.current = storedOrgId;

        const payload = await authApi.fetchSession(storedOrgId);
        if (!active) {
          return;
        }

        await applySessionPayload(storedToken, payload);
      } catch {
        if (active) {
          await clearSessionState();
        }
      } finally {
        if (active) {
          setIsLoading(false);
        }
      }
    }

    void hydrateSession();

    return () => {
      active = false;
    };
  }, [applySessionPayload, clearSessionState]);

  const signIn = useCallback(
    async (credentials: LoginCredentials) => {
      const result = await authApi.login(credentials);
      await applySessionPayload(result.token, result.session);
    },
    [applySessionPayload],
  );

  const signOut = useCallback(async () => {
    await authApi.logout();
    await clearSessionState();
  }, [clearSessionState]);

  const switchOrganization = useCallback(
    async (organizationId: string) => {
      const activeToken = tokenRef.current;
      if (!activeToken) {
        return;
      }

      orgIdRef.current = organizationId;
      const payload = await authApi.fetchSession(organizationId);
      await applySessionPayload(activeToken, payload);
    },
    [applySessionPayload],
  );

  const permissions = useMemo(
    () => sessionData?.permissions ?? [],
    [sessionData],
  );

  const permissionSet = useMemo(() => new Set(permissions), [permissions]);

  const can = useCallback(
    (permission: PermissionCode) => permissionSet.has(permission),
    [permissionSet],
  );

  const canAny = useCallback(
    (required: PermissionCode[]) =>
      required.some((permission) => permissionSet.has(permission)),
    [permissionSet],
  );

  const canAll = useCallback(
    (required: PermissionCode[]) =>
      required.every((permission) => permissionSet.has(permission)),
    [permissionSet],
  );

  const value = useMemo<AuthContextValue>(
    () => ({
      isLoading,
      isAuthenticated: Boolean(token && sessionData),
      token,
      user: sessionData?.user ?? null,
      organization: sessionData?.organization ?? null,
      organizations: sessionData?.organizations ?? [],
      role: sessionData?.role ?? null,
      permissions,
      signIn,
      signOut,
      refreshSession,
      switchOrganization,
      can,
      canAny,
      canAll,
    }),
    [
      isLoading,
      token,
      sessionData,
      permissions,
      signIn,
      signOut,
      refreshSession,
      switchOrganization,
      can,
      canAny,
      canAll,
    ],
  );

  return <AuthContext value={value}>{children}</AuthContext>;
}

export function useSession(): AuthContextValue {
  const value = use(AuthContext);
  if (!value) {
    throw new Error('useSession must be used inside <SessionProvider />');
  }
  return value;
}

export function usePermission() {
  const { role, permissions, can, canAny, canAll, refreshSession } =
    useSession();
  return { role, permissions, can, canAny, canAll, refreshSession };
}
