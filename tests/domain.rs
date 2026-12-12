#![allow(clippy::unwrap_used, clippy::expect_used)]

use std::path::Path;

use thailand_football::data::AppData;
use thailand_football::view::{build_nav, build_page, build_search_page};

fn data() -> AppData {
    AppData::from_path(Path::new("data/seed.json")).expect("seed should load")
}

#[test]
fn seed_contains_expected_active_competitions() {
    let data = data();
    assert_eq!(data.active_competitions().count(), 30);
    assert_eq!(
        data.search_index.len(),
        data.team_registry.participations.len()
    );
    assert!(data.search_index.len() >= 69);
    assert!(data.competition("thai-league-1").is_some());
    assert!(data.competition("thai-school-league-general").is_some());
    assert!(data.competition("thai-university-cup-u23").is_some());
    assert!(
        data.competition("legacy-thai-league-4")
            .is_some_and(|c| c.active)
    );
    assert!(
        data.competition("legacy-thai-league-5")
            .is_some_and(|c| c.active)
    );
}

#[test]
fn thai_league_one_page_has_standings_and_no_fallback_news() {
    let data = data();
    let page = build_page(&data, "thai-league-1", None, None, None, None, "").expect("page");
    assert_eq!(page.competition.name, "Thai League 1");
    assert!(page.standings.visible);
    assert_eq!(page.standings.rows.len(), 16);
    assert_eq!(page.standings.validation_status, "ok");

    let news_page = build_page(
        &data,
        "thai-league-1",
        Some("2025-26"),
        Some("news"),
        None,
        None,
        "",
    )
    .expect("news");
    assert_eq!(news_page.news_view.articles.len(), 5);

    let empty_news = build_page(
        &data,
        "thai-university-cup-u23",
        None,
        Some("news"),
        None,
        None,
        "",
    )
    .expect("empty news");
    assert!(!empty_news.news_view.visible);
    assert_eq!(empty_news.news_view.articles.len(), 0);
}

#[test]
fn thai_league_2026_27_snapshot_is_current() {
    let data = data();

    let t1 = build_page(&data, "thai-league-1", None, None, None, None, "").expect("T1 2026-27");
    assert_eq!(t1.season_id, "2026-27");
    assert_eq!(t1.season_label, "2026/27");
    assert_eq!(t1.standings.rows.len(), 16);
    assert_eq!(t1.standings.validation_status, "ok");
    assert_eq!(t1.standings.rows[0].team_name, "Prachuap");
    assert_eq!(t1.standings.rows[0].points, 24);
    assert_eq!(t1.standings.rows[1].team_name, "Bangkok Utd");
    assert_eq!(t1.standings.rows[15].team_name, "Rasisalai Utd");
    assert_eq!(t1.standings.rows[15].points, 1);

    let t1_fixtures = build_page(
        &data,
        "thai-league-1",
        None,
        Some("fixtures"),
        None,
        None,
        "",
    )
    .expect("T1 fixtures");
    assert!(t1_fixtures.matches.is_fixture);
    assert_eq!(t1_fixtures.matches.unresolved_count, 0);
    assert_eq!(t1_fixtures.matches.groups.len(), 4);
    assert_eq!(t1_fixtures.matches.groups[0].label, "Sun 13 Dec · TBD");
    assert_eq!(t1_fixtures.matches.groups[0].matches.len(), 4);
    assert_eq!(t1_fixtures.matches.groups[0].matches[0].home, "Bangkok Utd");

    let t2 = build_page(&data, "thai-league-2", None, None, None, None, "").expect("T2 2026-27");
    assert_eq!(t2.season_id, "2026-27");
    assert_eq!(t2.standings.rows.len(), 18);
    assert_eq!(t2.standings.validation_status, "ok");
    assert_eq!(t2.standings.rows[0].team_name, "Khonkaen Utd.");
    assert_eq!(t2.standings.rows[0].points, 32);
    assert_eq!(t2.standings.rows[17].team_name, "Kasetsart");
    assert_eq!(t2.standings.rows[17].points, 6);

    let t2_fixtures = build_page(
        &data,
        "thai-league-2",
        None,
        Some("fixtures"),
        None,
        None,
        "",
    )
    .expect("T2 fixtures");
    assert_eq!(t2_fixtures.matches.unresolved_count, 0);
    assert_eq!(t2_fixtures.matches.groups.len(), 6);

    let t2_news = build_page(&data, "thai-league-2", None, Some("news"), None, None, "")
        .expect("T2 2026-27 news");
    assert_eq!(t2_news.news_view.articles.len(), 0);
}

#[test]
fn thai_league_three_fails_arithmetic_and_keeps_warning() {
    let data = data();
    let page = build_page(
        &data,
        "thai-league-3",
        None,
        None,
        Some("group-1"),
        None,
        "",
    )
    .expect("page");
    assert_eq!(page.standings.group_name, "Northern Region");
    assert_eq!(page.standings.validation_status, "failed");
    assert!(
        page.data_warnings
            .iter()
            .any(|warning| warning.contains("Arithmetic validation failed"))
    );
}

#[test]
fn cup_rounds_are_displayed_reverse_chronologically() {
    let data = data();
    for (id, first, last) in [
        ("thai-fa-cup", "Final", "Qualification Round"),
        ("thai-league-cup", "Final", "1st Qualification Round"),
        ("thai-champion-cup", "Final", "Final"),
        ("thai-youth-fa-cup-u17", "Final", "Quarter-finals"),
        ("thai-youth-league-cup-u18", "Final", "Quarter-finals"),
        ("thai-youth-champion-cup-u18", "Final", "Matchday 1"),
        ("thai-college-cup-u19", "Final", "Quarter-finals"),
        ("thai-university-cup-u23", "Final", "Quarter-finals"),
        ("thai-school-super-cup-u23", "Final", "Final"),
    ] {
        let page = build_page(&data, id, None, Some("rounds"), None, None, "").expect(id);
        assert_eq!(
            page.cup_view.rounds.first().expect("first round").name,
            first,
            "{id}"
        );
        assert_eq!(
            page.cup_view.rounds.last().expect("last round").name,
            last,
            "{id}"
        );
    }

    let fa =
        build_page(&data, "thai-fa-cup", None, Some("rounds"), None, None, "").expect("FA Cup");
    let names = fa
        .cup_view
        .rounds
        .iter()
        .map(|round| round.name.as_str())
        .collect::<Vec<_>>();
    let position = |name: &str| names.iter().position(|entry| *entry == name).expect(name);
    assert!(position("Final") < position("Semi-finals"));
    assert!(position("Semi-finals") < position("Quarter-finals"));
}

