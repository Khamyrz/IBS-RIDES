ALTER TABLE rider_registration_applications
  ADD COLUMN facebook_name VARCHAR(120) NULL AFTER application_phone,
  ADD COLUMN facebook_link VARCHAR(500) NULL AFTER facebook_name;
