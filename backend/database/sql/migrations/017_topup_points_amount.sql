USE `ibs-rides`;

-- Keep the amount the user paid separate from the points the CEO credits.
ALTER TABLE topup_requests
  ADD COLUMN IF NOT EXISTS points_amount DECIMAL(18,2) NULL AFTER amount;

-- Older completed requests stored the credited amount in `amount`.
UPDATE topup_requests
SET points_amount = amount
WHERE status = 'Completed' AND points_amount IS NULL;
