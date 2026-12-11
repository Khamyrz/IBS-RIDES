USE `ibs-rides`;

ALTER TABLE topup_requests
  ADD COLUMN IF NOT EXISTS points_awarded DECIMAL(18,2) NULL AFTER points_amount,
  ADD COLUMN IF NOT EXISTS points_deducted DECIMAL(18,2) NOT NULL DEFAULT 0.00 AFTER points_awarded;

UPDATE topup_requests
SET points_awarded = COALESCE(points_amount, amount)
WHERE status = 'Completed' AND points_awarded IS NULL;

CREATE TABLE IF NOT EXISTS topup_point_settings (
  id TINYINT UNSIGNED NOT NULL,
  deduction_points DECIMAL(18,2) NOT NULL DEFAULT 0.00,
  updated_by BIGINT UNSIGNED NULL,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT fk_topup_point_settings_updater
    FOREIGN KEY (updated_by) REFERENCES users (id)
) ENGINE=InnoDB;

INSERT IGNORE INTO topup_point_settings (id, deduction_points)
VALUES (1, 0.00);
