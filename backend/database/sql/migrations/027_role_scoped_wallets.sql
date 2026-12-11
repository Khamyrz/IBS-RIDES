USE `ibs-rides`;

ALTER TABLE point_balances
  ADD COLUMN account_role VARCHAR(3) NOT NULL DEFAULT 'CLB' AFTER user_id;

UPDATE point_balances b
JOIN users u ON u.id = b.user_id
JOIN roles r ON r.id = u.role_id
SET b.account_role = r.name
WHERE r.name IN ('CLP', 'CLB');

ALTER TABLE point_balances
  DROP PRIMARY KEY,
  ADD PRIMARY KEY (user_id, account_role);

ALTER TABLE point_transactions
  ADD COLUMN account_role VARCHAR(3) NOT NULL DEFAULT 'CLB' AFTER user_id;

UPDATE point_transactions t
JOIN users u ON u.id = t.user_id
JOIN roles r ON r.id = u.role_id
SET t.account_role = r.name
WHERE r.name IN ('CLP', 'CLB');

ALTER TABLE point_transactions
  DROP INDEX uq_point_ride_charge,
  ADD UNIQUE KEY uq_point_ride_charge (ride_id, user_id, account_role, kind);

ALTER TABLE topup_requests
  ADD COLUMN account_role VARCHAR(3) NOT NULL DEFAULT 'CLB' AFTER user_id;

UPDATE topup_requests t
JOIN users u ON u.id = t.user_id
JOIN roles r ON r.id = u.role_id
SET t.account_role = r.name
WHERE r.name IN ('CLP', 'CLB');
