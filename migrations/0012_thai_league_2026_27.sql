-- Thai League 1 and Thai League 2: add the 2026/27 season snapshot captured on
-- 12 Dec 2026 from owner-supplied Soccerway screenshots and text extraction
-- (live page cross-checked the same day). Records: mid-season overall standings
-- (T1: 16 clubs, Prachuap 24 pts; T2: 18 clubs, Khonkaen Utd. 32 pts), the
-- upcoming fixtures listed to 22 Dec 2026 (T1) and 26 Dec 2026 (T2), and the
-- source registry entries. Snapshot data, not a live feed: kickoff times and
-- round numbers were not published at capture and stay TBD. Mirrors the seed
-- snapshot exactly.
--
-- Migrations run before import_seed; rows are upserted so the migration works
-- whether or not the seed snapshot has already been imported.

-- Source registry
INSERT INTO sources (id, title, url, retrieved_at, kind, note)
VALUES
    ('soccerway-tl1-2026-27', 'Thai League 1 2026/27 standings snapshot (Soccerway)', 'https://us.soccerway.com/thailand/thai-league-1/', '2026-12-12', 'secondary', 'Mid-season snapshot supplied by the owner on 12 Dec 2026 (screenshots + text extraction); cross-checked against the live Soccerway page the same day: 2026/27 season, 16 clubs, Prachuap lead on 24 points, season window 4 Sep 2026 - 30 May 2027, fixtures listed to 22 Dec 2026. Standings rows kept exactly as captured.'),
    ('soccerway-tl2-2026-27', 'Thai League 2 2026/27 standings snapshot (Soccerway)', 'https://us.soccerway.com/thailand/thai-league-2/standings/GrvIOrFb/standings/overall/', '2026-12-12', 'secondary', 'Mid-season snapshot supplied by the owner on 12 Dec 2026 (screenshots + text extraction): 2026/27 season, 18 clubs, Khonkaen Utd. lead on 32 points, fixtures listed to 26 Dec 2026. Standings rows kept exactly as captured.')
ON CONFLICT (id) DO UPDATE SET
    title = EXCLUDED.title,
    url = EXCLUDED.url,
    retrieved_at = EXCLUDED.retrieved_at,
    kind = EXCLUDED.kind,
    note = EXCLUDED.note;

-- Season rows and the competition/source links
INSERT INTO seasons (season_key, competition_id, season_id, label, is_current, verified, captured_at, age_group)
VALUES
    ('thai-league-1:2026-27', 'thai-league-1', '2026-27', '2026/27', TRUE, FALSE, '2026-12-12', NULL),
    ('thai-league-2:2026-27', 'thai-league-2', '2026-27', '2026/27', TRUE, FALSE, '2026-12-12', NULL)
ON CONFLICT (season_key) DO UPDATE SET
    label = EXCLUDED.label,
    is_current = EXCLUDED.is_current,
    verified = EXCLUDED.verified,
    captured_at = EXCLUDED.captured_at;

UPDATE seasons SET is_current = FALSE
WHERE season_key IN ('thai-league-1:2025-26', 'thai-league-2:2025-26');

INSERT INTO competition_sources (competition_id, source_id)
VALUES
    ('thai-league-1', 'soccerway-tl1-2026-27'),
    ('thai-league-2', 'soccerway-tl2-2026-27')
ON CONFLICT DO NOTHING;

INSERT INTO season_sources (season_key, source_id)
VALUES
    ('thai-league-1:2026-27', 'soccerway-tl1-2026-27'),
    ('thai-league-2:2026-27', 'soccerway-tl2-2026-27')
ON CONFLICT DO NOTHING;

-- Group and the clubs (teams already imported keep their identities)
INSERT INTO season_groups (group_key, season_key, group_id, name, sort_order, validation_status, validation_messages)
VALUES
    ('thai-league-1:2026-27:overall', 'thai-league-1:2026-27', 'overall', 'Overall', 0, 'ok', '{}'),
    ('thai-league-2:2026-27:overall', 'thai-league-2:2026-27', 'overall', 'Overall', 0, 'ok', '{}')
