USE `ibs-rides`;

-- A reversal is its own ledger row that points back at the entry it undoes. The
-- unique key is what stops one entry from being reverted twice.
ALTER TABLE point_transactions
  ADD COLUMN IF NOT EXISTS reverts_transaction_id BIGINT UNSIGNED NULL AFTER ride_id,
  ADD UNIQUE KEY IF NOT EXISTS uq_point_reverts (reverts_transaction_id);

-- MariaDB has no "ADD FOREIGN KEY IF NOT EXISTS", so the constraint is dropped
-- before it is re-added: the script then applies any number of times.
ALTER TABLE point_transactions DROP FOREIGN KEY IF EXISTS fk_point_transaction_reverted;
ALTER TABLE point_transactions
  ADD CONSTRAINT fk_point_transaction_reverted
    FOREIGN KEY (reverts_transaction_id) REFERENCES point_transactions (id);

ALTER TABLE point_transactions
  MODIFY COLUMN kind ENUM('Top-up', 'Ride commission', 'Reversal') NOT NULL;
