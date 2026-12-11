USE `ibs-rides`;

-- Per-participant position in a ride's thread, so the Messages tab can carry an
-- unread count. Opening the thread is what marks it read; nothing else does.
CREATE TABLE IF NOT EXISTS ride_message_reads (
  ride_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  last_read_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (ride_id, user_id),
  CONSTRAINT fk_ride_message_read_ride FOREIGN KEY (ride_id) REFERENCES rides (id),
  CONSTRAINT fk_ride_message_read_user FOREIGN KEY (user_id) REFERENCES users (id)
) ENGINE=InnoDB;
