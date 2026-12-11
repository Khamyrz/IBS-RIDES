USE `ibs-rides`;

ALTER TABLE ride_requests
  ADD COLUMN selected_rider_user_id BIGINT UNSIGNED NULL AFTER commuter_user_id,
  ADD KEY idx_ride_request_selected_rider (selected_rider_user_id, status),
  ADD CONSTRAINT fk_ride_request_selected_rider
    FOREIGN KEY (selected_rider_user_id) REFERENCES rider_profiles (user_id);

CREATE TABLE ride_messages (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  ride_id BIGINT UNSIGNED NOT NULL,
  sender_user_id BIGINT UNSIGNED NOT NULL,
  body VARCHAR(1000) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_ride_messages_ride_time (ride_id, created_at, id),
  CONSTRAINT fk_ride_message_ride FOREIGN KEY (ride_id) REFERENCES rides (id),
  CONSTRAINT fk_ride_message_sender FOREIGN KEY (sender_user_id) REFERENCES users (id)
) ENGINE=InnoDB;
