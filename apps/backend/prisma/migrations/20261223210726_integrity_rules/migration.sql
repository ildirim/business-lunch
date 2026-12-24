-- Integrity rules Prisma cannot express in the schema. Enforced by PostgreSQL so that no code path
-- (including manual SQL) can store impossible money, time windows, allocations or histories.

-- ── Formats ───────────────────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION is_hhmm(value text) RETURNS boolean AS $$
  SELECT value ~ '^([01][0-9]|2[0-3]):[0-5][0-9]$'
$$ LANGUAGE sql IMMUTABLE;

-- ── Restaurants & branches ───────────────────────────────────────────────
ALTER TABLE "restaurant_branches"
  ADD CONSTRAINT "restaurant_branches_latitude_range" CHECK ("latitude" BETWEEN -90 AND 90),
  ADD CONSTRAINT "restaurant_branches_longitude_range" CHECK ("longitude" BETWEEN -180 AND 180),
  ADD CONSTRAINT "restaurant_branches_lunch_window" CHECK (
    is_hhmm("lunch_start_time") AND is_hhmm("lunch_end_time") AND "lunch_start_time" < "lunch_end_time"
  ),
  ADD CONSTRAINT "restaurant_branches_opening_hours_array" CHECK (jsonb_typeof("opening_hours") = 'array');

-- ── Menus ────────────────────────────────────────────────────────────────
ALTER TABLE "lunch_menus"
  ADD CONSTRAINT "lunch_menus_regular_price_non_negative" CHECK ("regular_price" >= 0),
  ADD CONSTRAINT "lunch_menus_payout_non_negative" CHECK ("restaurant_payout_amount" >= 0),
  ADD CONSTRAINT "lunch_menus_currency_format" CHECK ("currency" ~ '^[A-Z]{3}$'),
  ADD CONSTRAINT "lunch_menus_time_window" CHECK (is_hhmm("start_time") AND is_hhmm("end_time") AND "start_time" < "end_time"),
  ADD CONSTRAINT "lunch_menus_available_days" CHECK (
    cardinality("available_days") BETWEEN 1 AND 7 AND "available_days" <@ ARRAY[1,2,3,4,5,6,7]
  ),
  ADD CONSTRAINT "lunch_menus_validity_order" CHECK ("valid_from" IS NULL OR "valid_until" IS NULL OR "valid_from" <= "valid_until");

-- ── Plans ────────────────────────────────────────────────────────────────
ALTER TABLE "subscription_plans"
  ADD CONSTRAINT "subscription_plans_duration_positive" CHECK ("duration_months" >= 1),
  ADD CONSTRAINT "subscription_plans_price_non_negative" CHECK ("price" >= 0),
  ADD CONSTRAINT "subscription_plans_currency_format" CHECK ("currency" ~ '^[A-Z]{3}$'),
  ADD CONSTRAINT "subscription_plans_limits_positive" CHECK (
    ("total_lunch_limit" IS NULL OR "total_lunch_limit" >= 1)
    AND ("daily_lunch_limit" IS NULL OR "daily_lunch_limit" >= 1)
    AND ("monthly_lunch_limit" IS NULL OR "monthly_lunch_limit" >= 1)
  );

-- ── Subscriptions: allocation must add up ────────────────────────────────
ALTER TABLE "user_subscriptions"
  ADD CONSTRAINT "user_subscriptions_amounts_non_negative" CHECK (
    "list_price" >= 0 AND "discount_amount" >= 0 AND "total_price" >= 0
    AND "user_contribution" >= 0 AND "company_contribution" >= 0
  ),
  ADD CONSTRAINT "user_subscriptions_discount_applied" CHECK ("total_price" = "list_price" - "discount_amount"),
  ADD CONSTRAINT "user_subscriptions_allocation_sums" CHECK ("user_contribution" + "company_contribution" = "total_price"),
  ADD CONSTRAINT "user_subscriptions_company_required" CHECK (
    ("allocation_type" = 'USER_PAYS_100' AND "company_contribution" = 0)
    OR ("allocation_type" <> 'USER_PAYS_100' AND "company_id" IS NOT NULL)
  ),
  ADD CONSTRAINT "user_subscriptions_period_order" CHECK ("starts_at" IS NULL OR "ends_at" IS NULL OR "starts_at" < "ends_at"),
  ADD CONSTRAINT "user_subscriptions_active_has_period" CHECK ("status" <> 'ACTIVE' OR ("starts_at" IS NOT NULL AND "ends_at" IS NOT NULL));

