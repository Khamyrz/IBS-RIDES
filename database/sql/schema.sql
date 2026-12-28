CREATE DATABASE IF NOT EXISTS `ibs-rides`
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `ibs-rides`;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

CREATE TABLE IF NOT EXISTS roles (
  id TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(20) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_roles_name (name)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS permissions (
  id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(80) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_permissions_name (name)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS role_permissions (
  role_id TINYINT UNSIGNED NOT NULL,
  permission_id SMALLINT UNSIGNED NOT NULL,
  PRIMARY KEY (role_id, permission_id),
  CONSTRAINT fk_role_permissions_role FOREIGN KEY (role_id) REFERENCES roles (id),
  CONSTRAINT fk_role_permissions_permission FOREIGN KEY (permission_id) REFERENCES permissions (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS organizations (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(160) NOT NULL,
  status ENUM('Active', 'Disabled') NOT NULL DEFAULT 'Active',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS organizational_units (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  organization_id BIGINT UNSIGNED NOT NULL,
  parent_unit_id BIGINT UNSIGNED NULL,
  name VARCHAR(160) NOT NULL,
  status ENUM('Active', 'Disabled') NOT NULL DEFAULT 'Active',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_units_parent (parent_unit_id),
  CONSTRAINT fk_units_organization FOREIGN KEY (organization_id) REFERENCES organizations (id),
  CONSTRAINT fk_units_parent FOREIGN KEY (parent_unit_id) REFERENCES organizational_units (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS service_areas (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  organizational_unit_id BIGINT UNSIGNED NULL,
  name VARCHAR(160) NOT NULL,
  min_latitude DECIMAL(10,7) NOT NULL,
  max_latitude DECIMAL(10,7) NOT NULL,
  min_longitude DECIMAL(10,7) NOT NULL,
  max_longitude DECIMAL(10,7) NOT NULL,
  matching_radius_meters INT UNSIGNED NOT NULL DEFAULT 5000,
  status ENUM('Active', 'Disabled') NOT NULL DEFAULT 'Active',
  PRIMARY KEY (id),
  CONSTRAINT fk_service_area_unit FOREIGN KEY (organizational_unit_id) REFERENCES organizational_units (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS users (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  role_id TINYINT UNSIGNED NOT NULL,
  username VARCHAR(32) NULL,
  parent_user_id BIGINT UNSIGNED NULL,
  organizational_unit_id BIGINT UNSIGNED NULL,
  email VARCHAR(190) NOT NULL,
  phone VARCHAR(32) NULL,
  photo_path VARCHAR(255) NULL,
  password_hash VARCHAR(255) NOT NULL,
  login_pin_hash VARCHAR(255) NULL,
  debit_pin_hash VARCHAR(255) NULL,
  login_pin VARCHAR(6) NULL,
  debit_pin VARCHAR(6) NULL,
  first_name VARCHAR(80) NOT NULL,
  middle_name VARCHAR(80) NULL,
  last_name VARCHAR(80) NOT NULL,
  birthdate DATE NULL,
  address VARCHAR(255) NULL,
  status ENUM('Pending', 'Active', 'Suspended', 'Disabled') NOT NULL DEFAULT 'Pending',
  email_verified_at DATETIME NULL,
  created_by BIGINT UNSIGNED NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_users_username (username),
  UNIQUE KEY uq_users_email (email),
  KEY idx_users_role_status (role_id, status),
  KEY idx_users_parent (parent_user_id),
  KEY idx_users_unit (organizational_unit_id),
  CONSTRAINT fk_users_role FOREIGN KEY (role_id) REFERENCES roles (id),
  CONSTRAINT fk_users_parent FOREIGN KEY (parent_user_id) REFERENCES users (id),
  CONSTRAINT fk_users_unit FOREIGN KEY (organizational_unit_id) REFERENCES organizational_units (id),
  CONSTRAINT fk_users_creator FOREIGN KEY (created_by) REFERENCES users (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS admin_registration_state (
  id TINYINT UNSIGNED NOT NULL,
  admin_user_id BIGINT UNSIGNED NULL,
  registered_at DATETIME NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_admin_registration_user (admin_user_id),
  CONSTRAINT fk_admin_registration_user FOREIGN KEY (admin_user_id) REFERENCES users (id)
) ENGINE=InnoDB;

INSERT IGNORE INTO admin_registration_state (id) VALUES (1);

CREATE TABLE IF NOT EXISTS auth_sessions (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id BIGINT UNSIGNED NOT NULL,
  active_role VARCHAR(20) NULL,
  token_hash CHAR(64) NOT NULL,
  expires_at DATETIME NOT NULL,
  revoked_at DATETIME NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_sessions_token_hash (token_hash),
  KEY idx_sessions_user_expiry (user_id, expires_at),
  CONSTRAINT fk_sessions_user FOREIGN KEY (user_id) REFERENCES users (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS auth_login_attempts (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  identity_hash CHAR(64) NOT NULL,
  ip_hash CHAR(64) NOT NULL,
  succeeded TINYINT(1) NOT NULL DEFAULT 0,
  attempted_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_login_attempts_window (identity_hash, ip_hash, attempted_at),
  KEY idx_login_attempts_ip_window (ip_hash, attempted_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS account_relationships (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  parent_user_id BIGINT UNSIGNED NOT NULL,
  child_user_id BIGINT UNSIGNED NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_account_relationship (parent_user_id, child_user_id),
  CONSTRAINT fk_relationship_parent FOREIGN KEY (parent_user_id) REFERENCES users (id),
  CONSTRAINT fk_relationship_child FOREIGN KEY (child_user_id) REFERENCES users (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS rider_profiles (
  user_id BIGINT UNSIGNED NOT NULL,
  approved_at DATETIME NULL,
  approved_by BIGINT UNSIGNED NULL,
  online TINYINT(1) NOT NULL DEFAULT 0,
  available TINYINT(1) NOT NULL DEFAULT 0,
  service_area_id BIGINT UNSIGNED NULL,
  drivers_license_number VARCHAR(80) NULL,
  drivers_license_valid_until DATE NULL,
  franchise_number VARCHAR(80) NULL,
  franchise_valid_until DATE NULL,
  primary_service VARCHAR(80) NULL,
  secondary_services VARCHAR(255) NULL,
  passenger_count SMALLINT UNSIGNED NULL,
  fare_type VARCHAR(32) NULL,
  ringtone_path VARCHAR(255) NULL,
  ringtone_upload_path VARCHAR(255) NULL,
  PRIMARY KEY (user_id),
  CONSTRAINT fk_rider_user FOREIGN KEY (user_id) REFERENCES users (id),
  CONSTRAINT fk_rider_approver FOREIGN KEY (approved_by) REFERENCES users (id),
  CONSTRAINT fk_rider_area FOREIGN KEY (service_area_id) REFERENCES service_areas (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS commuter_profiles (
  user_id BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (user_id),
  CONSTRAINT fk_commuter_user FOREIGN KEY (user_id) REFERENCES users (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS commuter_saved_places (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id BIGINT UNSIGNED NOT NULL,
  name VARCHAR(80) NOT NULL,
  label VARCHAR(255) NOT NULL,
  latitude DECIMAL(10,7) NOT NULL,
  longitude DECIMAL(10,7) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_commuter_saved_place_name (user_id, name),
  KEY idx_commuter_saved_places_user (user_id),
  CONSTRAINT fk_commuter_saved_places_user FOREIGN KEY (user_id) REFERENCES users (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS user_notice_sounds (
  user_id BIGINT UNSIGNED NOT NULL,
  success_path VARCHAR(255) NULL,
  success_upload_path VARCHAR(255) NULL,
  revert_path VARCHAR(255) NULL,
  revert_upload_path VARCHAR(255) NULL,
  PRIMARY KEY (user_id),
  CONSTRAINT fk_user_notice_sounds_user FOREIGN KEY (user_id) REFERENCES users (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS vehicle_types (
  name VARCHAR(80) NOT NULL,
  sort_order SMALLINT UNSIGNED NOT NULL DEFAULT 100,
  created_by BIGINT UNSIGNED NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (name),
  CONSTRAINT fk_vehicle_type_creator FOREIGN KEY (created_by) REFERENCES users (id)
) ENGINE=InnoDB;

INSERT IGNORE INTO vehicle_types (name, sort_order)
VALUES ('Motorcycle', 10), ('Car/Taxi', 20);

CREATE TABLE IF NOT EXISTS vehicles (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  rider_user_id BIGINT UNSIGNED NOT NULL,
  make VARCHAR(80) NOT NULL,
  model VARCHAR(80) NOT NULL,
  year_model SMALLINT UNSIGNED NULL,
  color VARCHAR(50) NOT NULL,
  plate_number VARCHAR(32) NOT NULL,
  registration_valid_until DATE NULL,
  serial_number VARCHAR(80) NULL,
  vehicle_type VARCHAR(80) NOT NULL DEFAULT 'Motorcycle',
  photo_path VARCHAR(255) NULL,
  photo_front_path VARCHAR(255) NULL,
  photo_left_path VARCHAR(255) NULL,
  photo_right_path VARCHAR(255) NULL,
  photo_back_path VARCHAR(255) NULL,
  approval_status ENUM('Pending Approval', 'Approved', 'Rejected') NOT NULL DEFAULT 'Pending Approval',
  approved_at DATETIME NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_vehicle_plate (plate_number),
  KEY idx_vehicles_rider (rider_user_id),
  CONSTRAINT fk_vehicle_rider FOREIGN KEY (rider_user_id) REFERENCES rider_profiles (user_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS rider_registration_applications (
  user_id BIGINT UNSIGNED NOT NULL,
  application_address VARCHAR(255) NULL,
  application_age TINYINT UNSIGNED NULL,
  application_phone VARCHAR(32) NULL,
  facebook_name VARCHAR(120) NULL,
  facebook_link VARCHAR(500) NULL,
  referral_user_id BIGINT UNSIGNED NULL,
  referral_debit_pin VARCHAR(12) NULL,
  status ENUM('Pending', 'Approved', 'Rejected') NOT NULL DEFAULT 'Pending',
  resubmit_phase VARCHAR(32) NULL,
  decline_reason VARCHAR(500) NULL,
  vehicle_type VARCHAR(80) NOT NULL,
  vehicle_make VARCHAR(80) NOT NULL,
  vehicle_model VARCHAR(80) NOT NULL,
  year_model SMALLINT UNSIGNED NOT NULL,
  plate_number VARCHAR(32) NOT NULL,
  registration_valid_until DATE NOT NULL,
  drivers_license_number VARCHAR(80) NOT NULL,
  drivers_license_valid_until DATE NOT NULL,
  franchise_number VARCHAR(80) NOT NULL,
  franchise_valid_until DATE NOT NULL,
  primary_service VARCHAR(80) NOT NULL,
  secondary_services VARCHAR(255) NULL,
  passenger_count SMALLINT UNSIGNED NOT NULL,
  fare_type VARCHAR(32) NOT NULL DEFAULT 'Open Rate',
  photo_front_path VARCHAR(255) NOT NULL,
  photo_left_path VARCHAR(255) NOT NULL,
  photo_right_path VARCHAR(255) NOT NULL,
  photo_back_path VARCHAR(255) NOT NULL,
  reviewed_by BIGINT UNSIGNED NULL,
  reviewed_at DATETIME NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id),
  KEY idx_rider_applications_status (status, created_at),
  CONSTRAINT fk_rider_application_user FOREIGN KEY (user_id) REFERENCES users (id),
  CONSTRAINT fk_rider_application_reviewer FOREIGN KEY (reviewed_by) REFERENCES users (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS current_locations (
  user_id BIGINT UNSIGNED NOT NULL,
  latitude DECIMAL(10,7) NOT NULL,
  longitude DECIMAL(10,7) NOT NULL,
  accuracy_meters DECIMAL(8,2) NULL,
  recorded_at DATETIME NOT NULL,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id),
  KEY idx_locations_freshness (recorded_at),
  CONSTRAINT fk_current_location_user FOREIGN KEY (user_id) REFERENCES users (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS location_history (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id BIGINT UNSIGNED NOT NULL,
  latitude DECIMAL(10,7) NOT NULL,
  longitude DECIMAL(10,7) NOT NULL,
  recorded_at DATETIME NOT NULL,
  PRIMARY KEY (id),
  KEY idx_location_history_user_time (user_id, recorded_at),
  CONSTRAINT fk_location_history_user FOREIGN KEY (user_id) REFERENCES users (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ride_requests (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  commuter_user_id BIGINT UNSIGNED NOT NULL,
  selected_rider_user_id BIGINT UNSIGNED NULL,
  service_area_id BIGINT UNSIGNED NULL,
  pickup_latitude DECIMAL(10,7) NOT NULL,
  pickup_longitude DECIMAL(10,7) NOT NULL,
  pickup_label VARCHAR(255) NULL,
  destination_latitude DECIMAL(10,7) NOT NULL,
  destination_longitude DECIMAL(10,7) NOT NULL,
  destination_label VARCHAR(255) NULL,
  status ENUM('Requested', 'Scheduled', 'Accepted', 'Completed', 'Cancelled', 'Rejected', 'Expired') NOT NULL DEFAULT 'Requested',
  idempotency_key VARCHAR(100) NULL,
  scheduled_pickup_at DATETIME NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  expires_at DATETIME NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_ride_request_idempotency (commuter_user_id, idempotency_key),
  KEY idx_ride_request_match (status, service_area_id, created_at),
  KEY idx_ride_request_selected_rider (selected_rider_user_id, status),
  KEY idx_ride_request_scheduled (status, scheduled_pickup_at),
  CONSTRAINT fk_ride_request_commuter FOREIGN KEY (commuter_user_id) REFERENCES commuter_profiles (user_id),
  CONSTRAINT fk_ride_request_selected_rider FOREIGN KEY (selected_rider_user_id) REFERENCES rider_profiles (user_id),
  CONSTRAINT fk_ride_request_area FOREIGN KEY (service_area_id) REFERENCES service_areas (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS rider_request_rejections (
  ride_request_id BIGINT UNSIGNED NOT NULL,
  rider_user_id BIGINT UNSIGNED NOT NULL,
  rejected_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (ride_request_id, rider_user_id),
  CONSTRAINT fk_request_rejection_request FOREIGN KEY (ride_request_id) REFERENCES ride_requests (id),
  CONSTRAINT fk_request_rejection_rider FOREIGN KEY (rider_user_id) REFERENCES rider_profiles (user_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS rides (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  request_id BIGINT UNSIGNED NOT NULL,
  commuter_user_id BIGINT UNSIGNED NOT NULL,
  rider_user_id BIGINT UNSIGNED NOT NULL,
  status ENUM('Accepted', 'Arriving', 'In Progress', 'Completed', 'Cancelled') NOT NULL DEFAULT 'Accepted',
  fare_amount DECIMAL(10,2) NULL,
  accepted_at DATETIME NOT NULL,
  started_at DATETIME NULL,
  completed_at DATETIME NULL,
  cancelled_at DATETIME NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_ride_request (request_id),
  KEY idx_rides_rider_status (rider_user_id, status),
  KEY idx_rides_commuter_status (commuter_user_id, status),
  CONSTRAINT fk_ride_request FOREIGN KEY (request_id) REFERENCES ride_requests (id),
  CONSTRAINT fk_ride_commuter FOREIGN KEY (commuter_user_id) REFERENCES commuter_profiles (user_id),
  CONSTRAINT fk_ride_rider FOREIGN KEY (rider_user_id) REFERENCES rider_profiles (user_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ride_status_history (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  ride_id BIGINT UNSIGNED NOT NULL,
  status VARCHAR(32) NOT NULL,
  changed_by BIGINT UNSIGNED NOT NULL,
  note VARCHAR(255) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_ride_history_ride_time (ride_id, created_at),
  CONSTRAINT fk_ride_history_ride FOREIGN KEY (ride_id) REFERENCES rides (id),
  CONSTRAINT fk_ride_history_user FOREIGN KEY (changed_by) REFERENCES users (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ride_ratings (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  ride_id BIGINT UNSIGNED NOT NULL,
  rider_user_id BIGINT UNSIGNED NOT NULL,
  commuter_user_id BIGINT UNSIGNED NOT NULL,
  rating TINYINT UNSIGNED NOT NULL,
  comment VARCHAR(280) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_ride_rating (ride_id),
  KEY idx_ride_ratings_rider (rider_user_id),
  CONSTRAINT fk_ride_rating_ride FOREIGN KEY (ride_id) REFERENCES rides (id),
  CONSTRAINT fk_ride_rating_rider FOREIGN KEY (rider_user_id) REFERENCES rider_profiles (user_id),
  CONSTRAINT fk_ride_rating_commuter FOREIGN KEY (commuter_user_id) REFERENCES commuter_profiles (user_id),
  CONSTRAINT chk_ride_rating_range CHECK (rating BETWEEN 1 AND 5)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ride_messages (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  ride_id BIGINT UNSIGNED NOT NULL,
  sender_user_id BIGINT UNSIGNED NOT NULL,
  body VARCHAR(1000) NOT NULL,
  photo_path VARCHAR(255) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_ride_messages_ride_time (ride_id, created_at, id),
  CONSTRAINT fk_ride_message_ride FOREIGN KEY (ride_id) REFERENCES rides (id),
  CONSTRAINT fk_ride_message_sender FOREIGN KEY (sender_user_id) REFERENCES users (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ride_message_reads (
  ride_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  last_read_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (ride_id, user_id),
  CONSTRAINT fk_ride_message_read_ride FOREIGN KEY (ride_id) REFERENCES rides (id),
  CONSTRAINT fk_ride_message_read_user FOREIGN KEY (user_id) REFERENCES users (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS conversations (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  commuter_user_id BIGINT UNSIGNED NOT NULL,
  rider_user_id BIGINT UNSIGNED NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_conversation_participants (commuter_user_id, rider_user_id),
  CONSTRAINT fk_conversation_commuter FOREIGN KEY (commuter_user_id) REFERENCES commuter_profiles (user_id),
  CONSTRAINT fk_conversation_rider FOREIGN KEY (rider_user_id) REFERENCES rider_profiles (user_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS conversation_messages (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  conversation_id BIGINT UNSIGNED NOT NULL,
  sender_user_id BIGINT UNSIGNED NOT NULL,
  body VARCHAR(1000) NOT NULL,
  photo_path VARCHAR(255) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_conversation_messages_time (conversation_id, created_at, id),
  CONSTRAINT fk_conversation_message_conversation FOREIGN KEY (conversation_id) REFERENCES conversations (id),
  CONSTRAINT fk_conversation_message_sender FOREIGN KEY (sender_user_id) REFERENCES users (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS conversation_message_reads (
  conversation_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  last_read_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (conversation_id, user_id),
  CONSTRAINT fk_conversation_read_conversation FOREIGN KEY (conversation_id) REFERENCES conversations (id),
  CONSTRAINT fk_conversation_read_user FOREIGN KEY (user_id) REFERENCES users (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS financial_accounts (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  owner_user_id BIGINT UNSIGNED NULL,
  name VARCHAR(160) NOT NULL,
  account_type ENUM('BCS', 'BNK', 'Organization', 'External') NOT NULL,
  currency CHAR(3) NOT NULL,
  status ENUM('Active', 'Frozen', 'Closed') NOT NULL DEFAULT 'Active',
  approval_threshold DECIMAL(18,2) NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_financial_account_owner (owner_user_id, status),
  CONSTRAINT fk_financial_account_owner FOREIGN KEY (owner_user_id) REFERENCES users (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS financial_transactions (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  reference VARCHAR(64) NOT NULL,
  idempotency_key VARCHAR(100) NOT NULL,
  transaction_type ENUM('Send', 'Deposit', 'Withdrawal') NOT NULL,
  source_account_id BIGINT UNSIGNED NOT NULL,
  destination_account_id BIGINT UNSIGNED NOT NULL,
  amount DECIMAL(18,2) NOT NULL,
  currency CHAR(3) NOT NULL,
  purpose VARCHAR(255) NOT NULL,
  status ENUM('Pending Approval', 'Approved', 'Processing', 'Completed', 'Rejected', 'Failed', 'Cancelled') NOT NULL DEFAULT 'Pending Approval',
  initiated_by BIGINT UNSIGNED NOT NULL,
  approved_by BIGINT UNSIGNED NULL,
  external_reference VARCHAR(120) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  completed_at DATETIME NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_financial_reference (reference),
  UNIQUE KEY uq_financial_idempotency (initiated_by, idempotency_key),
  UNIQUE KEY uq_financial_external_reference (external_reference),
  KEY idx_financial_status_time (status, created_at),
  KEY idx_financial_accounts (source_account_id, destination_account_id),
  CONSTRAINT fk_transaction_source FOREIGN KEY (source_account_id) REFERENCES financial_accounts (id),
  CONSTRAINT fk_transaction_destination FOREIGN KEY (destination_account_id) REFERENCES financial_accounts (id),
  CONSTRAINT fk_transaction_initiator FOREIGN KEY (initiated_by) REFERENCES users (id),
  CONSTRAINT fk_transaction_approver FOREIGN KEY (approved_by) REFERENCES users (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS financial_approvals (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  transaction_id BIGINT UNSIGNED NOT NULL,
  approver_user_id BIGINT UNSIGNED NOT NULL,
  decision ENUM('Approved', 'Rejected') NOT NULL,
  note VARCHAR(255) NULL,
  decided_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_financial_approval (transaction_id, approver_user_id),
  CONSTRAINT fk_approval_transaction FOREIGN KEY (transaction_id) REFERENCES financial_transactions (id),
  CONSTRAINT fk_approval_user FOREIGN KEY (approver_user_id) REFERENCES users (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ledger_entries (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  transaction_id BIGINT UNSIGNED NOT NULL,
  account_id BIGINT UNSIGNED NOT NULL,
  entry_type ENUM('Debit', 'Credit') NOT NULL,
  amount DECIMAL(18,2) NOT NULL,
  currency CHAR(3) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_ledger_tx_account_type (transaction_id, account_id, entry_type),
  KEY idx_ledger_account_time (account_id, created_at),
  CONSTRAINT fk_ledger_transaction FOREIGN KEY (transaction_id) REFERENCES financial_transactions (id),
  CONSTRAINT fk_ledger_account FOREIGN KEY (account_id) REFERENCES financial_accounts (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS fund_requests (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  reference VARCHAR(64) NOT NULL,
  requesting_account_id BIGINT UNSIGNED NOT NULL,
  intended_source_account_id BIGINT UNSIGNED NOT NULL,
  requested_by BIGINT UNSIGNED NOT NULL,
  idempotency_key VARCHAR(100) NOT NULL,
  amount DECIMAL(18,2) NOT NULL,
  currency CHAR(3) NOT NULL,
  purpose VARCHAR(255) NOT NULL,
  status ENUM('Pending', 'Approved', 'Rejected', 'Cancelled', 'Fulfilled') NOT NULL DEFAULT 'Pending',
  decided_by BIGINT UNSIGNED NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  decided_at DATETIME NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_fund_request_reference (reference),
  UNIQUE KEY uq_fund_request_idempotency (requested_by, idempotency_key),
  KEY idx_fund_request_status (status, created_at),
  CONSTRAINT fk_fund_request_account FOREIGN KEY (requesting_account_id) REFERENCES financial_accounts (id),
  CONSTRAINT fk_fund_request_source FOREIGN KEY (intended_source_account_id) REFERENCES financial_accounts (id),
  CONSTRAINT fk_fund_request_user FOREIGN KEY (requested_by) REFERENCES users (id),
  CONSTRAINT fk_fund_request_decider FOREIGN KEY (decided_by) REFERENCES users (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS bank_accounts (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  financial_account_id BIGINT UNSIGNED NULL,
  bank_name VARCHAR(120) NOT NULL,
  account_name VARCHAR(160) NOT NULL,
  account_number_masked VARCHAR(64) NOT NULL,
  currency CHAR(3) NOT NULL,
  status ENUM('Active', 'Closed') NOT NULL DEFAULT 'Active',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT fk_bank_financial_account FOREIGN KEY (financial_account_id) REFERENCES financial_accounts (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS bank_reconciliations (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  bank_account_id BIGINT UNSIGNED NOT NULL,
  statement_reference VARCHAR(100) NOT NULL,
  statement_balance DECIMAL(18,2) NOT NULL,
  ledger_balance DECIMAL(18,2) NOT NULL,
  discrepancy DECIMAL(18,2) NOT NULL,
  notes VARCHAR(255) NULL,
  reconciled_by BIGINT UNSIGNED NOT NULL,
  reconciled_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_reconciliation_reference (bank_account_id, statement_reference),
  CONSTRAINT fk_reconciliation_bank FOREIGN KEY (bank_account_id) REFERENCES bank_accounts (id),
  CONSTRAINT fk_reconciliation_user FOREIGN KEY (reconciled_by) REFERENCES users (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS bnk_debts (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  reference VARCHAR(64) NOT NULL,
  creditor VARCHAR(160) NOT NULL,
  debtor VARCHAR(160) NOT NULL,
  principal DECIMAL(18,2) NOT NULL,
  currency CHAR(3) NOT NULL,
  interest_rate DECIMAL(7,4) NOT NULL DEFAULT 0,
  due_date DATE NULL,
  status ENUM('Pending', 'Active', 'Partially Paid', 'Paid', 'Overdue', 'Written Off') NOT NULL DEFAULT 'Active',
  created_by BIGINT UNSIGNED NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_debt_reference (reference),
  KEY idx_debt_status_due (status, due_date),
  CONSTRAINT fk_debt_creator FOREIGN KEY (created_by) REFERENCES users (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS debt_payments (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  debt_id BIGINT UNSIGNED NOT NULL,
  reference VARCHAR(64) NOT NULL,
  amount DECIMAL(18,2) NOT NULL,
  currency CHAR(3) NOT NULL,
  payment_date DATE NOT NULL,
  recorded_by BIGINT UNSIGNED NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_debt_payment_reference (reference),
  CONSTRAINT fk_debt_payment_debt FOREIGN KEY (debt_id) REFERENCES bnk_debts (id),
  CONSTRAINT fk_debt_payment_user FOREIGN KEY (recorded_by) REFERENCES users (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS admin_audit_logs (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  actor_user_id BIGINT UNSIGNED NOT NULL,
  action VARCHAR(100) NOT NULL,
  entity_type VARCHAR(80) NOT NULL,
  entity_id BIGINT UNSIGNED NULL,
  details JSON NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_admin_audit_actor_time (actor_user_id, created_at),
  KEY idx_admin_audit_entity (entity_type, entity_id),
  CONSTRAINT fk_admin_audit_actor FOREIGN KEY (actor_user_id) REFERENCES users (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS financial_audit_logs (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  actor_user_id BIGINT UNSIGNED NOT NULL,
  action VARCHAR(100) NOT NULL,
  transaction_id BIGINT UNSIGNED NULL,
  details JSON NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_financial_audit_actor_time (actor_user_id, created_at),
  CONSTRAINT fk_financial_audit_actor FOREIGN KEY (actor_user_id) REFERENCES users (id),
  CONSTRAINT fk_financial_audit_transaction FOREIGN KEY (transaction_id) REFERENCES financial_transactions (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS notifications (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id BIGINT UNSIGNED NOT NULL,
  type VARCHAR(80) NOT NULL,
  title VARCHAR(160) NOT NULL,
  message VARCHAR(500) NOT NULL,
  read_at DATETIME NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_notifications_user_time (user_id, created_at),
  CONSTRAINT fk_notification_user FOREIGN KEY (user_id) REFERENCES users (id)
) ENGINE=InnoDB;

-- Shared appearance customization for Rider and Commuter dashboards.
CREATE TABLE IF NOT EXISTS dashboard_customization_settings (
  role VARCHAR(3) NOT NULL,
  accent_hex VARCHAR(8) NOT NULL DEFAULT 'FF1D63D8',
  appearance VARCHAR(10) NOT NULL DEFAULT 'auto',
  marker_path VARCHAR(255) NULL,
  destination_marker_path VARCHAR(255) NULL,
  updated_by BIGINT UNSIGNED NULL,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (role),
  CONSTRAINT fk_dashboard_customization_updater FOREIGN KEY (updated_by) REFERENCES users(id)
) ENGINE=InnoDB;

INSERT IGNORE INTO dashboard_customization_settings (role, accent_hex, appearance)
VALUES ('CLP', 'FF1D63D8', 'auto'), ('CLB', 'FF1D63D8', 'auto');

-- Passenger app feature toggles managed from the CEO Setter.
CREATE TABLE IF NOT EXISTS passenger_feature_settings (
  feature_key VARCHAR(64) NOT NULL,
  enabled TINYINT(1) NOT NULL DEFAULT 1,
  updated_by BIGINT UNSIGNED NULL,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (feature_key),
  CONSTRAINT fk_passenger_feature_updater FOREIGN KEY (updated_by) REFERENCES users(id)
) ENGINE=InnoDB;

INSERT IGNORE INTO passenger_feature_settings (feature_key, enabled)
VALUES ('direct_search', 1);

-- Commission the platform keeps for each completed ride, held per vehicle type.
-- Mirrors migration 013 so a fresh install gets the same two rows.
CREATE TABLE IF NOT EXISTS ride_commission_settings (
  vehicle_type VARCHAR(80) NOT NULL,
  amount DECIMAL(18,2) NOT NULL DEFAULT 0.00,
  currency CHAR(3) NOT NULL DEFAULT 'PHP',
  updated_by BIGINT UNSIGNED NULL,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (vehicle_type),
  CONSTRAINT fk_commission_updater FOREIGN KEY (updated_by) REFERENCES users (id)
) ENGINE=InnoDB;

INSERT IGNORE INTO ride_commission_settings (vehicle_type, amount, currency)
VALUES ('Motorcycle', 0.00, 'PHP'), ('Car/Taxi', 0.00, 'PHP');

-- Points each account holds, and the ledger behind them. Mirrors migration 014.
-- The balance is signed: a ride is charged when the rider accepts and is never
-- refunded, so an account can end up owing.
CREATE TABLE IF NOT EXISTS point_balances (
  user_id BIGINT UNSIGNED NOT NULL,
  account_role VARCHAR(3) NOT NULL,
  balance DECIMAL(18,2) NOT NULL DEFAULT 0.00,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, account_role),
  CONSTRAINT fk_point_balance_user FOREIGN KEY (user_id) REFERENCES users (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS point_transactions (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id BIGINT UNSIGNED NOT NULL,
  account_role VARCHAR(3) NOT NULL,
  entry_type ENUM('Credit', 'Debit') NOT NULL,
  kind ENUM('Top-up', 'Ride commission', 'Reversal') NOT NULL,
  amount DECIMAL(18,2) NOT NULL,
  balance_after DECIMAL(18,2) NOT NULL,
  ride_id BIGINT UNSIGNED NULL,
  reverts_transaction_id BIGINT UNSIGNED NULL,
  vehicle_type VARCHAR(80) NULL,
  created_by BIGINT UNSIGNED NULL,
  note VARCHAR(255) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_point_ride_charge (ride_id, user_id, account_role, kind),
  UNIQUE KEY uq_point_reverts (reverts_transaction_id),
  KEY idx_point_transactions_user_time (user_id, created_at),
  CONSTRAINT fk_point_transaction_user FOREIGN KEY (user_id) REFERENCES users (id),
  CONSTRAINT fk_point_transaction_ride FOREIGN KEY (ride_id) REFERENCES rides (id),
  CONSTRAINT fk_point_transaction_reverted FOREIGN KEY (reverts_transaction_id)
    REFERENCES point_transactions (id),
  CONSTRAINT fk_point_transaction_creator FOREIGN KEY (created_by) REFERENCES users (id)
) ENGINE=InnoDB;

-- User-submitted top-ups and the receive accounts they are sent to. Mirrors
-- migration 016; the proof photo is deleted once decided, the row is the receipt.
CREATE TABLE IF NOT EXISTS topup_channels (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(80) NOT NULL,
  account_name VARCHAR(160) NOT NULL,
  account_number VARCHAR(64) NOT NULL,
  status ENUM('Active', 'Inactive') NOT NULL DEFAULT 'Active',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS topup_requests (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  reference VARCHAR(40) NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  account_role VARCHAR(3) NOT NULL,
  channel_id BIGINT UNSIGNED NULL,
  channel_name VARCHAR(80) NOT NULL,
  channel_account_number VARCHAR(64) NOT NULL,
  amount DECIMAL(18,2) NOT NULL,
  points_amount DECIMAL(18,2) NULL,
  points_awarded DECIMAL(18,2) NULL,
  points_deducted DECIMAL(18,2) NOT NULL DEFAULT 0.00,
  proof_path VARCHAR(255) NULL,
  status ENUM('Pending', 'Completed', 'Rejected') NOT NULL DEFAULT 'Pending',
  note VARCHAR(255) NULL,
  point_transaction_id BIGINT UNSIGNED NULL,
  decided_by BIGINT UNSIGNED NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  decided_at TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_topup_reference (reference),
  KEY idx_topup_user_time (user_id, created_at),
  KEY idx_topup_status (status),
  CONSTRAINT fk_topup_user FOREIGN KEY (user_id) REFERENCES users (id),
  CONSTRAINT fk_topup_channel FOREIGN KEY (channel_id) REFERENCES topup_channels (id),
  CONSTRAINT fk_topup_decider FOREIGN KEY (decided_by) REFERENCES users (id),
  CONSTRAINT fk_topup_transaction FOREIGN KEY (point_transaction_id)
    REFERENCES point_transactions (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS topup_point_settings (
  id TINYINT UNSIGNED NOT NULL,
  deduction_points DECIMAL(18,2) NOT NULL DEFAULT 0.00,
  updated_by BIGINT UNSIGNED NULL,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT fk_topup_point_settings_updater
    FOREIGN KEY (updated_by) REFERENCES users (id)
) ENGINE=InnoDB;

INSERT IGNORE INTO topup_point_settings (id, deduction_points)
VALUES (1, 0.00);

INSERT IGNORE INTO roles (name) VALUES
  ('CEO'), ('AXMA'), ('AEX'), ('NAV'), ('CLP'), ('CLB'), ('BCS'), ('BNK');

INSERT IGNORE INTO permissions (name) VALUES
  ('accounts.create'), ('accounts.list'), ('accounts.status'),
  ('rides.manage'), ('rides.request'), ('rides.accept'), ('rides.track'),
  ('locations.update'), ('locations.nearby_riders'), ('locations.nearby_requests'),
  ('finance.manage'), ('finance.approve'), ('finance.report'),
  ('banking.manage'), ('banking.reconcile'), ('debts.manage');

INSERT IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
JOIN permissions p ON
  (r.name = 'CEO' AND p.name IN ('accounts.create', 'accounts.list', 'accounts.status', 'rides.manage', 'finance.manage', 'finance.approve', 'finance.report', 'banking.manage', 'banking.reconcile', 'debts.manage'))
  OR (r.name = 'AXMA' AND p.name IN ('accounts.create', 'accounts.list', 'accounts.status', 'rides.manage', 'finance.report'))
  OR (r.name = 'AEX' AND p.name IN ('accounts.create', 'accounts.list', 'accounts.status', 'rides.manage', 'finance.report'))
  OR (r.name = 'NAV' AND p.name IN ('accounts.create', 'accounts.list', 'accounts.status', 'rides.manage', 'finance.report'))
  OR (r.name = 'CLP' AND p.name IN ('rides.accept', 'locations.update', 'locations.nearby_requests', 'rides.track'))
  OR (r.name = 'CLB' AND p.name IN ('rides.request', 'locations.nearby_riders', 'rides.track'))
  OR (r.name = 'BCS' AND p.name IN ('finance.manage', 'finance.approve', 'finance.report'))
  OR (r.name = 'BNK' AND p.name IN ('banking.manage', 'banking.reconcile', 'debts.manage', 'finance.report'));

SET FOREIGN_KEY_CHECKS = 1;
