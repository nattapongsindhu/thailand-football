-- BCFC (Bangkok City Thailand Youth Cup) and BGPU youth cups: add the requested
-- age-group categories (BCFC U16/U14/U12, BGPU U15), record the sourced 2026
-- knockout results for BCFC U18/U16/U14/U12 and the 2025 AssetWise BG CUP U19
-- results for BGPU U19. Mirrors the reviewed seed snapshot; competition, season
-- and cup records only, plus the sidebar navigation entries for the new
-- categories. Owner-screenshot-only facts stay labelled as not independently
-- verified, and unknown scores remain unavailable rather than invented.
--
-- Migrations run before import_seed; the rows below are upserted so they work
-- whether or not the seed snapshot has been imported yet.

-- Source registry
INSERT INTO sources (id, title, url, retrieved_at, kind, note)
VALUES
    ('kilalaos-bcfc-u12-qf', 'Mazda Laos GB FC U12 9-0 quarter-final (Kilalaos blog)', 'https://kilalaos.blogspot.com/2026/08/mazda-laos-gb-fc-u12-9-0-4-bangkok-city.html', '2026-12-12', 'secondary', 'Laos club media article (8 Aug 2026): Bangkok City Thailand Youth Cup 2026 U12 quarter-final Mazda Laos GB FC 9-0 Daruna Ratchaburi School; group-stage matches also listed.'),
    ('kilalaos-bcfc-u12-sf', 'Mazda Laos GB FC U12 1-0 semi-final (Kilalaos blog)', 'https://kilalaos.blogspot.com/2026/08/mazda-laos-gb-fc-1-0-bangkok-city.html', '2026-12-12', 'secondary', 'Laos club media article (9 Aug 2026): Bangkok City Thailand Youth Cup 2026 U12 semi-final Mazda Laos GB FC 1-0 Somphotpattana School.'),
    ('dailynews-bcfc-2026', 'Bangkok City Thailand Youth Cup 2026 calendar (Daily News)', 'https://www.dailynews.co.th/news/5993736/', '2026-12-12', 'news', 'Confirms the competition and its U12/U14/U16/U18 categories; U16/U18 opening-to-semi rounds 22 Aug - 20 Sep 2026, finals scheduled 28 Nov 2026; no per-match scores.'),
    ('owner-bcfc-2026-finals', 'Owner-supplied graphics: Bangkok City Thailand Youth Cup 2026 finals', NULL, '2026-12-12', 'owner-reference', 'Owner-provided tournament graphics via OpenBot chat (12 Dec 2026): U12 final Mazda Laos GB FC 3-1 Bangkok Metropolitan Sports School; U14 final Somphotpattana 4-0 Piboonprachasan; U16 champion Pathumkongka over Ratchavinit Bangkhen (no score); U18 champion Port FC over Suvarnabhumi FC (no score). Not independently verified online.'),
    ('goalsiam-bg-cup-u19-2025', 'AssetWise BG CUP U19 2025 opening report (Goal Thailand)', 'https://goalsiam.com/ballthai/44542', '2026-12-12', 'news', 'Goal Thailand (ballthai) report announcing the AssetWise BG CUP U19 2025 tournament organised with BG Sports.'),
    ('mainstand-bg-cup-u19-final', 'AssetWise BG CUP U19 final: Assumption Sriracha win on penalties (Main Stand)', 'https://mainstand.co.th/th/news/1/article/24332', '2026-12-12', 'news', 'Final on 15 Feb 2026 at True BG Stadium: Assumption College Sriracha 0-0 Assumption College Thonburi, 5-4 on penalties; Sriracha defend the title.'),
    ('organizer-bg-cup-u19-knockout', 'AssetWise BG CUP U19 2025 knockout results (organiser pages)', 'https://www.facebook.com/assetwisebgcup/posts/122120850465136933/', '2026-12-12', 'official', 'Organiser announcement: champion Assumption Sriracha, quarter-final 4-2 vs Phattharabhit (10 Feb 2026, also livestreamed by BG Sports) and semi-final 4-0 vs Suankularb.'),
    ('bgpu-bvb-carnival-2026', 'BGPU x BVB Football Carnival 2026 (BG Sports channel)', 'https://www.youtube.com/watch?v=-FLo8zCSvew', '2026-12-12', 'official', 'BG Sports official channel announcement for the BGPU x BVB Football Carnival held 16-17 May 2026; final details come from the owner-supplied graphic.'),
    ('owner-bgpu-u15-2026', 'Owner-supplied graphic: BGPU x BVB Football Carnival 2026 U15 final', NULL, '2026-12-12', 'owner-reference', 'Owner-provided final-round graphic: Assumption College Thonburi beat Matthayom Taksin Rayong School, reported 0-0 with 1-0 on penalties; penalty score not independently verified.')
