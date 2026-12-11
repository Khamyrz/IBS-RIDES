USE `ibs-rides`;

CREATE TABLE conversations (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  commuter_user_id BIGINT UNSIGNED NOT NULL,
  rider_user_id BIGINT UNSIGNED NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_conversation_participants (commuter_user_id, rider_user_id),
  CONSTRAINT fk_conversation_commuter FOREIGN KEY (commuter_user_id) REFERENCES commuter_profiles (user_id),
  CONSTRAINT fk_conversation_rider FOREIGN KEY (rider_user_id) REFERENCES rider_profiles (user_id)
) ENGINE=InnoDB;

CREATE TABLE conversation_messages (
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

CREATE TABLE conversation_message_reads (
  conversation_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  last_read_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (conversation_id, user_id),
  CONSTRAINT fk_conversation_read_conversation FOREIGN KEY (conversation_id) REFERENCES conversations (id),
  CONSTRAINT fk_conversation_read_user FOREIGN KEY (user_id) REFERENCES users (id)
) ENGINE=InnoDB;

INSERT INTO conversations (commuter_user_id, rider_user_id)
SELECT DISTINCT r.commuter_user_id, r.rider_user_id
FROM rides r
JOIN ride_messages m ON m.ride_id = r.id;

INSERT INTO conversation_messages
  (conversation_id, sender_user_id, body, photo_path, created_at)
SELECT c.id, m.sender_user_id, m.body, m.photo_path, m.created_at
FROM ride_messages m
JOIN rides r ON r.id = m.ride_id
JOIN conversations c
  ON c.commuter_user_id = r.commuter_user_id
 AND c.rider_user_id = r.rider_user_id
ORDER BY m.created_at, m.id;

INSERT INTO conversation_message_reads (conversation_id, user_id, last_read_id)
SELECT c.id, participants.user_id, MAX(m.id)
FROM conversations c
JOIN (
  SELECT conversation_id, id
  FROM conversation_messages
) m ON m.conversation_id = c.id
JOIN (
  SELECT id AS conversation_id, commuter_user_id AS user_id FROM conversations
  UNION ALL
  SELECT id AS conversation_id, rider_user_id AS user_id FROM conversations
) participants ON participants.conversation_id = c.id
GROUP BY c.id, participants.user_id;
