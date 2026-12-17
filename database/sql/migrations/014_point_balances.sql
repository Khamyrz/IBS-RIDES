USE `ibs-rides`;

-- Points each account holds. The balance is signed on purpose: a ride is charged
-- when the rider accepts and is never refunded, so an account can end up owing.
CREATE TABLE IF NOT EXISTS point_balances (
  user_id BIGINT UNSIGNED NOT NULL,
  balance DECIMAL(18,2) NOT NULL DEFAULT 0.00,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id),
  CONSTRAINT fk_point_balance_user FOREIGN KEY (user_id) REFERENCES users (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS point_transactions (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id BIGINT UNSIGNED NOT NULL,
  entry_type ENUM('Credit', 'Debit') NOT NULL,
  kind ENUM('Top-up', 'Ride commission') NOT NULL,
  amount DECIMAL(18,2) NOT NULL,
  balance_after DECIMAL(18,2) NOT NULL,
  ride_id BIGINT UNSIGNED NULL,
  vehicle_type ENUM('Car/Taxi', 'Motorcycle') NULL,
  created_by BIGINT UNSIGNED NULL,
  note VARCHAR(255) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_point_ride_charge (ride_id, user_id, kind),
  KEY idx_point_transactions_user_time (user_id, created_at),
  CONSTRAINT fk_point_transaction_user FOREIGN KEY (user_id) REFERENCES users (id),
  CONSTRAINT fk_point_transaction_ride FOREIGN KEY (ride_id) REFERENCES rides (id),
  CONSTRAINT fk_point_transaction_creator FOREIGN KEY (created_by) REFERENCES users (id)
) ENGINE=InnoDB;