#[test]
fn school_leagues_are_distinct_and_do_not_fall_back() {
    let data = data();
    let type_a = build_page(
        &data,
        "thai-school-league-type-a",
        Some("2026-u18"),
        Some("teams"),
        None,
        None,
        "",
    )
    .expect("school league type A");
    let general = build_page(
        &data,
        "thai-school-league-general",
        Some("2026-u12"),
        Some("teams"),
        None,
        None,
        "",
    )
    .expect("school league general division");
    assert!(type_a.competition.name.contains("Type A"));
    assert!(general.competition.name.contains("General"));
    assert!(type_a.competition.age_label.contains("U18"));
    assert!(general.competition.age_label.contains("U12"));
    assert!(type_a.competition.aliases.contains("ประเภท ก"));
    assert!(general.competition.aliases.contains("ประเภท ทั่วไป"));
    assert!(!type_a.standings.visible);
    assert!(type_a.competition.is_youth);
    assert_eq!(type_a.teams.count, 16);
    assert!(type_a.teams.visible);
    assert!(!general.teams.visible);
    assert_eq!(general.teams.count, 0);
}

#[test]
fn cups_and_lower_tier_routes_are_bounded() {
    let data = data();
    let cup = build_page(&data, "thai-fa-cup", None, Some("rounds"), None, None, "").expect("cup");
    assert!(cup.cup_view.visible);
    assert!(cup.cup_view.has_rounds);
    assert!(cup.cup_view.warning.is_empty());
    let semi_pro = build_page(&data, "legacy-thai-league-4", None, None, None, None, "")
        .expect("semi-pro league");
    assert!(semi_pro.standings.visible);
}

#[test]
fn fa_cup_and_league_cup_are_complete() {
    let data = data();

    let fa_cup = data
        .seed
        .competitions
        .iter()
        .find(|competition| competition.id == "thai-fa-cup")
        .and_then(|competition| competition.seasons[0].cup.as_ref())
        .expect("FA Cup data");
    assert_eq!(fa_cup.teams_count, Some(95));
    assert_eq!(fa_cup.rounds.len(), 7);
    assert_eq!(fa_cup.ties.len(), 94);
    assert_eq!(fa_cup.ties.iter().filter(|tie| tie.extra_time).count(), 10);
    assert_eq!(
        fa_cup
            .ties
            .iter()
            .filter(|tie| tie.home_penalties.is_some())
            .count(),
        14
    );
    assert!(fa_cup.ties.iter().all(|tie| tie.winner_name.is_some()));

    let fa_page = build_page(&data, "thai-fa-cup", None, Some("rounds"), None, None, "")
        .expect("FA Cup rounds");
    assert!(fa_page.cup_view.warning.is_empty());
    assert_eq!(fa_page.cup_view.teams_count, "95");
    assert_eq!(fa_page.cup_view.rounds.len(), 7);
    assert!(
        fa_page.cup_view.rounds.iter().all(|round| round.has_ties),
        "every FA Cup round must have tie records"
    );
    let fa_ties: usize = fa_page
        .cup_view
        .rounds
        .iter()
        .map(|round| round.ties.len())
        .sum();
    assert_eq!(fa_ties, 94);

    let fa_final_round = fa_page
        .cup_view
        .rounds
        .iter()
        .find(|round| round.name == "Final")
        .expect("FA Cup final round");
    assert_eq!(fa_final_round.date_label, "31 May 2026");
    assert!(fa_final_round.note.contains("Champion: Buriram United"));
    assert!(fa_final_round.note.contains("Runner-up: PT Prachuap"));
    let fa_final = &fa_final_round.ties[0];
    assert_eq!(fa_final.home, "Buriram United");
    assert_eq!(fa_final.away, "PT Prachuap");
    assert_eq!(fa_final.score, "1 - 0");
    assert_eq!(fa_final.status, "FT (AET)");
    assert!(fa_final.winner.contains("Buriram United (final)"));

    let fa_semi = fa_page
        .cup_view
        .rounds
        .iter()
        .find(|round| round.name == "Semi-finals")
        .expect("FA Cup semi-finals");
    assert_eq!(fa_semi.date_label, "17 May 2026");
    assert_eq!(fa_semi.ties.len(), 2);

    let qualification = fa_page
        .cup_view
        .rounds
        .iter()
        .find(|round| round.name == "Qualification Round")
        .expect("FA Cup qualification round");
    assert_eq!(qualification.ties.len(), 31);
    let shootout = qualification
        .ties
        .iter()
        .find(|tie| tie.home == "Prime Bangkok")
        .expect("Prime Bangkok shootout");
    assert_eq!(shootout.score, "1 - 1");
    assert_eq!(shootout.penalties, "Penalties: 5 - 3");
    assert!(shootout.winner.contains("Prime Bangkok (penalty shootout)"));

    let awarded = fa_cup
        .ties
        .iter()
        .find(|tie| tie.status == "Awarded")
        .expect("awarded FA Cup tie");
    assert_eq!(awarded.home_name, "Port FC");
    assert_eq!(awarded.away_name, "Bangkok United");
    assert_eq!((awarded.home_goals, awarded.away_goals), (Some(0), Some(3)));
    assert_eq!(awarded.winner_basis.as_deref(), Some("awarded"));

    let league_cup = data
        .seed
        .competitions
        .iter()
        .find(|competition| competition.id == "thai-league-cup")
        .and_then(|competition| competition.seasons[0].cup.as_ref())
        .expect("League Cup data");
    assert_eq!(league_cup.teams_count, Some(80));
    assert_eq!(league_cup.rounds.len(), 8);
    assert_eq!(league_cup.ties.len(), 79);
    assert_eq!(
        league_cup.ties.iter().filter(|tie| tie.extra_time).count(),
        19
    );
    assert_eq!(
        league_cup
            .ties
            .iter()
            .filter(|tie| tie.home_penalties.is_some())
            .count(),
        11
    );

    let league_page = build_page(
        &data,
        "thai-league-cup",
        None,
        Some("rounds"),
        None,
        None,
        "",
    )
    .expect("League Cup rounds");
    assert!(league_page.cup_view.warning.is_empty());
    assert_eq!(league_page.cup_view.teams_count, "80");
    assert_eq!(league_page.cup_view.rounds.len(), 8);
    assert!(
        league_page
            .cup_view
            .rounds
            .iter()
            .all(|round| round.has_ties),
        "every League Cup round must have tie records"
    );
    let league_ties: usize = league_page
        .cup_view
        .rounds
        .iter()
        .map(|round| round.ties.len())
        .sum();
    assert_eq!(league_ties, 79);

    let playoff = league_page
        .cup_view
        .rounds
        .iter()
        .find(|round| round.name == "Qualification Play-off")
        .expect("League Cup play-off");
    assert_eq!(playoff.date_label, "26 Nov – 17 Dec 2025");

    let league_final_round = league_page
        .cup_view
        .rounds
        .iter()
        .find(|round| round.name == "Final")
        .expect("League Cup final round");
    assert_eq!(league_final_round.date_label, "24 May 2026");
    assert!(
        league_final_round
            .note
            .contains("Champion: Port FC · Runner-up: BG Pathum United"),
        "{}",
        league_final_round.note
    );
    let league_final = &league_final_round.ties[0];
    assert_eq!(league_final.home, "BG Pathum United");
    assert_eq!(league_final.away, "Port FC");
    assert_eq!(league_final.score, "0 - 1");
    assert!(league_final.winner.contains("Port FC (final)"));

    let league_semi = league_page
        .cup_view
        .rounds
        .iter()
        .find(|round| round.name == "Semi-finals")
        .expect("League Cup semi-finals");
    assert_eq!(league_semi.date_label, "8 Apr 2026");
    assert!(
        league_semi
            .ties
            .iter()
            .any(|tie| tie.home == "Chonburi" && tie.score == "3 - 4" && tie.away == "Port FC")
    );
}

