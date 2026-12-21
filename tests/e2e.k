import std;
import text_fuzzy from "..";

fn main() {
    var m1 = text_fuzzy::FuzzyMatch { .. };
    var m2 = text_fuzzy::FuzzyMatch { .. };
    // 01: consecutive prefix scores higher than scattered match
    assert(text_fuzzy::score_match("kfs", "kfs_path", m1) == 0 && m1.matched);
    assert(text_fuzzy::score_match("kfs", "xkyfzzs", m2) == 0 && m2.matched);
    assert(m1.score > m2.score && m1.first_pos == 0);

    // 02: empty query diagnostic & non-subsequence miss
    var m3 = text_fuzzy::FuzzyMatch { .. };
    let rc_empty = text_fuzzy::score_match("", "abc", m3);
    assert(rc_empty == 1 && text_fuzzy::fuzzy_diagnostic(rc_empty) == "empty query not allowed");
    assert(text_fuzzy::score_match("xyz", "abxy", m3) == 0 && !m3.matched);

    // 03: camelCase boundary match
    var m4 = text_fuzzy::FuzzyMatch { .. };
    assert(text_fuzzy::score_match("fm", "formatMap", m4) == 0 && m4.matched && m4.score > 20);

    // 04: separator & camelCase boundary bonus
    var m5 = text_fuzzy::FuzzyMatch { .. };
    assert(text_fuzzy::score_match("kp", "kfs_path", m5) == 0 && m5.matched && m5.score > 20);
    assert(text_fuzzy::score_match("fm", "fooMap", m5) == 0 && m5.matched && m5.score > 20);
    assert(text_fuzzy::fuzzy_diagnostic(0) == "ok");
    assert(text_fuzzy::is_subsequence("kfs", "kfs_path") && !text_fuzzy::is_subsequence("xyz", "abxy"));
    var pos: i64[>..] = [];
    var mp = text_fuzzy::FuzzyMatch { .. };
    assert(text_fuzzy::match_positions("fm", "fooMap", pos, mp) == 0 && mp.matched && pos.len == 2 && pos[0] == 0 && pos[1] == 3);
    var cs = text_fuzzy::FuzzyMatch { .. };
    assert(text_fuzzy::score_match_case_sensitive("fM", "fooMap", cs) == 0 && cs.matched);
    assert(text_fuzzy::score_match_case_sensitive("fm", "fooMap", cs) == 0 && !cs.matched);
    assert(text_fuzzy::compare_match(m1, m2) == 1 && text_fuzzy::compare_match(m2, m1) == -1 && text_fuzzy::compare_match(m1, m1) == 0);
    print("E2E OK");
}