ON CONFLICT (id) DO UPDATE SET
    title = EXCLUDED.title,
    url = EXCLUDED.url,
    retrieved_at = EXCLUDED.retrieved_at,
    kind = EXCLUDED.kind,
    note = EXCLUDED.note;

-- Competitions: four new age-group entries plus refreshed descriptions.
INSERT INTO competitions (id, name, short_name, section, category, kind, age_group, sort_order, active, official_name, group_label, description)
VALUES
    ('bcfc-youth-cup-u18', 'BCFC Youth Cup (U18)', 'U18', 'Youth Cup', 'Youth', 'cup', 'U18', 175, TRUE, 'BCFC Youth Cup (U18)', 'Youth Cup', 'Bangkok City FC youth cup; four age categories (U18/U16/U14/U12) are listed separately. The 2026 U18 final was decided on 28 Nov 2026 with Port FC champion per owner-supplied graphics.'),
    ('bcfc-youth-cup-u16', 'BCFC Youth Cup (U16)', 'U16', 'Youth Cup', 'Youth', 'cup', 'U16', 176, TRUE, 'BCFC Youth Cup (U16)', 'Youth Cup', 'Bangkok City FC youth cup U16 category; the 2026 final was decided on 28 Nov 2026 with Pathumkongka School champion per owner-supplied graphics.'),
    ('bcfc-youth-cup-u14', 'BCFC Youth Cup (U14)', 'U14', 'Youth Cup', 'Youth', 'cup', 'U14', 177, TRUE, 'BCFC Youth Cup (U14)', 'Youth Cup', 'Bangkok City FC youth cup U14 category; Somphotpattana School won the 28 Nov 2026 final per owner-supplied graphics.'),
    ('bcfc-youth-cup-u12', 'BCFC Youth Cup (U12)', 'U12', 'Youth Cup', 'Youth', 'cup', 'U12', 178, TRUE, 'BCFC Youth Cup (U12)', 'Youth Cup', 'Bangkok City FC youth cup U12 category; Mazda Laos GB FC''s knockout path is recorded with a reported final win on 28 Nov 2026.'),
    ('bgpu-youth-cup-u19', 'BGPU Youth Cup (U19)', 'U19', 'Youth Cup', 'Youth', 'cup', 'U19', 190, TRUE, 'BGPU Youth Cup (U19)', 'Youth Cup', 'Bangkok Glass youth cup; the ASSETWISE x BGPU / AssetWise BG CUP 2025 edition was played as an U19 tournament and concluded on 15 Feb 2026.'),
    ('bgpu-youth-cup-u15', 'BGPU Youth Cup (U15)', 'U15', 'Youth Cup', 'Youth', 'cup', 'U15', 191, TRUE, 'BGPU Youth Cup (U15)', 'Youth Cup', 'Bangkok Glass youth cup U15 category; the 2026 record found is the BGPU x BVB Football Carnival held 16-17 May 2026.')
ON CONFLICT (id) DO UPDATE SET
    name = EXCLUDED.name,
    short_name = EXCLUDED.short_name,
    section = EXCLUDED.section,
    category = EXCLUDED.category,
    kind = EXCLUDED.kind,
    age_group = EXCLUDED.age_group,
    sort_order = EXCLUDED.sort_order,
    active = EXCLUDED.active,
    official_name = EXCLUDED.official_name,
    group_label = EXCLUDED.group_label,
    description = EXCLUDED.description;

INSERT INTO competition_aliases (competition_id, alias)
VALUES
    ('bcfc-youth-cup-u16', 'Bangkok City Thailand Youth Cup U16'),
    ('bcfc-youth-cup-u14', 'Bangkok City Thailand Youth Cup U14'),
    ('bcfc-youth-cup-u12', 'Bangkok City Thailand Youth Cup U12'),
    ('bgpu-youth-cup-u15', 'BGPU x BVB Football Carnival U15')