#[test]
fn search_includes_competition_and_group_context() {
    let data = data();
    let page = build_search_page(&data, "buriram");
    assert!(page.has_results);
    let united = page
        .results
        .iter()
        .find(|r| r.team_name == "Buriram United" && r.competition_name == "Thai League 1")
        .expect("Buriram United league result");
    assert_eq!(united.group_name, "Overall");
    let reserve = page
        .results
        .iter()
        .find(|r| r.team_name == "Buriram Res.")
        .expect("Buriram Res. result");
    assert_eq!(reserve.competition_name, "Thai League 3");
    assert_eq!(reserve.group_name, "Northeastern Region");
}

#[test]
fn search_uses_displayed_season_for_fallback_rosters() {
    let data = data();

    let type_a = build_search_page(&data, "Wat Thong Samrit");
    let type_a_result = type_a
        .results
        .iter()
        .find(|result| result.competition_name.contains("Type A"))
        .expect("Type A U14 search result");
    assert_eq!(type_a_result.season_label, "2024");

    let champion = build_search_page(&data, "Bangkok Christian College");
    let champion_result = champion
        .results
        .iter()
        .find(|result| result.competition_name.contains("Youth Champion"))
        .expect("Youth Champion search result");
    assert_eq!(champion_result.season_label, "2025");
}

#[test]
fn school_super_cup_has_latest_edition() {
    let data = data();

    let page = build_page(
        &data,
        "thai-school-super-cup-u23",
        None,
        Some("rounds"),
        None,
        None,
        "",
    )
    .expect("School Super Cup");
    assert!(page.cup_view.visible);
    assert_eq!(page.cup_view.rounds.len(), 1);
    assert_eq!(page.cup_view.rounds[0].name, "Final");
    assert_eq!(page.cup_view.rounds[0].ties.len(), 1);
    assert_eq!(page.cup_view.rounds[0].ties[0].home, "Thammasat University");
    assert_eq!(
        page.cup_view.rounds[0].ties[0].away,
        "Chulalongkorn University"
    );
    assert_eq!(page.cup_view.rounds[0].ties[0].score, "2 - 1");
    assert!(
        page.cup_view.rounds[0]
            .note
            .contains("Champion: Thammasat University")
    );

    let teams = build_page(
        &data,
        "thai-school-super-cup-u23",
        None,
        Some("teams"),
        None,
        None,
        "",
    )
    .expect("School Super Cup teams");
    assert_eq!(teams.teams.count, 2);
    assert_eq!(teams.teams.roster_status, "latest_verified");
    assert_eq!(teams.teams.displayed_season, "2025");
}

#[test]
fn empty_youth_competitions_do_not_fall_back_to_senior_data() {
    let data = data();
    for tab in [
        "standings",
        "results",
        "fixtures",
        "stats",
        "scorers",
        "news",
    ] {
        let page = build_page(
            &data,
            "thai-university-cup-u23",
            None,
            Some(tab),
            None,
            None,
            "",
        )
        .expect("youth page");
        assert!(!page.standings.visible, "standings fallback for {tab}");
        assert!(!page.matches.visible, "matches fallback for {tab}");
        assert!(!page.stats.visible, "stats fallback for {tab}");
        assert!(!page.scorers.visible, "scorers fallback for {tab}");
        assert!(!page.news_view.visible, "news fallback for {tab}");
    }
    let cup = build_page(
        &data,
        "thai-university-cup-u23",
        None,
        Some("rounds"),
        None,
        None,
        "",
    )
    .expect("youth cup");
    assert!(cup.cup_view.visible);
    assert!(cup.cup_view.has_rounds);
    assert_eq!(cup.cup_view.rounds.len(), 3);
    assert_eq!(
        cup.cup_view
            .rounds
            .iter()
            .map(|round| round.ties.len())
            .sum::<usize>(),
        7
    );
}

