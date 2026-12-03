-- 7HD Champion Cup (Thai Youth League Cup U18) 2026: record the quarter-final
-- and semi-final results and add the final pairing. Mirrors the reviewed seed
-- snapshot; team names and scores only.
--
-- Migrations run before import_seed, so on a fresh database the season row may
-- not exist yet. In that case these statements are no-ops and import_seed
-- writes the same values from data/seed.json.

UPDATE cup_rounds
SET status = 'done',
    note = '4 matches · 24 goals'
WHERE id = 'round-thai-youth-league-cup-u18-quarter-finals';

INSERT INTO cup_rounds (id, season_key, name, date_label, clubs, status, note, sort_order)
SELECT v.id, v.season_key, v.name, v.date_label, v.clubs, v.status, v.note, v.sort_order
FROM (VALUES
    ('round-thai-youth-league-cup-u18-semi-finals', 'thai-youth-league-cup-u18:2026', 'Semi-finals', '2 Dec 2026', 4, 'done', '2 matches · 7 goals', 2),
    ('round-thai-youth-league-cup-u18-final', 'thai-youth-league-cup-u18:2026', 'Final', '6 Dec 2026', 2, 'upcoming', 'Scheduled 6 Dec 2026', 3)
) AS v(id, season_key, name, date_label, clubs, status, note, sort_order)
WHERE EXISTS (SELECT 1 FROM seasons WHERE seasons.season_key = 'thai-youth-league-cup-u18:2026')
ON CONFLICT (id) DO UPDATE SET
    season_key = EXCLUDED.season_key,
    name = EXCLUDED.name,
    date_label = EXCLUDED.date_label,
    clubs = EXCLUDED.clubs,
    status = EXCLUDED.status,
    note = EXCLUDED.note,
    sort_order = EXCLUDED.sort_order;

UPDATE cup_ties
SET home_goals = 6,
    away_goals = 3,
    status = 'FT',
    winner_name = 'Assumption College Thonburi',
    winner_basis = 'full time'
WHERE id = 'tie-thai-youth-league-cup-u18-quarter-final-assumption-thonburi-assumption';

UPDATE cup_ties
SET home_goals = 2,
    away_goals = 1,
    status = 'FT',
    winner_name = 'Tha Kham Pittayakhom School',
    winner_basis = 'full time'
WHERE id = 'tie-thai-youth-league-cup-u18-quarter-final-tha-kham-assumption-sriracha';

UPDATE cup_ties
SET home_goals = 6,
    away_goals = 1,
    status = 'FT',
    winner_name = 'Wichutit School',
    winner_basis = 'full time'
WHERE id = 'tie-thai-youth-league-cup-u18-quarter-final-wichutit-wat-sutthi';

UPDATE cup_ties
SET home_goals = 3,
    away_goals = 2,
    status = 'FT',
    winner_name = 'Debsirin School',
    winner_basis = 'full time'
WHERE id = 'tie-thai-youth-league-cup-u18-quarter-final-debsirin-kanthararom';

INSERT INTO cup_ties (id, season_key, round_id, stage, home_name, away_name, home_goals, away_goals, status, note, sort_order, winner_name, winner_basis)
SELECT v.id, v.season_key, v.round_id, v.stage, v.home_name, v.away_name, v.home_goals, v.away_goals, v.status, v.note, v.sort_order, v.winner_name, v.winner_basis
FROM (VALUES
    ('tie-thai-youth-league-cup-u18-semi-final-tha-kham-assumption-thonburi', 'thai-youth-league-cup-u18:2026', 'round-thai-youth-league-cup-u18-semi-finals', 'Semi-finals', 'Tha Kham Pittayakhom School', 'Assumption College Thonburi', 3, 1, 'FT', '', 1, 'Tha Kham Pittayakhom School', 'full time'),
    ('tie-thai-youth-league-cup-u18-semi-final-debsirin-wichutit', 'thai-youth-league-cup-u18:2026', 'round-thai-youth-league-cup-u18-semi-finals', 'Semi-finals', 'Debsirin School', 'Wichutit School', 2, 1, 'FT', '', 2, 'Debsirin School', 'full time'),
    ('tie-thai-youth-league-cup-u18-final-tha-kham-debsirin', 'thai-youth-league-cup-u18:2026', 'round-thai-youth-league-cup-u18-final', 'Final', 'Tha Kham Pittayakhom School', 'Debsirin School', NULL, NULL, 'Upcoming', '', 1, NULL, NULL)
) AS v(id, season_key, round_id, stage, home_name, away_name, home_goals, away_goals, status, note, sort_order, winner_name, winner_basis)
WHERE EXISTS (SELECT 1 FROM seasons WHERE seasons.season_key = 'thai-youth-league-cup-u18:2026')
ON CONFLICT (id) DO UPDATE SET
    season_key = EXCLUDED.season_key,
    round_id = EXCLUDED.round_id,
    stage = EXCLUDED.stage,
    home_name = EXCLUDED.home_name,
    away_name = EXCLUDED.away_name,
    home_goals = EXCLUDED.home_goals,
    away_goals = EXCLUDED.away_goals,
    status = EXCLUDED.status,
    note = EXCLUDED.note,
    sort_order = EXCLUDED.sort_order,
    winner_name = EXCLUDED.winner_name,
    winner_basis = EXCLUDED.winner_basis;
