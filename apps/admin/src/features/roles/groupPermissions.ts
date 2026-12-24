import type { PermissionDef } from '../../api/admin';

/** Groups `resource:action` codes by resource for the permission matrix. */
export function groupPermissions(permissions: PermissionDef[]) {
  const groups = new Map<string, string[]>();
  for (const p of permissions) {
    const [resource] = p.code.split(':');
    groups.set(resource, [...(groups.get(resource) ?? []), p.code]);
  }
  return [...groups.entries()].sort(([a], [b]) => a.localeCompare(b));
}