#[test]
fn youth_and_university_cups_have_verified_match_records() {
    let data = data();

    let coke = build_page(
        &data,
        "thai-youth-fa-cup-u17",
        None,
        Some("rounds"),
        None,
        None,
        "",
    )
    .expect("Coke Cup");
    assert_eq!(coke.cup_view.rounds.len(), 3);
    assert_eq!(
        coke.cup_view
            .rounds
            .iter()
            .map(|round| round.ties.len())
            .collect::<Vec<_>>(),
        [1, 2, 4]
    );
    let coke_qf = coke
        .cup_view
        .rounds
        .iter()
        .find(|round| round.name == "Quarter-finals")
        .expect("Coke Cup quarter-finals");
    assert_eq!(coke_qf.name, "Quarter-finals");
    assert!(coke_qf.ties.iter().any(|tie| {
        tie.home == "Assumption United" && tie.away == "Kanthararom School" && tie.score == "1 - 0"
    }));
    assert!(coke_qf.ties.iter().any(|tie| {
        tie.home == "Chonburi" && tie.away == "Chiangmai F.C." && tie.score == "3 - 1"
    }));
    let coke_final = coke
        .cup_view
        .rounds
        .iter()
        .find(|round| round.name == "Final")
        .expect("Coke final");
    assert!(coke_final.note.contains("Champion: Assumption United"));
    assert_eq!(coke_final.ties[0].home, "Assumption United");
    assert_eq!(coke_final.ties[0].away, "Chonburi");
    assert_eq!(coke_final.ties[0].score, "6 - 3");

    let seven_hd = build_page(
        &data,
        "thai-youth-league-cup-u18",
        None,
        Some("rounds"),
        None,
        None,
        "",
    )
    .expect("7HD Cup");
    assert_eq!(seven_hd.cup_view.rounds.len(), 4);
    let seven_hd_final = &seven_hd.cup_view.rounds[0];
    assert_eq!(seven_hd_final.name, "Final");
    assert_eq!(seven_hd_final.status, "done");
    assert_eq!(seven_hd_final.ties.len(), 1);
    assert_eq!(seven_hd_final.ties[0].home, "Tha Kham Pittayakhom School");
    assert_eq!(seven_hd_final.ties[0].away, "Debsirin School");
    assert_eq!(seven_hd_final.ties[0].score, "2 - 4");
    assert!(seven_hd_final.note.contains("Champion: Debsirin School"));
    let seven_hd_third = &seven_hd.cup_view.rounds[1];
    assert_eq!(seven_hd_third.name, "Third-place match");
    assert_eq!(seven_hd_third.status, "done");
    assert_eq!(seven_hd_third.ties.len(), 1);
    assert_eq!(seven_hd_third.ties[0].home, "Assumption College Thonburi");
    assert_eq!(seven_hd_third.ties[0].away, "Wichutit School");
    assert_eq!(seven_hd_third.ties[0].score, "3 - 7");
    let seven_hd_semi = &seven_hd.cup_view.rounds[2];
    assert_eq!(seven_hd_semi.name, "Semi-finals");
    assert_eq!(seven_hd_semi.status, "done");
    assert_eq!(seven_hd_semi.ties.len(), 2);
    assert_eq!(seven_hd_semi.ties[0].score, "3 - 1");
    assert_eq!(seven_hd_semi.ties[1].score, "2 - 1");
    let seven_hd_quarter = &seven_hd.cup_view.rounds[3];
    assert_eq!(seven_hd_quarter.name, "Quarter-finals");
    assert_eq!(seven_hd_quarter.status, "done");
    assert_eq!(seven_hd_quarter.ties.len(), 4);
    assert!(seven_hd_quarter.ties.iter().any(|tie| {
        tie.home == "Debsirin School" && tie.away == "Kanthararom School" && tie.score == "3 - 2"
    }));
    assert!(
        seven_hd_quarter
            .ties
            .iter()
            .any(|tie| { tie.home == "Assumption College Thonburi" && tie.score == "6 - 3" })
    );

    let jaturamitr = build_page(
        &data,
        "thai-youth-champion-cup-u18",
        None,
        Some("rounds"),
        None,
        None,
        "",
    )
    .expect("Jaturamitr");
    assert_eq!(jaturamitr.cup_view.rounds.len(), 5);
    assert_eq!(
        jaturamitr
            .cup_view
            .rounds
            .iter()
            .map(|round| round.ties.len())
            .collect::<Vec<_>>(),
        [1, 1, 2, 2, 2]
    );
    let jaturamitr_final = jaturamitr
        .cup_view
        .rounds
        .iter()
        .find(|round| round.name == "Final")
        .expect("Jaturamitr final");
    assert!(jaturamitr_final.note.contains("Champion: Debsirin School"));
    assert_eq!(jaturamitr_final.ties[0].score, "3 - 1");
    assert_eq!(jaturamitr_final.ties[0].away, "Bangkok Christian College");

    let university = build_page(
        &data,
        "thai-university-cup-u23",
        None,
        Some("rounds"),
        None,
        None,
        "",
    )
    .expect("University Cup");
    assert_eq!(university.cup_view.rounds.len(), 3);
    assert_eq!(
        university
            .cup_view
            .rounds
            .iter()
            .map(|round| round.ties.len())
            .collect::<Vec<_>>(),
        [1, 2, 4]
    );
    let university_qf = university
        .cup_view
        .rounds
        .iter()
        .find(|round| round.name == "Quarter-finals")
        .expect("University Cup quarter-finals");
    assert_eq!(university_qf.name, "Quarter-finals");
    assert!(university_qf.ties.iter().any(|tie| {
        tie.home == "Bangkok Thonburi University"
            && tie.away == "Suan Sunandha Rajabhat University"
            && tie.score == "1 - 0"
    }));
    let unavailable_qf = university_qf
        .ties
        .iter()
        .find(|tie| tie.home == "Thailand National Sports University")
        .expect("TNSU quarter-final");
    assert_eq!(unavailable_qf.score, "Score unavailable");
    assert_eq!(unavailable_qf.status, "Advanced");
    assert!(
        unavailable_qf
            .winner
            .contains("Thailand National Sports University")
    );
    assert_eq!(
        university_qf
            .ties
            .iter()
            .filter(|tie| tie.score == "Score unavailable")
            .count(),
        3
    );
    let semi = university
        .cup_view
        .rounds
        .iter()
        .find(|round| round.name == "Semi-finals")
        .expect("University semi-finals");
    let national_sports = semi
        .ties
        .iter()
        .find(|tie| tie.home == "Thailand National Sports University")
        .expect("National Sports semi-final");
    assert_eq!(national_sports.score, "1 - 1");
    assert_eq!(national_sports.away, "Bangkok Thonburi University");
    assert_eq!(national_sports.penalties, "Penalties: 5 - 4");
    assert!(
        national_sports
            .winner
            .contains("Thailand National Sports University")
    );
    let university_final = university
        .cup_view
        .rounds
        .iter()
        .find(|round| round.name == "Final")
        .expect("University final");
    assert!(
        university_final
            .note
            .contains("Champion: Thailand National Sports University")
    );
    assert_eq!(university_final.ties[0].score, "0 - 0");
    assert_eq!(university_final.ties[0].penalties, "Penalties: 4 - 3");
}

