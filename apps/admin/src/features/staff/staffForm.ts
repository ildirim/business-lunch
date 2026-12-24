import { z } from 'zod';
import type { staffApi } from '../../api/catalog';
import { optionalEmail, phone } from '../../lib/forms';

export const staffSchema = z.object({
  fullName: z.string().trim().min(2).max(200),
  phone: phone(),
  email: optionalEmail(),
  role: z.enum(['OWNER', 'MANAGER', 'CASHIER']),
  status: z.enum(['ACTIVE', 'SUSPENDED', 'DISABLED']),
  branchIds: z.array(z.string()).min(1, 'Assign at least one branch'),
  password: z.string(),
});
export type StaffValues = z.infer<typeof staffSchema>;

/** POST /admin/branches/:branchId/staff: the first selected branch in the path, the others as additionalBranchIds. */
export function toStaffCreate(v: StaffValues): { branchId: string; body: Parameters<typeof staffApi.create>[1] } {
  const [first, ...rest] = v.branchIds;
  return { branchId: first, body: { fullName: v.fullName, phone: v.phone, email: v.email || undefined, role: v.role, password: v.password, additionalBranchIds: rest } };
}
