USE `ibs-rides`;

ALTER TABLE users
  ADD COLUMN login_pin_hash VARCHAR(255) NULL AFTER password_hash,
  ADD COLUMN debit_pin_hash VARCHAR(255) NULL AFTER login_pin_hash;