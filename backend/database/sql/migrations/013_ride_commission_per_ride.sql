USE `ibs-rides`;

-- Commission the platform keeps for each completed ride, held per vehicle type.
-- One row per type so the amount is a single-value setting the CEO can overwrite.
CREATE TABLE IF NOT EXISTS ride_commission_settings (
  vehicle_type ENUM('Car/Taxi', 'Motorcycle') NOT NULL,
  amount DECIMAL(18,2) NOT NULL DEFAULT 0.00,
  currency CHAR(3) NOT NULL DEFAULT 'PHP',
  updated_by BIGINT UNSIGNED NULL,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (vehicle_type),
  CONSTRAINT fk_commission_updater FOREIGN KEY (updated_by) REFERENCES users (id)
) ENGINE=InnoDB;

INSERT IGNORE INTO ride_commission_settings (vehicle_type, amount, currency)
VALUES ('Motorcycle', 0.00, 'PHP'), ('Car/Taxi', 0.00, 'PHP');