#[test]
fn youth_league_parents_own_three_age_groups() {
    let data = data();
    let parents = [
        (
            "thai-youth-league-u18",
            "Thai Youth League 1",
            "ฟุตบอลเยาวชน สมาคมฯ ลีก 1",
        ),
        (
            "thai-youth-league-u16",
            "Thai Youth League 2",
            "ฟุตบอลเยาวชน สมาคมฯ ลีก 2",
        ),
        (
            "thai-youth-league-u14",
            "Thai Youth League 3",
            "ฟุตบอลเยาวชน สมาคมฯ ลีก 3",
        ),
    ];

    for (id, name, thai) in parents {
        let competition = data.competition(id).expect("youth league parent");
        assert_eq!(competition.name, name);
        assert_eq!(competition.age_group, None);
        assert!(
            competition.aliases.iter().any(|alias| alias == thai),
            "missing Thai label for {id}"
        );
        assert_eq!(competition.seasons.len(), 3);
        assert_eq!(
            competition
                .seasons
                .iter()
                .filter(|season| season.is_current)
                .count(),
            1
        );

        for (season, age) in competition.seasons.iter().zip(["U18", "U16", "U14"]) {
            assert_eq!(season.age_group.as_deref(), Some(age));
            assert_eq!(season.id, format!("2026-{}", age.to_lowercase()));

            let teams = build_page(&data, id, Some(&season.id), Some("teams"), None, None, "")
                .expect("youth teams page");
            assert!(!teams.teams.visible);
            assert_eq!(teams.teams.empty_title, "No verified team list yet");
            assert_eq!(teams.teams.roster_status, "unavailable");
            assert_eq!(teams.teams.roster_badge, "Roster unavailable");
            assert!(
                teams.teams.empty_message.contains(name) && teams.teams.empty_message.contains(age),
                "empty message should name the parent and age: {}",
                teams.teams.empty_message
            );

            let standings = build_page(
                &data,
                id,
                Some(&season.id),
                Some("standings"),
                None,
                None,
                "",
            )
            .expect("youth standings page");
            assert!(!standings.standings.visible);
            assert_eq!(standings.standings.empty_title, "No standings yet");
            assert_eq!(
                standings.standings.empty_message,
                "No verified records yet."
            );

            for (tab, title) in [
                ("results", "No results yet"),
                ("fixtures", "No fixtures yet"),
            ] {
                let page = build_page(&data, id, Some(&season.id), Some(tab), None, None, "")
                    .expect("youth matches page");
                assert!(!page.matches.visible);
                assert_eq!(page.matches.empty_title, title);
                assert_eq!(page.matches.empty_message, "No verified records yet.");
            }

            let scorers = build_page(&data, id, Some(&season.id), Some("scorers"), None, None, "")
                .expect("youth scorers page");
            assert!(!scorers.scorers.visible);
            assert_eq!(scorers.scorers.empty_message, "No verified records yet.");
        }

        let default_page =
            build_page(&data, id, None, Some("teams"), None, None, "").expect("default page");
        assert_eq!(default_page.season_id, "2026-u18");
    }

    let nav = build_nav(&data, None, None);
    let section = nav
        .sections
        .iter()
        .find(|section| section.title == "Youth League")
        .expect("youth nav section");
    let groups = section
        .items
        .iter()
        .filter(|item| item.is_group)
        .collect::<Vec<_>>();
    assert_eq!(groups.len(), 4, "exactly four expandable parents");
    assert_eq!(groups[0].label, "Thai Youth League (FAT & SAT)");
    assert_eq!(groups[0].subtitle, "(ลีกเยาวชน สมาคมฟุตบอลฯ)");
    assert_eq!(
        groups[0]
            .children
            .iter()
            .map(|child| child.label.as_str())
            .collect::<Vec<_>>(),
        [
            "U21 PEA Youngster League",
            "U18 Prime Minister's Cup",
            "U16 Prime Minister's Cup",
            "U14 Prime Minister's Cup",
        ]
    );
    for (group, (id, name)) in groups.iter().skip(1).zip([
        ("thai-school-league-type-a", "Thai School League (DPE)"),
        ("thai-school-league-type-b", "Thai School League (DPE)"),
        ("thai-school-league-general", "Thai School League (DPE)"),
    ]) {
        assert_eq!(group.label, name);
        assert!(group.subtitle.contains("กรมพลฯ"));
        let labels = group
            .children
            .iter()
            .map(|child| child.label.as_str())
            .collect::<Vec<_>>();
        let expected_labels = match id {
            "thai-school-league-type-a" => [
                "U18 Daily News Cup",
                "U16 Daily News Cup",
                "U14 Daily News Cup",
            ],
            "thai-school-league-type-b" => {
                ["U18 DPE Wow Cup", "U16 DPE Wow Cup", "U14 DPE Wow Cup"]
            }
            _ => ["U18", "U16", "U14"],
        };
        assert_eq!(labels, expected_labels);
        assert_eq!(
            group
                .children
                .iter()
                .map(|child| child.href.clone())
                .collect::<Vec<_>>(),
            ["2026-u18", "2026-u16", "2026-u14"]
                .map(|season| format!("/competitions/{id}?season={season}"))
        );
    }

    for (id, expected_name, expected_age) in [
        ("thai-youth-fa-cup-u17", "Thai Youth FA Cup (U17)", "U17"),
        (
            "thai-youth-league-cup-u18",
            "Thai Youth League Cup (U18)",
            "U18",
        ),
        (
            "thai-youth-champion-cup-u18",
            "Thai Youth Champion Cup (U18)",
            "U18",
        ),
    ] {
        let competition = data.competition(id).expect("youth cup");
        assert_eq!(competition.name, expected_name);
        assert_eq!(competition.age_group.as_deref(), Some(expected_age));
        assert_eq!(competition.seasons.len(), 1);
        assert_eq!(competition.seasons[0].id, "2026");
    }
}

