-- Owner-approved sidebar subtitle for the 7HD Champion Cup entry.
-- The navigation tree lives in app_meta.nav_json, so update it in place;
-- import_seed writes the same value from data/seed.json.
UPDATE app_meta
SET value = replace(
        value,
        '(ฟุตบอลนักเรียน ช่อง 7 สี)',
        '(ฟุตบอลนักเรียน แชมป์กีฬา 7HD)'
    )
WHERE key = 'nav_json'
  AND value LIKE '%(ฟุตบอลนักเรียน ช่อง 7 สี)%';