ON CONFLICT DO NOTHING;

INSERT INTO competition_sources (competition_id, source_id)
VALUES
    ('bcfc-youth-cup-u18', 'dailynews-bcfc-2026'),
    ('bcfc-youth-cup-u18', 'owner-bcfc-2026-finals'),
    ('bcfc-youth-cup-u16', 'dailynews-bcfc-2026'),
    ('bcfc-youth-cup-u16', 'owner-bcfc-2026-finals'),
    ('bcfc-youth-cup-u14', 'dailynews-bcfc-2026'),
    ('bcfc-youth-cup-u14', 'owner-bcfc-2026-finals'),
    ('bcfc-youth-cup-u12', 'dailynews-bcfc-2026'),
    ('bcfc-youth-cup-u12', 'kilalaos-bcfc-u12-qf'),
    ('bcfc-youth-cup-u12', 'kilalaos-bcfc-u12-sf'),
    ('bcfc-youth-cup-u12', 'owner-bcfc-2026-finals'),
    ('bgpu-youth-cup-u19', 'goalsiam-bg-cup-u19-2025'),
    ('bgpu-youth-cup-u19', 'mainstand-bg-cup-u19-final'),
    ('bgpu-youth-cup-u19', 'organizer-bg-cup-u19-knockout'),
    ('bgpu-youth-cup-u15', 'bgpu-bvb-carnival-2026'),
    ('bgpu-youth-cup-u15', 'owner-bgpu-u15-2026')
ON CONFLICT DO NOTHING;

-- Seasons (is_current flags match the seed snapshot; BGPU U19 2025 becomes current).
INSERT INTO seasons (season_key, competition_id, season_id, label, is_current, verified, captured_at, age_group)
VALUES
    ('bcfc-youth-cup-u18:2026', 'bcfc-youth-cup-u18', '2026', '2026', TRUE, FALSE, '2026-12-12', 'U18'),
    ('bcfc-youth-cup-u16:2026', 'bcfc-youth-cup-u16', '2026', '2026', TRUE, FALSE, '2026-12-12', 'U16'),
    ('bcfc-youth-cup-u14:2026', 'bcfc-youth-cup-u14', '2026', '2026', TRUE, FALSE, '2026-12-12', 'U14'),
    ('bcfc-youth-cup-u12:2026', 'bcfc-youth-cup-u12', '2026', '2026', TRUE, FALSE, '2026-12-12', 'U12'),
    ('bgpu-youth-cup-u19:2025', 'bgpu-youth-cup-u19', '2025', '2025', TRUE, FALSE, '2026-12-12', 'U19'),
    ('bgpu-youth-cup-u15:2026', 'bgpu-youth-cup-u15', '2026', '2026', TRUE, FALSE, '2026-12-12', 'U15')
ON CONFLICT (season_key) DO UPDATE SET
    label = EXCLUDED.label,
    is_current = EXCLUDED.is_current,
    verified = EXCLUDED.verified,
    captured_at = EXCLUDED.captured_at,
    age_group = EXCLUDED.age_group;

INSERT INTO season_sources (season_key, source_id)
VALUES
    ('bcfc-youth-cup-u18:2026', 'dailynews-bcfc-2026'),
    ('bcfc-youth-cup-u18:2026', 'owner-bcfc-2026-finals'),
    ('bcfc-youth-cup-u16:2026', 'dailynews-bcfc-2026'),
    ('bcfc-youth-cup-u16:2026', 'owner-bcfc-2026-finals'),
    ('bcfc-youth-cup-u14:2026', 'dailynews-bcfc-2026'),
    ('bcfc-youth-cup-u14:2026', 'owner-bcfc-2026-finals'),
    ('bcfc-youth-cup-u12:2026', 'dailynews-bcfc-2026'),
    ('bcfc-youth-cup-u12:2026', 'kilalaos-bcfc-u12-qf'),
    ('bcfc-youth-cup-u12:2026', 'kilalaos-bcfc-u12-sf'),
    ('bcfc-youth-cup-u12:2026', 'owner-bcfc-2026-finals'),
    ('bgpu-youth-cup-u19:2025', 'mainstand-bg-cup-u19-final'),
    ('bgpu-youth-cup-u19:2025', 'organizer-bg-cup-u19-knockout'),
    ('bgpu-youth-cup-u15:2026', 'bgpu-bvb-carnival-2026'),
    ('bgpu-youth-cup-u15:2026', 'owner-bgpu-u15-2026')
