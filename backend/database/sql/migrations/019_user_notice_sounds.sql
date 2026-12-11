USE `ibs-rides`;

CREATE TABLE user_notice_sounds (
  user_id BIGINT UNSIGNED NOT NULL,
  success_path VARCHAR(255) NULL,
  success_upload_path VARCHAR(255) NULL,
  revert_path VARCHAR(255) NULL,
  revert_upload_path VARCHAR(255) NULL,
  PRIMARY KEY (user_id),
  CONSTRAINT fk_user_notice_sounds_user FOREIGN KEY (user_id) REFERENCES users (id)
) ENGINE=InnoDB;
