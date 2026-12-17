CREATE TABLE admin_registration_state (
  id TINYINT UNSIGNED NOT NULL,
  admin_user_id BIGINT UNSIGNED NULL,
  registered_at DATETIME NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_admin_registration_user (admin_user_id),
  CONSTRAINT fk_admin_registration_user FOREIGN KEY (admin_user_id) REFERENCES users (id)
) ENGINE=InnoDB;

INSERT INTO admin_registration_state (id) VALUES (1);

UPDATE admin_registration_state
SET admin_user_id = (
      SELECT u.id
      FROM users u
      JOIN roles r ON r.id = u.role_id
      WHERE r.name = 'CEO'
      ORDER BY u.id
      LIMIT 1
    ),
    registered_at = (
      SELECT u.created_at
      FROM users u
      JOIN roles r ON r.id = u.role_id
      WHERE r.name = 'CEO'
      ORDER BY u.id
      LIMIT 1
    )
WHERE id = 1;