ON CONFLICT DO NOTHING;

INSERT INTO cup_editions (season_key, name, sponsor, teams_count, prize, reward)
VALUES
    ('bcfc-youth-cup-u18:2026', 'Bangkok City Thailand Youth Cup 2026 U18', '', NULL, '', ''),
    ('bcfc-youth-cup-u16:2026', 'Bangkok City Thailand Youth Cup 2026 U16', '', NULL, '', ''),
    ('bcfc-youth-cup-u14:2026', 'Bangkok City Thailand Youth Cup 2026 U14', '', NULL, '', ''),
    ('bcfc-youth-cup-u12:2026', 'Bangkok City Thailand Youth Cup 2026 U12', '', NULL, '', ''),
    ('bgpu-youth-cup-u19:2025', 'ASSETWISE x BGPU Youth Cup 2025', 'AssetWise x BGPU', 16, '', ''),
    ('bgpu-youth-cup-u15:2026', 'BGPU x BVB Football Carnival 2026 U15', 'BGPU x BVB', NULL, '', '')
ON CONFLICT (season_key) DO UPDATE SET
    name = EXCLUDED.name,
    sponsor = EXCLUDED.sponsor,
    teams_count = EXCLUDED.teams_count,
    prize = EXCLUDED.prize,
    reward = EXCLUDED.reward;

-- Cup rounds
INSERT INTO cup_rounds (id, season_key, name, date_label, clubs, status, note, sort_order)
VALUES
    ('round-bcfc-youth-cup-u18-2026-final', 'bcfc-youth-cup-u18:2026', 'Final', '28 Nov 2026', 2, 'done', 'Champion: Port FC · Runner-up: Suvarnabhumi FC.', 1),
    ('round-bcfc-youth-cup-u16-2026-final', 'bcfc-youth-cup-u16:2026', 'Final', '28 Nov 2026', 2, 'done', 'Champion: Pathumkongka School · Runner-up: Ratchavinit Bangkhen School.', 1),
    ('round-bcfc-youth-cup-u14-2026-final', 'bcfc-youth-cup-u14:2026', 'Final', '28 Nov 2026', 2, 'done', 'Champion: Somphotpattana School · Runner-up: Piboonprachasan School.', 1),
    ('round-bcfc-youth-cup-u12-2026-quarter-finals', 'bcfc-youth-cup-u12:2026', 'Quarter-finals', 'Aug 2026', 8, 'done', 'Only Mazda Laos GB FC''s match is recorded; other results not found.', 1),
    ('round-bcfc-youth-cup-u12-2026-semi-finals', 'bcfc-youth-cup-u12:2026', 'Semi-finals', 'Aug 2026', 4, 'done', 'Only Mazda Laos GB FC''s match is recorded; other results not found.', 2),
    ('round-bcfc-youth-cup-u12-2026-final', 'bcfc-youth-cup-u12:2026', 'Final', '28 Nov 2026', 2, 'done', 'Champion: Mazda Laos GB FC · Runner-up: Bangkok Metropolitan Sports School.', 3),
    ('round-bgpu-youth-cup-u19-2025-quarter-finals', 'bgpu-youth-cup-u19:2025', 'Quarter-finals', '10 Feb 2026', 8, 'done', 'Only Assumption College Sriracha''s match is recorded; other results not found.', 1),
    ('round-bgpu-youth-cup-u19-2025-semi-finals', 'bgpu-youth-cup-u19:2025', 'Semi-finals', 'Feb 2026', 4, 'done', 'Only Assumption College Sriracha''s match is recorded; other results not found.', 2),
    ('round-bgpu-youth-cup-u19-2025-final', 'bgpu-youth-cup-u19:2025', 'Final', '15 Feb 2026', 2, 'done', 'Champion: Assumption College Sriracha · Runner-up: Assumption College Thonburi, at True BG Stadium.', 3),
    ('round-bgpu-youth-cup-u15-2026-final', 'bgpu-youth-cup-u15:2026', 'Final', '16-17 May 2026', 2, 'done', 'Champion: Assumption College Thonburi · Runner-up: Matthayom Taksin Rayong School.', 1)
