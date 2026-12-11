USE `ibs-rides`;

-- Receive accounts the CEO publishes so Riders and Commuters know where to
-- send a top-up (GCash, bank, etc.). The number is shown in full on purpose:
-- it is the address money is sent to, unlike the masked BNK ledger accounts.
CREATE TABLE IF NOT EXISTS topup_channels (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(80) NOT NULL,
  account_name VARCHAR(160) NOT NULL,
  account_number VARCHAR(64) NOT NULL,
  status ENUM('Active', 'Inactive') NOT NULL DEFAULT 'Active',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id)
) ENGINE=InnoDB;

-- A user-submitted top-up: amount plus proof of payment, decided by the CEO.
-- The proof photo is deleted once decided; the row itself is the receipt and
-- keeps both clocks (created_at = sent, decided_at = points sent/rejected).
CREATE TABLE IF NOT EXISTS topup_requests (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  reference VARCHAR(40) NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  channel_id BIGINT UNSIGNED NULL,
  channel_name VARCHAR(80) NOT NULL,
  channel_account_number VARCHAR(64) NOT NULL,
  amount DECIMAL(18,2) NOT NULL,
  proof_path VARCHAR(255) NULL,
  status ENUM('Pending', 'Completed', 'Rejected') NOT NULL DEFAULT 'Pending',
  note VARCHAR(255) NULL,
  point_transaction_id BIGINT UNSIGNED NULL,
  decided_by BIGINT UNSIGNED NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  decided_at TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_topup_reference (reference),
  KEY idx_topup_user_time (user_id, created_at),
  KEY idx_topup_status (status),
  CONSTRAINT fk_topup_user FOREIGN KEY (user_id) REFERENCES users (id),
  CONSTRAINT fk_topup_channel FOREIGN KEY (channel_id) REFERENCES topup_channels (id),
  CONSTRAINT fk_topup_decider FOREIGN KEY (decided_by) REFERENCES users (id),
  CONSTRAINT fk_topup_transaction FOREIGN KEY (point_transaction_id)
    REFERENCES point_transactions (id)
) ENGINE=InnoDB;