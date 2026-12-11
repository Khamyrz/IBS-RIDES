USE `ibs-rides`;

ALTER TABLE vehicles
  ADD COLUMN approval_status ENUM('Pending Approval', 'Approved', 'Rejected')
    NOT NULL DEFAULT 'Pending Approval' AFTER plate_number;
