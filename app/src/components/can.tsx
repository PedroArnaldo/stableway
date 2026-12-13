import type { ReactNode } from 'react';

import { usePermission } from '@/contexts/auth-context';
import type { PermissionCode } from '@/types/auth';

interface CanProps {
  permission?: PermissionCode;
  anyOf?: PermissionCode[];
  allOf?: PermissionCode[];
  fallback?: ReactNode;
  children: ReactNode;
}

/**
 * UI-only permission guard based on `PERMISSIONS.code` returned by the API.
 * Always enforce the same permission checks on the backend.
 */
export function Can({
  permission,
  anyOf,
  allOf,
  fallback = null,
  children,
}: CanProps) {
  const { can, canAny, canAll } = usePermission();

  let allowed = true;
  if (permission) {
    allowed = allowed && can(permission);
  }
  if (anyOf && anyOf.length > 0) {
    allowed = allowed && canAny(anyOf);
  }
  if (allOf && allOf.length > 0) {
    allowed = allowed && canAll(allOf);
  }

  return allowed ? <>{children}</> : <>{fallback}</>;
}
