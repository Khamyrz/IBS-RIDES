USE `ibs-rides`;

ALTER TABLE users
  ADD COLUMN middle_name VARCHAR(80) NULL AFTER first_name,
  ADD COLUMN birthdate DATE NULL AFTER last_name,
  ADD COLUMN address VARCHAR(255) NULL AFTER birthdate;

ALTER TABLE rider_profiles
  ADD COLUMN drivers_license_number VARCHAR(80) NULL AFTER service_area_id;

ALTER TABLE vehicles
  ADD COLUMN year_model SMALLINT UNSIGNED NULL AFTER model,
  ADD COLUMN registration_valid_until DATE NULL AFTER plate_number,
  ADD COLUMN serial_number VARCHAR(80) NULL AFTER registration_valid_until;
