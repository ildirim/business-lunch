-- Indexes for the partner, settlement and reporting access paths (Prompt 6 performance review).

-- Partner history: branch + calendar-date range, newest first.
CREATE INDEX "lunch_redemptions_branch_id_redemption_date_idx" ON "lunch_redemptions"("branch_id", "redemption_date");
-- Menu filter and "most popular menus".
CREATE INDEX "lunch_redemptions_lunch_menu_id_redemption_date_idx" ON "lunch_redemptions"("lunch_menu_id", "redemption_date");
-- Settlement generation only ever reads unsettled, completed redemptions of a restaurant and
-- period; the partial index stays small however much settled history accumulates.
CREATE INDEX "lunch_redemptions_unsettled_idx" ON "lunch_redemptions"("restaurant_id", "currency", "redemption_date")
  WHERE "status" = 'COMPLETED' AND "settlement_id" IS NULL;

-- Codes waiting for confirmation at a branch (partner dashboard).
CREATE INDEX "qr_tokens_branch_id_status_scanned_at_idx" ON "qr_tokens"("branch_id", "status", "scanned_at");

-- Subscriptions by plan (admin filters, plan statistics).
CREATE INDEX "user_subscriptions_plan_id_status_idx" ON "user_subscriptions"("plan_id", "status");
