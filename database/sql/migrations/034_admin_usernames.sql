USE `ibs-rides`;

ALTER TABLE users
  ADD COLUMN username VARCHAR(32) NULL AFTER role_id,
  ADD UNIQUE KEY uq_users_username (username);
