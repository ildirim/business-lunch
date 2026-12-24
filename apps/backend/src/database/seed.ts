/**
 * Idempotent seed.
 *  1. Syncs the permission catalog and the system admin roles (SUPER_ADMIN, ADMIN,
 *     RESTAURANT_MANAGER, SUPPORT); retires system roles that no longer exist when unassigned.
 *  2. Creates the first super administrator from SEED_ADMIN_EMAIL / SEED_ADMIN_PASSWORD when no
 *     administrator exists yet.
 *  3. With SEED_DEMO_DATA=true, creates a demo catalogue (restaurants, branches, menus, plans, a
 *     promo code, a verified company with billing account, staff and a subscriber) once, all
 *     sharing SEED_DEMO_PASSWORD.
 *
 * Run after migrations: `npm run db:seed` (compiled: `node dist/database/seed.js`).
 */
import { config as loadEnv } from 'dotenv';
import { PrismaPg } from '@prisma/adapter-pg';
import { PrismaClient } from '../generated/prisma/client.js';
import { PasswordHasher } from '../modules/auth/password-hasher.service.js';
import { ALL_PERMISSIONS, SYSTEM_ADMIN_ROLES } from '../modules/access-control/permissions.js';

loadEnv({ path: ['.env', '../../.env'], quiet: true });

function requireEnv(name: string): string {
  const value = process.env[name];
  if (!value) {
    throw new Error(`${name} is required`);
  }
  return value;
}

const DEMO_MARKER_TAX_ID = 'DEMO-REST-0001';
const WEEKDAYS = [1, 2, 3, 4, 5];
const OPENING_HOURS = [1, 2, 3, 4, 5, 6].map((day) => ({ day, open: '09:00', close: '22:00' }));

export async function syncAccessControl(prisma: PrismaClient): Promise<void> {
  await prisma.$transaction(async (tx) => {
    for (const code of ALL_PERMISSIONS) {
      await tx.permission.upsert({ where: { code }, update: {}, create: { code } });
    }
    await tx.permission.deleteMany({ where: { code: { notIn: [...ALL_PERMISSIONS] } } });
    const permissions = await tx.permission.findMany({ select: { id: true, code: true } });
    const idByCode = new Map(permissions.map((p) => [p.code, p.id]));

    for (const definition of SYSTEM_ADMIN_ROLES) {
      const role = await tx.role.upsert({
        where: { code: definition.code },
        update: { name: definition.name, description: definition.description, isSystem: true },
        create: { code: definition.code, name: definition.name, description: definition.description, isSystem: true },
      });
      await tx.rolePermission.deleteMany({ where: { roleId: role.id } });
      await tx.rolePermission.createMany({
        data: definition.permissions.map((code) => {
          const permissionId = idByCode.get(code);
          if (!permissionId) throw new Error(`Permission ${code} missing from catalog`);
          return { roleId: role.id, permissionId };
        }),
      });
    }

    const obsolete = await tx.role.findMany({
      where: { isSystem: true, code: { notIn: SYSTEM_ADMIN_ROLES.map((r) => r.code) } },
      include: { _count: { select: { adminUsers: true } } },
    });
    for (const role of obsolete) {
      if (role._count.adminUsers === 0) {
        await tx.role.delete({ where: { id: role.id } });
      } else {
        await tx.role.update({ where: { id: role.id }, data: { isSystem: false } });
      }
    }
  });
  console.log(`Synced ${ALL_PERMISSIONS.length} permissions and ${SYSTEM_ADMIN_ROLES.length} system roles.`);
}