ON CONFLICT (id) DO UPDATE SET
    season_key = EXCLUDED.season_key,
    name = EXCLUDED.name,
    date_label = EXCLUDED.date_label,
    clubs = EXCLUDED.clubs,
    status = EXCLUDED.status,
    note = EXCLUDED.note,
    sort_order = EXCLUDED.sort_order;

-- Cup ties
INSERT INTO cup_ties (id, season_key, round_id, stage, home_name, away_name, home_goals, away_goals, status, note, sort_order, score_status, home_penalties, away_penalties, winner_name, winner_basis, extra_time)
VALUES
    ('tie-bcfc-youth-cup-u18-2026-final-port-suvarnabhumi', 'bcfc-youth-cup-u18:2026', 'round-bcfc-youth-cup-u18-2026-final', 'Final', 'Port FC', 'Suvarnabhumi FC', NULL, NULL, 'Unavailable', 'Final pairing and champion from owner-supplied tournament graphic; match score not found in public sources.', 1, 'unavailable', NULL, NULL, 'Port FC', 'owner-supplied graphic', FALSE),
    ('tie-bcfc-youth-cup-u16-2026-final-pathumkongka-ratchavinit', 'bcfc-youth-cup-u16:2026', 'round-bcfc-youth-cup-u16-2026-final', 'Final', 'Pathumkongka School', 'Ratchavinit Bangkhen School', NULL, NULL, 'Unavailable', 'Final pairing and champion from owner-supplied tournament graphic; match score not shown in the graphic.', 1, 'unavailable', NULL, NULL, 'Pathumkongka School', 'owner-supplied graphic', FALSE),
    ('tie-bcfc-youth-cup-u14-2026-final-somphotpattana-piboonprachasan', 'bcfc-youth-cup-u14:2026', 'round-bcfc-youth-cup-u14-2026-final', 'Final', 'Somphotpattana School', 'Piboonprachasan School', 4, 0, 'FT', 'Score from owner-supplied tournament graphic; not independently verified online.', 1, NULL, NULL, NULL, 'Somphotpattana School', 'owner-supplied graphic', FALSE),
    ('tie-bcfc-youth-cup-u12-2026-quarter-final-mazda-daruna', 'bcfc-youth-cup-u12:2026', 'round-bcfc-youth-cup-u12-2026-quarter-finals', 'Quarter-finals', 'Mazda Laos GB FC', 'Daruna Ratchaburi School', 9, 0, 'FT', 'Reported by Kilalaos (Laos club media, article dated 8 Aug 2026).', 1, NULL, NULL, NULL, 'Mazda Laos GB FC', 'full time', FALSE),
    ('tie-bcfc-youth-cup-u12-2026-semi-final-mazda-somphotpattana', 'bcfc-youth-cup-u12:2026', 'round-bcfc-youth-cup-u12-2026-semi-finals', 'Semi-finals', 'Mazda Laos GB FC', 'Somphotpattana School', 1, 0, 'FT', 'Reported by Kilalaos (Laos club media, article dated 9 Aug 2026).', 1, NULL, NULL, NULL, 'Mazda Laos GB FC', 'full time', FALSE),
    ('tie-bcfc-youth-cup-u12-2026-final-mazda-bangkok-sports', 'bcfc-youth-cup-u12:2026', 'round-bcfc-youth-cup-u12-2026-final', 'Final', 'Mazda Laos GB FC', 'Bangkok Metropolitan Sports School', 3, 1, 'FT', 'Score from owner-supplied tournament graphic; not independently verified online.', 1, NULL, NULL, NULL, 'Mazda Laos GB FC', 'owner-supplied graphic', FALSE),
    ('tie-bgpu-youth-cup-u19-2025-quarter-final-sriracha-phattharabhit', 'bgpu-youth-cup-u19:2025', 'round-bgpu-youth-cup-u19-2025-quarter-finals', 'Quarter-finals', 'Assumption College Sriracha', 'Phattharabhit School', 4, 2, 'FT', 'Organiser announcement; played 10 Feb 2026.', 1, NULL, NULL, NULL, 'Assumption College Sriracha', 'full time', FALSE),
    ('tie-bgpu-youth-cup-u19-2025-semi-final-sriracha-suankularb', 'bgpu-youth-cup-u19:2025', 'round-bgpu-youth-cup-u19-2025-semi-finals', 'Semi-finals', 'Assumption College Sriracha', 'Suankularb Wittayalai School', 4, 0, 'FT', 'Organiser announcement; exact date not confirmed.', 1, NULL, NULL, NULL, 'Assumption College Sriracha', 'full time', FALSE),
    ('tie-bgpu-youth-cup-u19-2025-final-thonburi-sriracha', 'bgpu-youth-cup-u19:2025', 'round-bgpu-youth-cup-u19-2025-final', 'Final', 'Assumption College Thonburi', 'Assumption College Sriracha', 0, 0, 'FT (pens)', 'Assumption College Sriracha won 5-4 on penalties at True BG Stadium.', 1, NULL, 4, 5, 'Assumption College Sriracha', 'penalty shootout', FALSE),
    ('tie-bgpu-youth-cup-u15-2026-final-thonburi-taksin', 'bgpu-youth-cup-u15:2026', 'round-bgpu-youth-cup-u15-2026-final', 'Final', 'Assumption College Thonburi', 'Matthayom Taksin Rayong School', NULL, NULL, 'Unavailable', 'Owner-supplied graphic reports a 0-0 draw decided 1-0 on penalties; not independently verified, so the score is left unavailable.', 1, 'unavailable', NULL, NULL, 'Assumption College Thonburi', 'owner-supplied graphic', FALSE)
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
    score_status = EXCLUDED.score_status,
    home_penalties = EXCLUDED.home_penalties,
    away_penalties = EXCLUDED.away_penalties,
    winner_name = EXCLUDED.winner_name,
    winner_basis = EXCLUDED.winner_basis,
    extra_time = EXCLUDED.extra_time;

