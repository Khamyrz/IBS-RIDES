USE `ibs-rides`;

ALTER TABLE auth_sessions
  ADD COLUMN active_role VARCHAR(20) NULL AFTER user_id;

ALTER TABLE rider_profiles
  ADD COLUMN drivers_license_valid_until DATE NULL AFTER drivers_license_number,
  ADD COLUMN franchise_number VARCHAR(80) NULL AFTER drivers_license_valid_until,
  ADD COLUMN franchise_valid_until DATE NULL AFTER franchise_number,
  ADD COLUMN primary_service VARCHAR(80) NULL AFTER franchise_valid_until,
  ADD COLUMN secondary_services VARCHAR(255) NULL AFTER primary_service,
  ADD COLUMN passenger_count SMALLINT UNSIGNED NULL AFTER secondary_services,
  ADD COLUMN fare_type VARCHAR(32) NULL AFTER passenger_count;

ALTER TABLE vehicles
  ADD COLUMN photo_front_path VARCHAR(255) NULL AFTER photo_path,
  ADD COLUMN photo_left_path VARCHAR(255) NULL AFTER photo_front_path,
  ADD COLUMN photo_right_path VARCHAR(255) NULL AFTER photo_left_path,
  ADD COLUMN photo_back_path VARCHAR(255) NULL AFTER photo_right_path;

CREATE TABLE IF NOT EXISTS rider_registration_applications (
  user_id BIGINT UNSIGNED NOT NULL,
  status ENUM('Pending', 'Approved', 'Rejected') NOT NULL DEFAULT 'Pending',
  vehicle_type VARCHAR(80) NOT NULL,
  vehicle_make VARCHAR(80) NOT NULL,
  vehicle_model VARCHAR(80) NOT NULL,
  year_model SMALLINT UNSIGNED NOT NULL,
  plate_number VARCHAR(32) NOT NULL,
  registration_valid_until DATE NOT NULL,
  drivers_license_number VARCHAR(80) NOT NULL,
  drivers_license_valid_until DATE NOT NULL,
  franchise_number VARCHAR(80) NOT NULL,
  franchise_valid_until DATE NOT NULL,
  primary_service VARCHAR(80) NOT NULL,
  secondary_services VARCHAR(255) NULL,
  passenger_count SMALLINT UNSIGNED NOT NULL,
  fare_type VARCHAR(32) NOT NULL DEFAULT 'Open Rate',
  photo_front_path VARCHAR(255) NOT NULL,
  photo_left_path VARCHAR(255) NOT NULL,
  photo_right_path VARCHAR(255) NOT NULL,
  photo_back_path VARCHAR(255) NOT NULL,
  reviewed_by BIGINT UNSIGNED NULL,
  reviewed_at DATETIME NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id),
  KEY idx_rider_applications_status (status, created_at),
  CONSTRAINT fk_rider_application_user FOREIGN KEY (user_id) REFERENCES users (id),
  CONSTRAINT fk_rider_application_reviewer FOREIGN KEY (reviewed_by) REFERENCES users (id)
) ENGINE=InnoDB;
