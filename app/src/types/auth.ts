/**
 * Permission codes mirrored from the backend `PERMISSIONS.code` catalog.
 * The backend is the source of truth and enforces every action;
 * the app uses these codes strictly for UI visibility and navigation UX.
 */
export type PermissionCode =
  | 'payments:read'
  | 'payments:create'
  | 'quotes:create'
  | 'conversions:read'
  | 'crypto_transfers:create'
  | 'refunds:create'
  | 'disputes:manage'
  | 'payouts:create'
  | 'customers:read'
  | 'customers:write'
  | 'wallets:manage'
  | 'api_keys:manage'
  | 'team:invite'
  | 'roles:manage'
  | 'audit_logs:read'
  | (string & {});

export interface AuthUser {
  id: string;
  fullName: string;
  email: string;
}

export interface AuthOrganization {
  id: string;
  name: string;
  legalName?: string;
  status: string;
}

export interface AuthRole {
  id: string;
  name: string;
  isSystem: boolean;
}

/**
 * Payload returned by `GET /me` (or `GET /auth/session`) for the active session
 * and selected organization (`SESSIONS` + `USER_ORGANIZATION` + `ROLES` + `PERMISSIONS`).
 */
export interface SessionContextPayload {
  user: AuthUser;
  organization: AuthOrganization;
  organizations: AuthOrganization[];
  role: AuthRole;
  permissions: PermissionCode[];
}

export interface LoginCredentials {
  email: string;
  password: string;
  organizationId?: string;
}

export interface LoginResponse {
  token: string;
  session: SessionContextPayload;
}