ON CONFLICT (group_key) DO UPDATE SET
    name = EXCLUDED.name,
    validation_status = EXCLUDED.validation_status,
    validation_messages = EXCLUDED.validation_messages;

INSERT INTO teams (id, canonical_name, identity_status, notes)
VALUES
    ('team-ayutthaya-utd', 'Ayutthaya Utd', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-bangkok-utd', 'Bangkok Utd', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-buriram-united', 'Buriram', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-chainat', 'Chainat', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-chanthaburi', 'Chanthaburi', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-chiang-mai-fc', 'Chiangmai Utd', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-chiangrai-utd', 'Chiangrai Utd', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-chonburi', 'Chonburi', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-fc-satun', 'Satun FC', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-kanchanaburi', 'Kanchanaburi', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-kasetsart', 'Kasetsart', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-khon-kaen-united', 'Khonkaen Utd.', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-lamphun-warrior', 'Lamphun Warrior', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-mahasarakham', 'Mahasarakham', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-muang-loei-united', 'Muang Loei', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-muang-thong-utd', 'Muang Thong Utd', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-nakhon-pathom', 'Nakhon Pathom', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-nakhon-ratchasima', 'Nakhon Ratchasima FC', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-nong-bua-pitchaya', 'Nong Bua Pitchaya', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-pathum-united', 'Pathum United', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-pattani', 'Pattani', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-pattaya-united', 'Pattaya United', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-phrae', 'Phrae', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-police-tero', 'Police Tero', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-port-fc', 'Port FC', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-prachuap', 'Prachuap', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-raisalai-united', 'Rasisalai Utd', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-ratchaburi', 'Ratchaburi', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-rayong-fc', 'Rayong FC', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-sisaket-united', 'Sisaket United', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-songkhla', 'Songkhla', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-sukhothai', 'Sukhothai', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-uthai-thani', 'Uthai Thani', 'imported', 'Imported from owner-supplied snapshot'),
    ('team-uttaradit', 'Uttaradit', 'imported', 'Imported from owner-supplied snapshot')
ON CONFLICT (id) DO NOTHING;

-- Participations (rank order)
INSERT INTO participations (season_key, group_key, team_id, display_name, sort_order)
VALUES
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-prachuap', 'Prachuap', 0),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-bangkok-utd', 'Bangkok Utd', 1),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-buriram-united', 'Buriram', 2),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-port-fc', 'Port FC', 3),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-ayutthaya-utd', 'Ayutthaya Utd', 4),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-uthai-thani', 'Uthai Thani', 5),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-rayong-fc', 'Rayong FC', 6),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-sukhothai', 'Sukhothai', 7),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-ratchaburi', 'Ratchaburi', 8),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-sisaket-united', 'Sisaket United', 9),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-lamphun-warrior', 'Lamphun Warrior', 10),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-chiangrai-utd', 'Chiangrai Utd', 11),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-pathum-united', 'Pathum United', 12),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-chonburi', 'Chonburi', 13),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-pattani', 'Pattani', 14),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-raisalai-united', 'Rasisalai Utd', 15),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-khon-kaen-united', 'Khonkaen Utd.', 0),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-kanchanaburi', 'Kanchanaburi', 1),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-nong-bua-pitchaya', 'Nong Bua Pitchaya', 2),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-muang-thong-utd', 'Muang Thong Utd', 3),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-phrae', 'Phrae', 4),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-nakhon-ratchasima', 'Nakhon Ratchasima FC', 5),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-fc-satun', 'Satun FC', 6),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-nakhon-pathom', 'Nakhon Pathom', 7),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-uttaradit', 'Uttaradit', 8),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-chanthaburi', 'Chanthaburi', 9),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-chainat', 'Chainat', 10),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-pattaya-united', 'Pattaya United', 11),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-muang-loei-united', 'Muang Loei', 12),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-chiang-mai-fc', 'Chiangmai Utd', 13),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-songkhla', 'Songkhla', 14),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-police-tero', 'Police Tero', 15),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-mahasarakham', 'Mahasarakham', 16),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-kasetsart', 'Kasetsart', 17)
ON CONFLICT (season_key, group_key, team_id) DO UPDATE SET
    display_name = EXCLUDED.display_name,
    sort_order = EXCLUDED.sort_order;

