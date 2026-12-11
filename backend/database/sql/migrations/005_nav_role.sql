INSERT IGNORE INTO roles (name) VALUES ('NAV');

INSERT IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
JOIN permissions p ON p.name IN (
  'accounts.create', 'accounts.list', 'accounts.status', 'rides.manage', 'finance.report'
)
WHERE r.name = 'NAV';