#[test]
fn bcfc_and_bgpu_youth_cups_are_expandable_nav_groups() {
    let data = data();
    let nav = build_nav(&data, None, None);
    let section = nav
        .sections
        .iter()
        .find(|section| section.title == "Youth Cup")
        .expect("youth cup nav section");
    let groups = section
        .items
        .iter()
        .filter(|item| item.is_group)
        .collect::<Vec<_>>();
    assert_eq!(
        groups.len(),
        2,
        "BCFC and BGPU are the only Youth Cup groups"
    );
    assert_eq!(groups[0].label, "BCFC Youth Cup");
    assert_eq!(groups[0].subtitle, "(สโสมรบางกอกซิตี้ ยูธ คัพ)");
    assert!(groups[0].open, "BCFC group starts expanded");
    assert!(!groups[0].active, "expanded does not mean the current page");
    assert_eq!(
        groups[0]
            .children
            .iter()
            .map(|child| child.label.as_str())
            .collect::<Vec<_>>(),
        ["U18", "U16", "U14", "U12"]
    );
    assert_eq!(
        groups[0]
            .children
            .iter()
            .map(|child| child.href.as_str())
            .collect::<Vec<_>>(),
        [
            "/competitions/bcfc-youth-cup-u18",
            "/competitions/bcfc-youth-cup-u16",
            "/competitions/bcfc-youth-cup-u14",
            "/competitions/bcfc-youth-cup-u12",
        ]
    );
    assert_eq!(groups[1].label, "BGPU Youth Cup");
    assert_eq!(groups[1].subtitle, "(สโมสรบางกอกกล๊าส ยูธ คัพ)");
    assert!(groups[1].open, "BGPU group starts expanded");
    assert_eq!(
        groups[1]
            .children
            .iter()
            .map(|child| child.label.as_str())
            .collect::<Vec<_>>(),
        ["U19", "U15"]
    );

    let active_nav = build_nav(&data, Some("bcfc-youth-cup-u16"), None);
    let active_group = active_nav
        .sections
        .iter()
        .find(|section| section.title == "Youth Cup")
        .and_then(|section| section.items.iter().find(|item| item.is_group))
        .expect("BCFC nav group");
    assert!(active_group.active);
    let active_labels = active_group
        .children
        .iter()
        .filter(|child| child.active)
        .map(|child| child.label.as_str())
        .collect::<Vec<_>>();
    assert_eq!(active_labels, ["U16"]);
    let other_group = active_nav
        .sections
        .iter()
        .find(|section| section.title == "Youth Cup")
        .and_then(|section| section.items.iter().filter(|item| item.is_group).nth(1))
        .expect("BGPU nav group");
    assert!(!other_group.active, "BCFC page must not highlight BGPU");

    for id in [
        "bcfc-youth-cup-u18",
        "bcfc-youth-cup-u16",
        "bcfc-youth-cup-u14",
        "bcfc-youth-cup-u12",
        "bgpu-youth-cup-u19",
        "bgpu-youth-cup-u15",
    ] {
        build_page(&data, id, None, Some("rounds"), None, None, "").expect(id);
    }
}

#[test]
fn team_registry_populates_team_first_views() {
    let data = data();
    let t1 =
        build_page(&data, "thai-league-1", None, Some("teams"), None, None, "").expect("T1 teams");
    assert_eq!(t1.teams.count, 16);
    assert_eq!(t1.teams.verified_count, 16);
    assert_eq!(t1.teams.unverified_count, 0);

    let t2 =
        build_page(&data, "thai-league-2", None, Some("teams"), None, None, "").expect("T2 teams");
    assert_eq!(t2.teams.count, 18);

    let t3 = build_page(
        &data,
        "thai-league-3",
        None,
        Some("teams"),
        Some("group-2"),
        None,
        "",
    )
    .expect("T3 teams");
    assert_eq!(t3.teams.group_name, "Northeastern Region");
    assert_eq!(t3.teams.count, 5);
    assert_eq!(t3.teams.unverified_count, 5);

    let youth = build_page(
        &data,
        "thai-youth-league-u18",
        None,
        Some("teams"),
        None,
        None,
        "",
    )
    .expect("youth teams");
    assert!(!youth.teams.visible);
    assert_eq!(youth.teams.count, 0);
}

