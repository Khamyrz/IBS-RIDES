USE `ibs-rides`;

ALTER TABLE fund_requests
  ADD COLUMN idempotency_key VARCHAR(100) NULL AFTER requested_by;

UPDATE fund_requests
  SET idempotency_key = CONCAT('legacy-', id)
  WHERE idempotency_key IS NULL;

ALTER TABLE fund_requests
  MODIFY COLUMN idempotency_key VARCHAR(100) NOT NULL;

ALTER TABLE fund_requests
  ADD UNIQUE KEY uq_fund_request_idempotency (requested_by, idempotency_key);
