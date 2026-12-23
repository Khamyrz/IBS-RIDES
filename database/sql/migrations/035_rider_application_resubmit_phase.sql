ALTER TABLE rider_registration_applications
  ADD COLUMN resubmit_phase VARCHAR(32) NULL AFTER status,
  ADD COLUMN decline_reason VARCHAR(500) NULL AFTER resubmit_phase;