-- Sidebar navigation: add the new categories to the Youth Cup section, in the
-- same order the seed snapshot now uses.
UPDATE app_meta
SET value = (
    SELECT jsonb_agg(
        CASE section->>'title'
            WHEN 'Youth Cup' THEN jsonb_set(
                section,
                '{items}',
                '[
                  {"type":"competition","id":"singha-junior-cup-u13","label":"Singha Junior Cup (U13)","subtitle":"(สิงห์ จูเนียร์ คัพ)"},
                  {"type":"competition","id":"chang-junior-cup-u13","label":"Chang Junior Cup (U13)","subtitle":"(ช้าง จูเนียร์ คัพ)"},
                  {"type":"competition","id":"thai-youth-fa-cup-u17","label":"Coke Cup (U17)","subtitle":"(ฟุตบอลเยาวชน โค้กคัพ)"},
                  {"type":"competition","id":"thai-youth-league-cup-u18","label":"7HD Champion Cup (U18)","subtitle":"(ฟุตบอลนักเรียน แชมป์กีฬา 7HD)"},
                  {"type":"competition","id":"bcfc-youth-cup-u18","label":"BCFC Youth Cup (U18)","subtitle":"(สโสมรบางกอกซิตี้ ยูธ คัพ)"},
                  {"type":"competition","id":"bcfc-youth-cup-u16","label":"BCFC Youth Cup (U16)","subtitle":"(สโสมรบางกอกซิตี้ ยูธ คัพ)"},
                  {"type":"competition","id":"bcfc-youth-cup-u14","label":"BCFC Youth Cup (U14)","subtitle":"(สโสมรบางกอกซิตี้ ยูธ คัพ)"},
                  {"type":"competition","id":"bcfc-youth-cup-u12","label":"BCFC Youth Cup (U12)","subtitle":"(สโสมรบางกอกซิตี้ ยูธ คัพ)"},
                  {"type":"competition","id":"bgpu-youth-cup-u19","label":"BGPU Youth Cup (U19)","subtitle":"(สโมสรบางกอกกล๊าส ยูธ คัพ)"},
                  {"type":"competition","id":"bgpu-youth-cup-u15","label":"BGPU Youth Cup (U15)","subtitle":"(สโมสรบางกอกกล๊าส ยูธ คัพ)"}
                ]'::jsonb
            )
            ELSE section
        END
    )::text
    FROM jsonb_array_elements(value::jsonb) AS section
)
WHERE key = 'nav_json';