#[test]
fn roster_fallback_metadata_is_exposed_without_standings_leakage() {
    let data = data();

    let type_a_u14 = build_page(
        &data,
        "thai-school-league-type-a",
        Some("2026-u14"),
        Some("teams"),
        None,
        None,
        "",
    )
    .expect("Type A U14 teams");
    assert_eq!(type_a_u14.teams.count, 16);
    assert_eq!(type_a_u14.teams.roster_status, "latest_verified");
    assert_eq!(type_a_u14.teams.displayed_season, "2024");
    assert_eq!(type_a_u14.teams.source_season, "2024");
    assert!(
        type_a_u14
            .teams
            .roster_badge
            .contains("Latest verified roster: 2024")
    );
    assert!(
        type_a_u14
            .teams
            .roster_meta_line
            .contains("Displayed season 2024")
    );
    assert!(
        type_a_u14
            .data_warnings
            .iter()
            .any(|warning| warning.contains("latest verified roster is shown for reference"))
    );

    let type_a_u18 = build_page(
        &data,
        "thai-school-league-type-a",
        Some("2026-u18"),
        Some("teams"),
        None,
        None,
        "",
    )
    .expect("Type A U18 teams");
    assert_eq!(type_a_u18.teams.roster_status, "current");
    assert_eq!(type_a_u18.teams.displayed_season, "2026");

    let youth_champion = build_page(
        &data,
        "thai-youth-champion-cup-u18",
        None,
        Some("teams"),
        None,
        None,
        "",
    )
    .expect("Youth Champion Cup teams");
    assert_eq!(youth_champion.teams.count, 4);
    assert_eq!(youth_champion.teams.roster_status, "latest_verified");
    assert_eq!(youth_champion.teams.displayed_season, "2025");
    assert!(
        youth_champion
            .teams
            .roster_badge
            .contains("Latest verified roster: 2025")
    );

    let youth_fa_cup = build_page(
        &data,
        "thai-youth-fa-cup-u17",
        None,
        Some("teams"),
        None,
        None,
        "",
    )
    .expect("Youth FA Cup teams");
    assert_eq!(youth_fa_cup.teams.roster_status, "partial");
    assert!(youth_fa_cup.teams.roster_badge.contains("Partial list"));

    let general = build_page(
        &data,
        "thai-school-league-general",
        Some("2026-u12"),
        Some("teams"),
        None,
        None,
        "",
    )
    .expect("General teams");
    assert_eq!(general.teams.roster_status, "unavailable");
    assert_eq!(general.teams.count, 0);
    assert!(
        general
            .data_warnings
            .iter()
            .any(|warning| warning.contains("Roster unavailable"))
    );

    // Fallback teams must never be joined into current-season tables.
    for tab in ["standings", "results", "fixtures", "stats", "scorers"] {
        let page = build_page(
            &data,
            "thai-school-league-type-a",
            Some("2026-u14"),
            Some(tab),
            None,
            None,
            "",
        )
        .expect("Type A U14 fallback tab");
        assert!(!page.standings.visible, "standings leaked for {tab}");
        assert!(!page.matches.visible, "matches leaked for {tab}");
        assert!(!page.stats.visible, "stats leaked for {tab}");
        assert!(!page.scorers.visible, "scorers leaked for {tab}");
    }

    let fallback_rounds = build_page(
        &data,
        "thai-youth-champion-cup-u18",
        None,
        Some("rounds"),
        None,
        None,
        "",
    )
    .expect("Youth Champion Cup rounds");
    assert!(fallback_rounds.cup_view.visible);
    let fallback_final = fallback_rounds
        .cup_view
        .rounds
        .iter()
        .find(|round| round.name == "Final")
        .expect("Youth Champion Cup final");
    assert!(fallback_final.note.contains("Champion: Debsirin School"));
    assert_eq!(fallback_final.ties[0].score, "3 - 1");

    for (competition_id, season_id) in [
        ("thai-school-league-type-b", Some("2026-u16")),
        ("thai-youth-fa-cup-u17", None),
        ("thai-youth-league-cup-u18", None),
        ("thai-youth-champion-cup-u18", None),
        ("thai-university-cup-u23", None),
    ] {
        for tab in ["standings", "results", "fixtures", "stats", "scorers"] {
            let page = build_page(&data, competition_id, season_id, Some(tab), None, None, "")
                .expect("fallback competition tab");
            assert!(
                !page.standings.visible,
                "standings leaked for {competition_id} / {tab}"
            );
            assert!(
                !page.matches.visible,
                "matches leaked for {competition_id} / {tab}"
            );
            assert!(
                !page.stats.visible,
                "stats leaked for {competition_id} / {tab}"
            );
            assert!(
                !page.scorers.visible,
                "scorers leaked for {competition_id} / {tab}"
            );
        }
    }
}

#[test]
fn college_cup_bracket_is_corrected() {
    let data = data();

    let teams = build_page(
        &data,
        "thai-college-cup-u19",
        None,
        Some("teams"),
        None,
        None,
        "",
    )
    .expect("college cup teams");
    assert_eq!(teams.teams.count, 8);
    assert_eq!(teams.teams.roster_status, "partial");
    assert!(teams.teams.roster_badge.contains("Partial list"));
    assert!(
        teams
            .teams
            .rows
            .iter()
            .any(|row| row.display_name.contains("Thawee SC"))
    );
    assert!(
        !teams
            .teams
            .rows
            .iter()
            .any(|row| row.display_name.to_lowercase().contains("yasothon"))
    );

    let rounds = build_page(
        &data,
        "thai-college-cup-u19",
        None,
        Some("rounds"),
        None,
        None,
        "",
    )
    .expect("college cup rounds");
    assert!(rounds.cup_view.visible);
    assert_eq!(rounds.cup_view.rounds.len(), 3);

    let quarter = rounds
        .cup_view
        .rounds
        .iter()
        .find(|round| round.name == "Quarter-finals")
        .expect("quarter-final round");
    assert_eq!(quarter.ties.len(), 4);
    assert!(
        quarter
            .ties
            .iter()
            .any(|tie| tie.score == "6 - 1" && tie.home.contains("Rajdamnern"))
    );
    assert!(
        quarter
            .ties
            .iter()
            .any(|tie| tie.score == "0 - 7" && tie.away.contains("Thawee SC"))
    );
    let chonburi_qf = quarter
        .ties
        .iter()
        .find(|tie| tie.home.contains("Chonburi"))
        .expect("Chonburi quarter-final");
    assert_eq!(chonburi_qf.score, "Score unavailable");
    assert!(chonburi_qf.winner.contains("Chonburi"));
    assert!(chonburi_qf.winner.contains("inferred from next round"));
    let lampang_qf = quarter
        .ties
        .iter()
        .find(|tie| tie.home.contains("Lampang"))
        .expect("Lampang quarter-final");
    assert_eq!(lampang_qf.score, "Score unavailable");
    assert!(lampang_qf.winner.contains("Lampang"));
    assert!(
        quarter
            .ties
            .iter()
            .all(|tie| !tie.away.contains("Yasothon"))
    );

    let semi = rounds
        .cup_view
        .rounds
        .iter()
        .find(|round| round.name == "Semi-finals")
        .expect("semi-final round");
    assert_eq!(semi.ties.len(), 2);
    let penalty = semi
        .ties
        .iter()
        .find(|tie| !tie.penalties.is_empty())
        .expect("penalty semi-final");
    assert_eq!(penalty.score, "1 - 1");
    assert_eq!(penalty.penalties, "Penalties: 4 - 5");
    assert!(penalty.winner.contains("Chonburi"));

    let final_round = rounds
        .cup_view
        .rounds
        .iter()
        .find(|round| round.name == "Final")
        .expect("final round");
    assert_eq!(final_round.ties.len(), 1);
    assert_eq!(final_round.ties[0].score, "0 - 2");
    assert!(
        final_round
            .ties
            .iter()
            .all(|tie| !tie.away.contains("Yasothon"))
    );
    assert!(final_round.note.contains("Champion: Thawee SC"));
    assert!(final_round.note.contains("alternate final claim"));
    assert!(
        final_round
            .ties
            .iter()
            .all(|tie| !tie.home.contains("Yasothon") && !tie.away.contains("Yasothon"))
    );
}

