-- Record the seed snapshot revision used by the production import.
-- The import_seed binary applies the competition rows and nav_json atomically
-- with its own data import workflow after deployment.
INSERT INTO app_meta (key, value)
VALUES ('snapshot_import_revision', '6aaffad')
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;