async function seedFirstAdmin(prisma: PrismaClient, hasher: PasswordHasher): Promise<void> {
  if ((await prisma.adminUser.count()) > 0) {
    console.log('Administrators already exist; skipping initial admin creation.');
    return;
  }
  const email = requireEnv('SEED_ADMIN_EMAIL').trim().toLowerCase();
  const password = requireEnv('SEED_ADMIN_PASSWORD');
  if (password.length < 12) throw new Error('SEED_ADMIN_PASSWORD must be at least 12 characters');
  const superAdmin = await prisma.role.findUniqueOrThrow({ where: { code: 'SUPER_ADMIN' } });
  const passwordHash = await hasher.hash(password);
  await prisma.$transaction(async (tx) => {
    const admin = await tx.adminUser.create({
      data: {
        email,
        passwordHash,
        fullName: process.env.SEED_ADMIN_NAME?.trim() || 'Super Administrator',
        roles: { create: { roleId: superAdmin.id } },
      },
    });
    await tx.auditLog.create({
      data: { actorType: 'SYSTEM', action: 'admin.seeded', entityType: 'AdminUser', entityId: admin.id, after: { email, roles: ['SUPER_ADMIN'] } },
    });
  });
  console.log(`Created initial super administrator ${email}.`);
}

async function seedDemoData(prisma: PrismaClient, hasher: PasswordHasher): Promise<void> {
  if (await prisma.restaurant.findUnique({ where: { taxId: DEMO_MARKER_TAX_ID } })) {
    console.log('Demo data already present; skipping.');
    return;
  }
  const password = requireEnv('SEED_DEMO_PASSWORD');
  if (!/^(?=.*[A-Za-z])(?=.*\d).{10,128}$/.test(password)) {
    throw new Error('SEED_DEMO_PASSWORD must be 10–128 characters with letters and digits');
  }
  const currency = (process.env.DEFAULT_CURRENCY ?? 'USD').toUpperCase();
  const passwordHash = await hasher.hash(password);

  await prisma.$transaction(async (tx) => {
    const bistro = await tx.restaurant.create({
      data: { name: 'Green Fork Bistro', legalName: 'Green Fork LLC', taxId: DEMO_MARKER_TAX_ID, description: 'Seasonal business lunches.', status: 'ACTIVE' },
    });
    const grill = await tx.restaurant.create({
      data: { name: 'Harbor Grill', legalName: 'Harbor Grill LLC', taxId: 'DEMO-REST-0002', description: 'Grill and premium set lunches.', status: 'ACTIVE' },
    });
    const branchBase = {
      city: 'Istanbul',
      timezone: 'Europe/Istanbul',
      openingHours: OPENING_HOURS,
      isLunchAvailable: true,
      lunchStartTime: '11:30',
      lunchEndTime: '15:30',
      status: 'ACTIVE' as const,
    };
    const bistroCenter = await tx.restaurantBranch.create({
      data: { ...branchBase, restaurantId: bistro.id, name: 'Green Fork – Levent', addressLine: 'Büyükdere Cd. 185', district: 'Levent', latitude: 41.0786, longitude: 29.0115 },
    });
    const bistroOld = await tx.restaurantBranch.create({
      data: { ...branchBase, restaurantId: bistro.id, name: 'Green Fork – Karaköy', addressLine: 'Kemankeş Cd. 12', district: 'Karaköy', latitude: 41.0246, longitude: 28.9772 },
    });
    const grillBranch = await tx.restaurantBranch.create({
      data: { ...branchBase, restaurantId: grill.id, name: 'Harbor Grill – Maslak', addressLine: 'Maslak Mh. 42', district: 'Maslak', latitude: 41.1094, longitude: 29.0201 },
    });

    const menuBase = { currency, availableDays: WEEKDAYS, startTime: '11:30', endTime: '15:00', status: 'ACTIVE' as const };
    const standardA = await tx.lunchMenu.create({
      data: { ...menuBase, branchId: bistroCenter.id, name: 'Daily Standard', regularPrice: '12.00', restaurantPayoutAmount: '7.50' },
    });
    const standardB = await tx.lunchMenu.create({
      data: { ...menuBase, branchId: bistroOld.id, name: 'Daily Standard', regularPrice: '11.50', restaurantPayoutAmount: '7.20' },
    });
    const premium = await tx.lunchMenu.create({
      data: { ...menuBase, branchId: grillBranch.id, name: 'Chef Premium', regularPrice: '24.00', restaurantPayoutAmount: '15.00' },
    });
    for (const [menuId, items] of [
      [standardA.id, ['Lentil soup', 'Grilled chicken with rice', 'Seasonal salad']],
      [standardB.id, ['Tomato soup', 'Vegetable stew', 'Ayran']],
      [premium.id, ['Burrata', 'Ribeye steak', 'Chocolate fondant']],
    ] as const) {
      await tx.menuItem.createMany({ data: items.map((name, displayOrder) => ({ lunchMenuId: menuId, name, displayOrder })) });
    }

    const basic = await tx.subscriptionPlan.create({
      data: { name: 'Basic Monthly', description: 'One standard lunch per workday.', price: '199.00', currency, durationMonths: 1, dailyLunchLimit: 1, monthlyLunchLimit: 22, isActive: true },
    });
    const premiumPlan = await tx.subscriptionPlan.create({
      data: { name: 'Premium Quarterly', description: 'Standard and premium lunches.', price: '749.00', currency, durationMonths: 3, dailyLunchLimit: 1, isActive: true },
    });
    await tx.subscriptionPlanMenu.createMany({
      data: [
        { subscriptionPlanId: basic.id, lunchMenuId: standardA.id },
        { subscriptionPlanId: basic.id, lunchMenuId: standardB.id },
        { subscriptionPlanId: premiumPlan.id, lunchMenuId: standardA.id },
        { subscriptionPlanId: premiumPlan.id, lunchMenuId: standardB.id },
        { subscriptionPlanId: premiumPlan.id, lunchMenuId: premium.id },
      ],
    });
    await tx.promoCode.create({
      data: {
        code: 'WELCOME10',
        description: '10% off the first subscription',
        discountType: 'PERCENTAGE',
        discountValue: '10',
        perUserLimit: 1,
        maxTotalUsage: 1000,
        startsAt: new Date(),
        expiresAt: new Date(Date.now() + 365 * 86_400_000),
        isActive: true,
      },
    });

    const company = await tx.company.create({
      data: {
        legalName: 'Acme Corp',
        displayName: 'Acme',
        taxId: 'DEMO-COMP-0001',
        contactEmail: 'hr@acme.example',
        status: 'ACTIVE',
        verifiedAt: new Date(),
        defaultAllocationType: 'SPLIT_50_50',
      },
    });
    await tx.corporateBillingAccount.create({
      data: { companyId: company.id, billingReference: 'CB-DEMO0001', billingEmail: 'billing@acme.example', paymentTermsDays: 30 },
    });

    await tx.restaurantStaff.create({
      data: {
        restaurantId: bistro.id,
        fullName: 'Demo Cashier',
        phone: '+905550000001',
        email: 'cashier@greenfork.example',
        passwordHash,
        role: 'CASHIER',
        branches: { create: [{ branchId: bistroCenter.id }] },
      },
    });
    await tx.restaurantStaff.create({
      data: {
        restaurantId: grill.id,
        fullName: 'Demo Manager',
        phone: '+905550000002',
        email: 'manager@harborgrill.example',
        passwordHash,
        role: 'MANAGER',
        branches: { create: [{ branchId: grillBranch.id }] },
      },
    });
    await tx.user.create({
      data: { email: 'user@example.com', phone: '+905550000100', fullName: 'Demo User', passwordHash, emailVerifiedAt: new Date() },
    });
  });
  console.log('Created demo data: 2 restaurants, 3 branches, 3 menus, 2 plans, promo WELCOME10, company Acme, 2 staff, 1 user.');
}

async function main(): Promise<void> {
  const prisma = new PrismaClient({ adapter: new PrismaPg({ connectionString: requireEnv('DATABASE_URL') }) });
  const hasher = new PasswordHasher();
  try {
    await syncAccessControl(prisma);
    await seedFirstAdmin(prisma, hasher);
    if (process.env.SEED_DEMO_DATA === 'true') {
      await seedDemoData(prisma, hasher);
    }
  } finally {
    await prisma.$disconnect();
  }
}

// Run only when executed directly (not when imported by tests).
if (process.argv[1] && import.meta.filename === process.argv[1]) {
  main().catch((error: unknown) => {
    console.error(error instanceof Error ? error.message : error);
    process.exit(1);
  });
}
