USE `ibs-rides`;

ALTER TABLE rider_registration_applications
  ADD COLUMN application_age TINYINT UNSIGNED NULL AFTER application_address;
