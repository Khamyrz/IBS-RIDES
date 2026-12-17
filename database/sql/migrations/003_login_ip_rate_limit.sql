USE `ibs-rides`;

ALTER TABLE auth_login_attempts
  ADD KEY idx_login_attempts_ip_window (ip_hash, attempted_at);
