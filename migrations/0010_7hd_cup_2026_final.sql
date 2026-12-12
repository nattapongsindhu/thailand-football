-- 7HD Champion Cup (Thai Youth League Cup U18) 2026: record the 6 Dec 2026
-- third-place match and final results (Suphachalasai Stadium). Debsirin School
-- win the final 4-2 over Tha Kham Pittayakhom School; Wichutit School take
-- third with a 7-3 win over Assumption College Thonburi. Mirrors the reviewed
-- seed snapshot; team names, scores and statuses only.
--
-- Migrations run before import_seed, so on a fresh database the season row may
-- not exist yet. In that case these statements are no-ops and import_seed
-- writes the same values from data/seed.json.

INSERT INTO cup_rounds (id, season_key, name, date_label, clubs, status, note, sort_order)
SELECT v.id, v.season_key, v.name, v.date_label, v.clubs, v.status, v.note, v.sort_order
FROM (VALUES
    ('round-thai-youth-league-cup-u18-third-place', 'thai-youth-league-cup-u18:2026', 'Third-place match', '6 Dec 2026', 2, 'done', '3rd place: Wichutit School', 3),
    ('round-thai-youth-league-cup-u18-final', 'thai-youth-league-cup-u18:2026', 'Final', '6 Dec 2026', 2, 'done', 'Champion: Debsirin School · Runner-up: Tha Kham Pittayakhom School', 4)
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

INSERT INTO cup_ties (id, season_key, round_id, stage, home_name, away_name, home_goals, away_goals, status, note, sort_order, winner_name, winner_basis)
SELECT v.id, v.season_key, v.round_id, v.stage, v.home_name, v.away_name, v.home_goals, v.away_goals, v.status, v.note, v.sort_order, v.winner_name, v.winner_basis
FROM (VALUES
    ('tie-thai-youth-league-cup-u18-third-place-assumption-thonburi-wichutit', 'thai-youth-league-cup-u18:2026', 'round-thai-youth-league-cup-u18-third-place', 'Third-place match', 'Assumption College Thonburi', 'Wichutit School', 3, 7, 'FT', '', 1, 'Wichutit School', 'full time'),
    ('tie-thai-youth-league-cup-u18-final-tha-kham-debsirin', 'thai-youth-league-cup-u18:2026', 'round-thai-youth-league-cup-u18-final', 'Final', 'Tha Kham Pittayakhom School', 'Debsirin School', 2, 4, 'FT', '', 1, 'Debsirin School', 'final')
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
