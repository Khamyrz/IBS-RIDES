USE `ibs-rides`;

CREATE TABLE commuter_saved_places (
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
