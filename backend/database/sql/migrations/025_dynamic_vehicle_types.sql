USE `ibs-rides`;

CREATE TABLE IF NOT EXISTS vehicle_types (
  name VARCHAR(80) NOT NULL,
  sort_order SMALLINT UNSIGNED NOT NULL DEFAULT 100,
  created_by BIGINT UNSIGNED NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (name),
  CONSTRAINT fk_vehicle_type_creator FOREIGN KEY (created_by) REFERENCES users (id)
) ENGINE=InnoDB;

INSERT IGNORE INTO vehicle_types (name, sort_order)
VALUES ('Motorcycle', 10), ('Car/Taxi', 20);

ALTER TABLE vehicles
  MODIFY vehicle_type VARCHAR(80) NOT NULL DEFAULT 'Motorcycle';

ALTER TABLE ride_commission_settings
  MODIFY vehicle_type VARCHAR(80) NOT NULL;

ALTER TABLE point_transactions
  MODIFY vehicle_type VARCHAR(80) NULL;

INSERT IGNORE INTO ride_commission_settings (vehicle_type, amount, currency)
SELECT name, 0.00, 'PHP' FROM vehicle_types;
