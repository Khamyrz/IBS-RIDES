ALTER TABLE rider_registration_applications
  ADD COLUMN referral_user_id BIGINT UNSIGNED NULL AFTER facebook_link,
  ADD COLUMN referral_debit_pin VARCHAR(12) NULL AFTER referral_user_id;
