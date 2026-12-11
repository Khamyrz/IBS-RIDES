USE `ibs-rides`;

CREATE TABLE IF NOT EXISTS dashboard_customization_settings (
  role VARCHAR(3) NOT NULL,
  accent_hex VARCHAR(8) NOT NULL DEFAULT 'FF1D63D8',
  appearance VARCHAR(10) NOT NULL DEFAULT 'auto',
  marker_path VARCHAR(255) NULL,
  destination_marker_path VARCHAR(255) NULL,
  updated_by BIGINT UNSIGNED NULL,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (role),
  CONSTRAINT fk_dashboard_customization_updater FOREIGN KEY (updated_by) REFERENCES users(id)
) ENGINE=InnoDB;

INSERT IGNORE INTO dashboard_customization_settings (role, accent_hex, appearance, marker_path)
VALUES ('CLP', 'FF1D63D8', 'auto', NULL), ('CLB', 'FF1D63D8', 'auto', NULL);
