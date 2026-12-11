USE `ibs-rides`;

ALTER TABLE ride_requests
  MODIFY COLUMN status ENUM(
    'Requested',
    'Scheduled',
    'Accepted',
    'Completed',
    'Cancelled',
    'Rejected',
    'Expired'
  ) NOT NULL DEFAULT 'Requested',
  ADD COLUMN scheduled_pickup_at DATETIME NULL AFTER idempotency_key,
  ADD KEY idx_ride_request_scheduled (status, scheduled_pickup_at);