#[test]
fn bcfc_and_bgpu_youth_cups_have_2026_knockout_records() {
    let data = data();

    let bcfc_u12 = build_page(
        &data,
        "bcfc-youth-cup-u12",
        None,
        Some("rounds"),
        None,
        None,
        "",
    )
    .expect("BCFC U12");
    assert_eq!(bcfc_u12.cup_view.rounds.len(), 3);
    let u12_final = &bcfc_u12.cup_view.rounds[0];
    assert_eq!(u12_final.name, "Final");
    assert_eq!(u12_final.status, "done");
    assert_eq!(u12_final.ties[0].home, "Mazda Laos GB FC");
    assert_eq!(u12_final.ties[0].score, "3 - 1");
    assert!(u12_final.note.contains("Champion: Mazda Laos GB FC"));
    assert!(bcfc_u12.cup_view.rounds.iter().any(|round| {
        round.name == "Quarter-finals"
            && round
                .ties
                .iter()
                .any(|tie| tie.home == "Mazda Laos GB FC" && tie.score == "9 - 0")
    }));
    assert!(bcfc_u12.cup_view.rounds.iter().any(|round| {
        round.name == "Semi-finals"
            && round
                .ties
                .iter()
                .any(|tie| tie.home == "Mazda Laos GB FC" && tie.score == "1 - 0")
    }));

    let bcfc_u14 = build_page(
        &data,
        "bcfc-youth-cup-u14",
        None,
        Some("rounds"),
        None,
        None,
        "",
    )
    .expect("BCFC U14");
    assert_eq!(bcfc_u14.cup_view.rounds.len(), 1);
    assert_eq!(bcfc_u14.cup_view.rounds[0].name, "Final");
    assert_eq!(bcfc_u14.cup_view.rounds[0].ties[0].score, "4 - 0");
    assert!(
        bcfc_u14.cup_view.rounds[0].ties[0]
            .winner
            .contains("Somphotpattana School")
    );

    let bcfc_u16 = build_page(
        &data,
        "bcfc-youth-cup-u16",
        None,
        Some("rounds"),
        None,
        None,
        "",
    )
    .expect("BCFC U16");
    assert_eq!(bcfc_u16.cup_view.rounds.len(), 1);
    assert_eq!(
        bcfc_u16.cup_view.rounds[0].ties[0].score,
        "Score unavailable"
    );
    assert!(
        bcfc_u16.cup_view.rounds[0].ties[0]
            .winner
            .contains("Pathumkongka School")
    );

    let bcfc_u18 = build_page(
        &data,
        "bcfc-youth-cup-u18",
        None,
        Some("rounds"),
        None,
        None,
        "",
    )
    .expect("BCFC U18");
    assert!(bcfc_u18.cup_view.name.contains("2026 U18"));
    assert_eq!(bcfc_u18.cup_view.rounds.len(), 1);
    assert_eq!(
        bcfc_u18.cup_view.rounds[0].ties[0].score,
        "Score unavailable"
    );
    assert!(
        bcfc_u18.cup_view.rounds[0].ties[0]
            .winner
            .contains("Port FC")
    );

    let bgpu_u19 = build_page(
        &data,
        "bgpu-youth-cup-u19",
        None,
        Some("rounds"),
        None,
        None,
        "",
    )
    .expect("BGPU U19");
    assert_eq!(bgpu_u19.cup_view.rounds.len(), 3);
    let bgpu_final = &bgpu_u19.cup_view.rounds[0];
    assert_eq!(bgpu_final.name, "Final");
    assert_eq!(bgpu_final.ties[0].score, "0 - 0");
    assert_eq!(bgpu_final.ties[0].penalties, "Penalties: 4 - 5");
    assert!(
        bgpu_final.ties[0]
            .winner
            .contains("Assumption College Sriracha (penalty shootout)")
    );
    assert!(bgpu_u19.cup_view.rounds.iter().any(|round| {
        round.name == "Quarter-finals"
            && round
                .ties
                .iter()
                .any(|tie| tie.home == "Assumption College Sriracha" && tie.score == "4 - 2")
    }));

    let bgpu_u15 = build_page(
        &data,
        "bgpu-youth-cup-u15",
        None,
        Some("rounds"),
        None,
        None,
        "",
    )
    .expect("BGPU U15");
    assert_eq!(bgpu_u15.cup_view.rounds.len(), 1);
    assert_eq!(
        bgpu_u15.cup_view.rounds[0].ties[0].score,
        "Score unavailable"
    );
    assert!(
        bgpu_u15.cup_view.rounds[0].ties[0]
            .winner
            .contains("Assumption College Thonburi")
    );
}

#[test]
fn unresolved_records_are_reported_not_presented() {
    let data = data();
    let page = build_page(
        &data,
        "thai-league-1",
        Some("2025-26"),
        Some("results"),
        None,
        None,
        "",
    )
    .expect("page");
    assert!(page.matches.unresolved_count > 0);
    assert!(
        page.data_warnings
            .iter()
            .any(|warning| warning.contains("could not be linked"))
    );
}
