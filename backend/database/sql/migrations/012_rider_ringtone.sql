USE `ibs-rides`;
ALTER TABLE rider_profiles
  ADD COLUMN ringtone_path VARCHAR(255) NULL AFTER service_area_id,
  ADD COLUMN ringtone_upload_path VARCHAR(255) NULL AFTER ringtone_path;
