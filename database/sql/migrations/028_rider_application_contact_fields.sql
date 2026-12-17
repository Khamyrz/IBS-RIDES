USE `ibs-rides`;

ALTER TABLE rider_registration_applications
  ADD COLUMN application_address VARCHAR(255) NULL AFTER user_id,
  ADD COLUMN application_phone VARCHAR(32) NULL AFTER application_address;
