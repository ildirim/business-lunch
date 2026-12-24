-- Partner scan/confirmation attempts (operational statistics and fraud review).
CREATE TYPE "qr_scan_outcome" AS ENUM ('VERIFIED', 'REJECTED', 'CONFIRMED', 'CONFIRM_REJECTED');

CREATE TABLE "qr_scan_attempts" (
    "id" UUID NOT NULL,
    "restaurant_id" UUID NOT NULL,
    "branch_id" UUID NOT NULL,
    "staff_id" UUID NOT NULL,
    "qr_token_id" UUID,
    "outcome" "qr_scan_outcome" NOT NULL,
    "error_code" VARCHAR(64),
    "local_date" DATE NOT NULL,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "qr_scan_attempts_pkey" PRIMARY KEY ("id")
);

CREATE INDEX "qr_scan_attempts_branch_id_local_date_idx" ON "qr_scan_attempts"("branch_id", "local_date");
CREATE INDEX "qr_scan_attempts_staff_id_created_at_idx" ON "qr_scan_attempts"("staff_id", "created_at");

ALTER TABLE "qr_scan_attempts" ADD CONSTRAINT "qr_scan_attempts_restaurant_id_fkey" FOREIGN KEY ("restaurant_id") REFERENCES "restaurants"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "qr_scan_attempts" ADD CONSTRAINT "qr_scan_attempts_branch_id_fkey" FOREIGN KEY ("branch_id") REFERENCES "restaurant_branches"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "qr_scan_attempts" ADD CONSTRAINT "qr_scan_attempts_staff_id_fkey" FOREIGN KEY ("staff_id") REFERENCES "restaurant_staff"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- A rejected attempt always carries the reason.
ALTER TABLE "qr_scan_attempts" ADD CONSTRAINT "qr_scan_attempts_error_code_check"
  CHECK (("outcome" IN ('REJECTED', 'CONFIRM_REJECTED')) = ("error_code" IS NOT NULL));

CREATE OR REPLACE FUNCTION qr_scan_attempts_block_mutation() RETURNS trigger AS $$
BEGIN
  RAISE EXCEPTION 'qr_scan_attempts is append-only';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER qr_scan_attempts_no_update_delete
  BEFORE UPDATE OR DELETE ON "qr_scan_attempts"
  FOR EACH ROW EXECUTE FUNCTION qr_scan_attempts_block_mutation();
