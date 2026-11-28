-- Keep production navigation aligned with the reviewed seed snapshot.
-- Competition rows and cup records are imported by import_seed after deployment.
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
                  {"type":"competition","id":"thai-youth-league-cup-u18","label":"7HD Champion Cup (U18)","subtitle":"(ฟุตบอลนักเรียน ช่อง 7 สี)"},
                  {"type":"competition","id":"bcfc-youth-cup-u18","label":"BCFC Youth Cup (U18)","subtitle":"(สโสมรบางกอกซิตี้ ยูธ คัพ)"},
                  {"type":"competition","id":"bgpu-youth-cup-u19","label":"BGPU Youth Cup (U19)","subtitle":"(สโมสรบางกอกกล๊าส ยูธ คัพ)"}
                ]'::jsonb
            )
            WHEN 'College Cup' THEN jsonb_set(
                section,
                '{items}',
                '[
                  {"type":"competition","id":"thai-student-games-u18","label":"Thailand Student Games (U18)","subtitle":"(กีฬานักเรียนแห่งชาติ โดย กรมพลฯ)"},
                  {"type":"competition","id":"thai-national-youth-games-u18","label":"National Youth Games (U18)","subtitle":"(กีฬาเยาวชนแห่งชาติ โดย กกท.)"},
                  {"type":"competition","id":"thai-college-cup-u19","label":"R-Cheewa Games (U19)","subtitle":"(ฟุตบอลอาชีวะเกมส์)"},
                  {"type":"competition","id":"thai-university-cup-u23","label":"U-Champion Cup (23)","subtitle":"(ฟุตบอลยูลีก, ระดับมหาวิทยาลัย)"}
                ]'::jsonb
            )
            ELSE section
        END
    )::text
    FROM jsonb_array_elements(value::jsonb) AS section
)
WHERE key = 'nav_json';
