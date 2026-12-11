USE `ibs-rides`;

ALTER TABLE vehicles
  ADD COLUMN photo_path VARCHAR(255) NULL AFTER vehicle_type;

CREATE TABLE IF NOT EXISTS ride_ratings (
  id BIGINT(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  ride_id BIGINT(20) UNSIGNED NOT NULL,
  rider_user_id BIGINT(20) UNSIGNED NOT NULL,
  commuter_user_id BIGINT(20) UNSIGNED NOT NULL,
  rating TINYINT(3) UNSIGNED NOT NULL,
  comment VARCHAR(280) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (id),
  UNIQUE KEY uq_ride_rating (ride_id),
  KEY idx_ride_ratings_rider (rider_user_id),
  CONSTRAINT fk_ride_rating_ride FOREIGN KEY (ride_id) REFERENCES rides (id),
  CONSTRAINT fk_ride_rating_rider FOREIGN KEY (rider_user_id) REFERENCES rider_profiles (user_id),
  CONSTRAINT fk_ride_rating_commuter FOREIGN KEY (commuter_user_id) REFERENCES commuter_profiles (user_id),
  CONSTRAINT chk_ride_rating_range CHECK (rating BETWEEN 1 AND 5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
