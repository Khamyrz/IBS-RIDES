USE `ibs-rides`;

ALTER TABLE users
  ADD COLUMN login_pin VARCHAR(6) NULL AFTER login_pin_hash,
  ADD COLUMN debit_pin VARCHAR(6) NULL AFTER debit_pin_hash;