-- ── Promo codes ──────────────────────────────────────────────────────────
ALTER TABLE "promo_codes"
  ADD CONSTRAINT "promo_codes_value_positive" CHECK ("discount_value" > 0),
  ADD CONSTRAINT "promo_codes_percentage_max" CHECK ("discount_type" <> 'PERCENTAGE' OR "discount_value" <= 100),
  ADD CONSTRAINT "promo_codes_currency_required" CHECK (
    ("discount_type" <> 'FIXED_AMOUNT' AND "min_purchase_amount" IS NULL) OR "currency" IS NOT NULL
  ),
  ADD CONSTRAINT "promo_codes_validity_order" CHECK ("starts_at" < "expires_at"),
  ADD CONSTRAINT "promo_codes_limits" CHECK (
    "per_user_limit" >= 1 AND ("max_total_usage" IS NULL OR "max_total_usage" >= 1) AND "usage_count" >= 0
    AND ("max_total_usage" IS NULL OR "usage_count" <= "max_total_usage")
  );

-- ── Payments ─────────────────────────────────────────────────────────────
ALTER TABLE "payments"
  ADD CONSTRAINT "payments_amount_positive" CHECK ("amount" > 0),
  ADD CONSTRAINT "payments_refund_bounds" CHECK ("refunded_amount" >= 0 AND "refunded_amount" <= "amount"),
  ADD CONSTRAINT "payments_payer_matches" CHECK ("payer_type" <> 'USER' OR "user_id" IS NOT NULL);

ALTER TABLE "payment_allocations"
  ADD CONSTRAINT "payment_allocations_amount_positive" CHECK ("amount" > 0),
  ADD CONSTRAINT "payment_allocations_payer_matches" CHECK (
    ("payer_type" = 'USER' AND "user_id" IS NOT NULL)
    OR ("payer_type" = 'COMPANY' AND "company_id" IS NOT NULL)
  );

-- ── Companies ────────────────────────────────────────────────────────────
ALTER TABLE "corporate_billing_accounts"
  ADD CONSTRAINT "corporate_billing_accounts_terms" CHECK ("payment_terms_days" BETWEEN 0 AND 180);

-- ── Devices: at most one active device per user ──────────────────────────
CREATE UNIQUE INDEX "user_devices_one_active_per_user" ON "user_devices" ("user_id") WHERE "revoked_at" IS NULL;

-- ── Redemptions & settlements ────────────────────────────────────────────
ALTER TABLE "lunch_redemptions"
  ADD CONSTRAINT "lunch_redemptions_amounts_non_negative" CHECK (
    "restaurant_payout_amount_snapshot" >= 0 AND "regular_price_snapshot" >= 0
  ),
  ADD CONSTRAINT "lunch_redemptions_cancellation_consistent" CHECK (
    ("status" = 'COMPLETED' AND "cancelled_at" IS NULL) OR ("status" = 'CANCELLED' AND "cancelled_at" IS NOT NULL)
  );

ALTER TABLE "restaurant_settlements"
  ADD CONSTRAINT "restaurant_settlements_period_order" CHECK ("period_start" <= "period_end"),
  ADD CONSTRAINT "restaurant_settlements_totals_non_negative" CHECK ("redemption_count" >= 0 AND "total_payout_amount" >= 0);

-- Redemption records are immutable: no deletes; only status (COMPLETED → CANCELLED), cancellation
-- details and the settlement link may change.
CREATE OR REPLACE FUNCTION lunch_redemptions_guard() RETURNS trigger AS $$
BEGIN
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION 'lunch_redemptions records cannot be deleted';
  END IF;
  IF NEW.id <> OLD.id
     OR NEW.qr_token_id <> OLD.qr_token_id
     OR NEW.transaction_reference <> OLD.transaction_reference
     OR NEW.user_id <> OLD.user_id
     OR NEW.subscription_id <> OLD.subscription_id
     OR NEW.restaurant_id <> OLD.restaurant_id
     OR NEW.branch_id <> OLD.branch_id
     OR NEW.lunch_menu_id <> OLD.lunch_menu_id
     OR NEW.restaurant_staff_id <> OLD.restaurant_staff_id
     OR NEW.redemption_date <> OLD.redemption_date
     OR NEW.redeemed_at <> OLD.redeemed_at
     OR NEW.restaurant_payout_amount_snapshot <> OLD.restaurant_payout_amount_snapshot
     OR NEW.regular_price_snapshot <> OLD.regular_price_snapshot
     OR NEW.currency <> OLD.currency
     OR NEW.menu_name_snapshot <> OLD.menu_name_snapshot THEN
    RAISE EXCEPTION 'lunch_redemptions snapshot columns are immutable';
  END IF;
  IF OLD.status = 'CANCELLED' AND NEW.status <> 'CANCELLED' THEN
    RAISE EXCEPTION 'a cancelled redemption cannot be reinstated';
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER lunch_redemptions_immutable
  BEFORE UPDATE OR DELETE ON "lunch_redemptions"
  FOR EACH ROW EXECUTE FUNCTION lunch_redemptions_guard();

-- Audit log is append-only.
CREATE OR REPLACE FUNCTION audit_logs_block_mutation() RETURNS trigger AS $$
BEGIN
  RAISE EXCEPTION 'audit_logs is append-only';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER audit_logs_no_update_delete
  BEFORE UPDATE OR DELETE ON "audit_logs"
  FOR EACH ROW EXECUTE FUNCTION audit_logs_block_mutation();
