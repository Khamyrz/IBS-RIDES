USE `ibs-rides`;

ALTER TABLE vehicles
  ADD COLUMN vehicle_type ENUM('Car/Taxi', 'Motorcycle')
    NOT NULL DEFAULT 'Motorcycle' AFTER plate_number;