-- Standings snapshot (captured_at 2026-12-12)
INSERT INTO standings
    (season_key, group_key, team_id, captured_at, rank, played, won, drawn, lost,
     goals_for, goals_against, goal_difference, points, form, zone)
VALUES
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-prachuap', '2026-12-12', 1, 11, 7, 3, 1, 16, 8, 8, 24, ARRAY['W', 'D', 'D', 'W', 'W']::text[], 'z-champ'),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-bangkok-utd', '2026-12-12', 2, 11, 7, 2, 2, 19, 7, 12, 23, ARRAY['W', 'D', 'W', 'W', 'W']::text[], 'z-champ'),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-buriram-united', '2026-12-12', 3, 10, 6, 3, 1, 20, 11, 9, 21, ARRAY['D', 'D', 'W', 'W', 'L']::text[], 'z-champ2'),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-port-fc', '2026-12-12', 4, 10, 6, 3, 1, 19, 10, 9, 21, ARRAY['W', 'D', 'D', 'D', 'W']::text[], ''),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-ayutthaya-utd', '2026-12-12', 5, 12, 5, 4, 3, 19, 14, 5, 19, ARRAY['D', 'D', 'D', 'L', 'W']::text[], ''),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-uthai-thani', '2026-12-12', 6, 11, 4, 4, 3, 21, 18, 3, 16, ARRAY['D', 'D', 'W', 'D', 'L']::text[], ''),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-rayong-fc', '2026-12-12', 7, 11, 4, 3, 4, 17, 21, -4, 15, ARRAY['W', 'D', 'W', 'L', 'L']::text[], ''),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-sukhothai', '2026-12-12', 8, 12, 4, 3, 5, 18, 24, -6, 15, ARRAY['D', 'L', 'D', 'W', 'D']::text[], ''),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-ratchaburi', '2026-12-12', 9, 11, 4, 2, 5, 20, 15, 5, 14, ARRAY['L', 'D', 'L', 'L', 'W']::text[], ''),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-sisaket-united', '2026-12-12', 10, 10, 4, 2, 4, 16, 18, -2, 14, ARRAY['W', 'D', 'L', 'L', 'W']::text[], ''),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-lamphun-warrior', '2026-12-12', 11, 12, 4, 2, 6, 18, 21, -3, 14, ARRAY['L', 'L', 'W', 'L', 'D']::text[], ''),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-chiangrai-utd', '2026-12-12', 12, 11, 3, 4, 4, 19, 14, 5, 13, ARRAY['D', 'D', 'W', 'W', 'D']::text[], ''),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-pathum-united', '2026-12-12', 13, 9, 3, 4, 2, 13, 9, 4, 13, ARRAY['D', 'W', 'L', 'W', 'D']::text[], ''),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-chonburi', '2026-12-12', 14, 11, 3, 1, 7, 13, 18, -5, 10, ARRAY['W', 'L', 'L', 'D', 'W']::text[], 'z-rel'),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-pattani', '2026-12-12', 15, 11, 2, 1, 8, 10, 28, -18, 7, ARRAY['L', 'L', 'L', 'L', 'W']::text[], 'z-rel'),
    ('thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'team-raisalai-united', '2026-12-12', 16, 11, 0, 1, 10, 12, 34, -22, 1, ARRAY['L', 'L', 'L', 'L', 'L']::text[], 'z-rel'),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-khon-kaen-united', '2026-12-12', 1, 15, 10, 2, 3, 28, 17, 11, 32, ARRAY['W', 'L', 'W', 'D', 'D']::text[], 'z-promo'),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-kanchanaburi', '2026-12-12', 2, 14, 7, 6, 1, 31, 16, 15, 27, ARRAY['W', 'W', 'D', 'W', 'W']::text[], 'z-promo'),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-nong-bua-pitchaya', '2026-12-12', 3, 15, 7, 3, 5, 35, 25, 10, 24, ARRAY['L', 'W', 'L', 'W', 'L']::text[], 'z-playoff'),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-muang-thong-utd', '2026-12-12', 4, 14, 7, 3, 4, 21, 15, 6, 24, ARRAY['W', 'D', 'W', 'W', 'L']::text[], 'z-playoff'),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-phrae', '2026-12-12', 5, 15, 6, 5, 4, 17, 15, 2, 23, ARRAY['D', 'D', 'W', 'D', 'W']::text[], ''),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-nakhon-ratchasima', '2026-12-12', 6, 15, 6, 4, 5, 24, 19, 5, 22, ARRAY['W', 'L', 'W', 'L', 'D']::text[], ''),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-fc-satun', '2026-12-12', 7, 15, 5, 7, 3, 20, 17, 3, 22, ARRAY['D', 'W', 'D', 'D', 'L']::text[], ''),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-nakhon-pathom', '2026-12-12', 8, 14, 5, 5, 4, 22, 17, 5, 20, ARRAY['L', 'W', 'L', 'W', 'W']::text[], ''),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-uttaradit', '2026-12-12', 9, 14, 5, 5, 4, 24, 20, 4, 20, ARRAY['D', 'L', 'L', 'L', 'W']::text[], ''),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-chanthaburi', '2026-12-12', 10, 15, 4, 6, 5, 13, 11, 2, 18, ARRAY['D', 'D', 'W', 'W', 'L']::text[], ''),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-chainat', '2026-12-12', 11, 14, 5, 3, 6, 20, 24, -4, 18, ARRAY['L', 'L', 'W', 'L', 'D']::text[], ''),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-pattaya-united', '2026-12-12', 12, 14, 5, 3, 6, 16, 22, -6, 18, ARRAY['L', 'W', 'L', 'W', 'W']::text[], ''),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-muang-loei-united', '2026-12-12', 13, 14, 4, 5, 5, 19, 19, 0, 17, ARRAY['D', 'D', 'L', 'W', 'W']::text[], ''),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-chiang-mai-fc', '2026-12-12', 14, 14, 4, 4, 6, 15, 20, -5, 16, ARRAY['W', 'L', 'L', 'L', 'D']::text[], ''),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-songkhla', '2026-12-12', 15, 15, 3, 6, 6, 18, 24, -6, 15, ARRAY['D', 'W', 'D', 'W', 'L']::text[], ''),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-police-tero', '2026-12-12', 16, 14, 4, 3, 7, 12, 27, -15, 15, ARRAY['D', 'L', 'D', 'W', 'L']::text[], 'z-rel'),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-mahasarakham', '2026-12-12', 17, 14, 3, 5, 6, 15, 24, -9, 14, ARRAY['D', 'L', 'W', 'W', 'L']::text[], 'z-rel'),
    ('thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'team-kasetsart', '2026-12-12', 18, 15, 1, 3, 11, 12, 30, -18, 6, ARRAY['L', 'L', 'L', 'D', 'L']::text[], 'z-rel')
ON CONFLICT (season_key, group_key, team_id, captured_at) DO UPDATE SET
    rank = EXCLUDED.rank,
    played = EXCLUDED.played,
    won = EXCLUDED.won,
    drawn = EXCLUDED.drawn,
    lost = EXCLUDED.lost,
    goals_for = EXCLUDED.goals_for,
    goals_against = EXCLUDED.goals_against,
    goal_difference = EXCLUDED.goal_difference,
    points = EXCLUDED.points,
    form = EXCLUDED.form,
    zone = EXCLUDED.zone;

-- Upcoming fixtures from the snapshot (dates only; round and kickoff TBD)
INSERT INTO matches
    (id, season_key, group_key, kind, round_label, date_label, home_team_id, away_team_id,
     home_name, away_name, home_goals, away_goals, status, note, resolution, issues)
VALUES
    ('match-thai-league-1-fixture-13-dec', 'thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'fixture', 'TBD', 'Sun 13 Dec', 'team-bangkok-utd', 'team-chonburi', 'Bangkok Utd', 'Chonburi', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-1-fixture-13-dec-pattani-rayong', 'thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'fixture', 'TBD', 'Sun 13 Dec', 'team-pattani', 'team-rayong-fc', 'Pattani', 'Rayong FC', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-1-fixture-13-dec-uthai-thani-pathum', 'thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'fixture', 'TBD', 'Sun 13 Dec', 'team-uthai-thani', 'team-pathum-united', 'Uthai Thani', 'Pathum United', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-1-fixture-13-dec-rasisalai-sisaket', 'thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'fixture', 'TBD', 'Sun 13 Dec', 'team-raisalai-united', 'team-sisaket-united', 'Rasisalai Utd', 'Sisaket United', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-1-fixture-19-dec', 'thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'fixture', 'TBD', 'Sat 19 Dec', 'team-rayong-fc', 'team-bangkok-utd', 'Rayong FC', 'Bangkok Utd', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-1-fixture-19-dec-chiangrai-rasisalai', 'thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'fixture', 'TBD', 'Sat 19 Dec', 'team-chiangrai-utd', 'team-raisalai-united', 'Chiangrai Utd', 'Rasisalai Utd', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-1-fixture-19-dec-sisaket-sukhothai', 'thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'fixture', 'TBD', 'Sat 19 Dec', 'team-sisaket-united', 'team-sukhothai', 'Sisaket United', 'Sukhothai', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-1-fixture-19-dec-prachuap-uthai-thani', 'thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'fixture', 'TBD', 'Sat 19 Dec', 'team-prachuap', 'team-uthai-thani', 'Prachuap', 'Uthai Thani', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-1-fixture-20-dec', 'thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'fixture', 'TBD', 'Sun 20 Dec', 'team-chonburi', 'team-ayutthaya-utd', 'Chonburi', 'Ayutthaya Utd', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-1-fixture-20-dec-buriram-lamphun', 'thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'fixture', 'TBD', 'Sun 20 Dec', 'team-buriram-united', 'team-lamphun-warrior', 'Buriram', 'Lamphun Warrior', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-1-fixture-20-dec-ratchaburi-pattani', 'thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'fixture', 'TBD', 'Sun 20 Dec', 'team-ratchaburi', 'team-pattani', 'Ratchaburi', 'Pattani', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-1-fixture-22-dec', 'thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'fixture', 'TBD', 'Tue 22 Dec', 'team-rayong-fc', 'team-sisaket-united', 'Rayong FC', 'Sisaket United', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-1-fixture-22-dec-bangkok-utd-chiangrai', 'thai-league-1:2026-27', 'thai-league-1:2026-27:overall', 'fixture', 'TBD', 'Tue 22 Dec', 'team-bangkok-utd', 'team-chiangrai-utd', 'Bangkok Utd', 'Chiangrai Utd', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-2-fixture-13-dec', 'thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'fixture', 'TBD', 'Sun 13 Dec', 'team-muang-loei-united', 'team-nakhon-pathom', 'Muang Loei', 'Nakhon Pathom', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-2-fixture-13-dec-chainat-mahasarakham', 'thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'fixture', 'TBD', 'Sun 13 Dec', 'team-chainat', 'team-mahasarakham', 'Chainat', 'Mahasarakham', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-2-fixture-13-dec-pattaya-uttaradit', 'thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'fixture', 'TBD', 'Sun 13 Dec', 'team-pattaya-united', 'team-uttaradit', 'Pattaya United', 'Uttaradit', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-2-fixture-13-dec-kanchanaburi-muang-thong', 'thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'fixture', 'TBD', 'Sun 13 Dec', 'team-kanchanaburi', 'team-muang-thong-utd', 'Kanchanaburi', 'Muang Thong Utd', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-2-fixture-14-dec', 'thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'fixture', 'TBD', 'Mon 14 Dec', 'team-police-tero', 'team-chiang-mai-fc', 'Police Tero', 'Chiangmai Utd', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-2-fixture-19-dec', 'thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'fixture', 'TBD', 'Sat 19 Dec', 'team-nong-bua-pitchaya', 'team-songkhla', 'Nong Bua Pitchaya', 'Songkhla', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-2-fixture-19-dec-chiangmai-muang-loei', 'thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'fixture', 'TBD', 'Sat 19 Dec', 'team-chiang-mai-fc', 'team-muang-loei-united', 'Chiangmai Utd', 'Muang Loei', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-2-fixture-19-dec-nakhon-pathom-khonkaen', 'thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'fixture', 'TBD', 'Sat 19 Dec', 'team-nakhon-pathom', 'team-khon-kaen-united', 'Nakhon Pathom', 'Khonkaen Utd.', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-2-fixture-19-dec-mahasarakham-pattaya', 'thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'fixture', 'TBD', 'Sat 19 Dec', 'team-mahasarakham', 'team-pattaya-united', 'Mahasarakham', 'Pattaya United', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-2-fixture-20-dec', 'thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'fixture', 'TBD', 'Sun 20 Dec', 'team-chanthaburi', 'team-nakhon-ratchasima', 'Chanthaburi', 'Nakhon Ratchasima FC', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-2-fixture-20-dec-police-tero-phrae', 'thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'fixture', 'TBD', 'Sun 20 Dec', 'team-police-tero', 'team-phrae', 'Police Tero', 'Phrae', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-2-fixture-20-dec-satun-chainat', 'thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'fixture', 'TBD', 'Sun 20 Dec', 'team-fc-satun', 'team-chainat', 'Satun FC', 'Chainat', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-2-fixture-20-dec-uttaradit-kanchanaburi', 'thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'fixture', 'TBD', 'Sun 20 Dec', 'team-uttaradit', 'team-kanchanaburi', 'Uttaradit', 'Kanchanaburi', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-2-fixture-20-dec-muang-thong-kasetsart', 'thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'fixture', 'TBD', 'Sun 20 Dec', 'team-muang-thong-utd', 'team-kasetsart', 'Muang Thong Utd', 'Kasetsart', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-2-fixture-25-dec', 'thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'fixture', 'TBD', 'Fri 25 Dec', 'team-chainat', 'team-police-tero', 'Chainat', 'Police Tero', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-2-fixture-26-dec', 'thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'fixture', 'TBD', 'Sat 26 Dec', 'team-phrae', 'team-chiang-mai-fc', 'Phrae', 'Chiangmai Utd', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-2-fixture-26-dec-kanchanaburi-nong-bua', 'thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'fixture', 'TBD', 'Sat 26 Dec', 'team-kanchanaburi', 'team-nong-bua-pitchaya', 'Kanchanaburi', 'Nong Bua Pitchaya', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-2-fixture-26-dec-muang-thong-chanthaburi', 'thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'fixture', 'TBD', 'Sat 26 Dec', 'team-muang-thong-utd', 'team-chanthaburi', 'Muang Thong Utd', 'Chanthaburi', NULL, NULL, 'TBD', '', 'resolved', '{}'),
    ('match-thai-league-2-fixture-26-dec-muang-loei-mahasarakham', 'thai-league-2:2026-27', 'thai-league-2:2026-27:overall', 'fixture', 'TBD', 'Sat 26 Dec', 'team-muang-loei-united', 'team-mahasarakham', 'Muang Loei', 'Mahasarakham', NULL, NULL, 'TBD', '', 'resolved', '{}')
ON CONFLICT (id) DO UPDATE SET
    group_key = EXCLUDED.group_key,
    kind = EXCLUDED.kind,
    round_label = EXCLUDED.round_label,
    date_label = EXCLUDED.date_label,
    home_team_id = EXCLUDED.home_team_id,
    away_team_id = EXCLUDED.away_team_id,
    home_name = EXCLUDED.home_name,
    away_name = EXCLUDED.away_name,
    home_goals = EXCLUDED.home_goals,
    away_goals = EXCLUDED.away_goals,
    status = EXCLUDED.status,
    note = EXCLUDED.note,
    resolution = EXCLUDED.resolution,
    issues = EXCLUDED.issues;
