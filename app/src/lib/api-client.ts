import type {
  LoginCredentials,
  LoginResponse,
  SessionContextPayload,
} from '@/types/auth';

export class ApiError extends Error {
  status: number;
  code?: string;

  constructor(message: string, status: number, code?: string) {
    super(message);
    this.name = 'ApiError';
    this.status = status;
    this.code = code;
  }
}

interface AuthCallbacks {
  getToken: () => string | null;
  getOrganizationId: () => string | null;
  onUnauthorized: () => void;
  onForbidden: () => void;
}

let callbacks: AuthCallbacks = {
  getToken: () => null,
  getOrganizationId: () => null,
  onUnauthorized: () => {},
  onForbidden: () => {},
};

/**
 * Connects the HTTP client to the active `SessionProvider` so `401` and `403`
 * responses automatically sync session and permission state across the app.
 */
export function configureApiAuth(nextCallbacks: AuthCallbacks) {
  callbacks = nextCallbacks;
}

const API_BASE_URL = process.env.EXPO_PUBLIC_API_URL?.replace(/\/+$/, '') ?? '';

export function isDemoApiMode(): boolean {
  return API_BASE_URL.length === 0;
}

/**
 * Fallback used only when `EXPO_PUBLIC_API_URL` is not configured yet.
 * Replace by setting `EXPO_PUBLIC_API_URL` in `.env` pointing to your backend.
 */
function buildDemoSession(
  email = 'demo@stableway.app',
  organizationId = 'org-stableway-br',
): SessionContextPayload {
  const organizations = [
    {
      id: 'org-stableway-br',
      name: 'StableWay Brasil',
      legalName: 'StableWay Pagamentos Ltda.',
      status: 'active',
    },
    {
      id: 'org-stableway-ops',
      name: 'StableWay Treasury',
      legalName: 'StableWay Treasury Services',
      status: 'active',
    },
  ];

  const activeOrg =
    organizations.find((org) => org.id === organizationId) ?? organizations[0];
  const isTreasuryOrg = activeOrg.id === 'org-stableway-ops';

  return {
    user: {
      id: 'user-demo-1',
      fullName: email.split('@')[0] || 'Demo User',
      email,
    },
    organization: activeOrg,
    organizations,
    role: isTreasuryOrg
      ? { id: 'role-viewer', name: 'Viewer', isSystem: true }
      : { id: 'role-operator', name: 'Operator', isSystem: true },
    permissions: isTreasuryOrg
      ? ['payments:read', 'conversions:read', 'customers:read']
      : [
          'payments:read',
          'payments:create',
          'quotes:create',
          'conversions:read',
          'crypto_transfers:create',
          'customers:read',
          'wallets:manage',
        ],
  };
}

export async function apiRequest<T>(
  path: string,
  init: RequestInit = {},
): Promise<T> {
  if (isDemoApiMode()) {
    throw new ApiError(
      'EXPO_PUBLIC_API_URL is not configured for general API requests.',
      503,
      'API_NOT_CONFIGURED',
    );
  }

  const headers = new Headers(init.headers);
  if (!headers.has('Content-Type') && init.body) {
    headers.set('Content-Type', 'application/json');
  }

  const token = callbacks.getToken();
  if (token) {
    headers.set('Authorization', `Bearer ${token}`);
  }

  const organizationId = callbacks.getOrganizationId();
  if (organizationId) {
    headers.set('X-Organization-Id', organizationId);
  }

  const response = await fetch(`${API_BASE_URL}${path}`, {
    ...init,
    headers,
  });

  if (response.status === 401) {
    callbacks.onUnauthorized();
  } else if (response.status === 403) {
    // Permissions may have changed on the server; trigger `/me` refresh.
    callbacks.onForbidden();
  }

  if (!response.ok) {
    let message = `Request failed with status ${response.status}`;
    let code: string | undefined;
    try {
      const payload = (await response.json()) as {
        message?: string;
        code?: string;
      };
      if (payload?.message) {
        message = payload.message;
      }
      if (payload?.code) {
        code = payload.code;
      }
    } catch {
      // Ignore non-JSON error responses.
    }
    throw new ApiError(message, response.status, code);
  }

  if (response.status === 204) {
    return undefined as T;
  }

  return (await response.json()) as T;
}

export const authApi = {
  async login(credentials: LoginCredentials): Promise<LoginResponse> {
    if (isDemoApiMode()) {
      return {
        token: 'demo-session-token',
        session: buildDemoSession(credentials.email, credentials.organizationId),
      };
    }

    return apiRequest<LoginResponse>('/auth/login', {
      method: 'POST',
      body: JSON.stringify(credentials),
    });
  },

  async fetchSession(organizationId?: string | null): Promise<SessionContextPayload> {
    if (isDemoApiMode()) {
      return buildDemoSession(undefined, organizationId ?? undefined);
    }

    return apiRequest<SessionContextPayload>('/me', {
      headers: organizationId
        ? { 'X-Organization-Id': organizationId }
        : undefined,
    });
  },

  async logout(): Promise<void> {
    if (isDemoApiMode()) {
      return;
    }

    try {
      await apiRequest<void>('/auth/logout', { method: 'POST' });
    } catch {
      // Clear local session even if the server session was already revoked.
    }
  },
};
