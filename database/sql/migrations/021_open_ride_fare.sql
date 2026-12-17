USE `ibs-rides`;

ALTER TABLE rides
  ADD COLUMN fare_amount DECIMAL(10,2) NULL AFTER status;
