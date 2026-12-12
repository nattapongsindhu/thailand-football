-- Group the BCFC and BGPU youth cups under expandable parents so the sidebar
-- reads like a league structure instead of six flat age entries. Competition
-- identities, seasons and cup records are unchanged; only the nav_json copy of
-- the Youth Cup section is rewritten. import_seed writes the same shape from
-- data/seed.json on a fresh database.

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
                  {
                    "type":"group",
                    "label":"BCFC Youth Cup",
                    "subtitle":"(สโสมรบางกอกซิตี้ ยูธ คัพ)",
                    "default_open":true,
                    "children":[
                      {"type":"competition","id":"bcfc-youth-cup-u18","label":"U18"},
                      {"type":"competition","id":"bcfc-youth-cup-u16","label":"U16"},
                      {"type":"competition","id":"bcfc-youth-cup-u14","label":"U14"},
                      {"type":"competition","id":"bcfc-youth-cup-u12","label":"U12"}
                    ]
                  },
                  {
                    "type":"group",
                    "label":"BGPU Youth Cup",
                    "subtitle":"(สโมสรบางกอกกล๊าส ยูธ คัพ)",
                    "default_open":true,
                    "children":[
                      {"type":"competition","id":"bgpu-youth-cup-u19","label":"U19"},
                      {"type":"competition","id":"bgpu-youth-cup-u15","label":"U15"}
                    ]
                  }
                ]'::jsonb
            )
            ELSE section
        END
    )::text
    FROM jsonb_array_elements(value::jsonb) AS section
)
WHERE key = 'nav_json';
