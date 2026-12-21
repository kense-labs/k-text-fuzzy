import std;
import text_fuzzy from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    for i in 0..16 {
        var q: const u8[:] = "ab";
        var t: const u8[:] = "ab";
        var want_match = true;
        if i == 0 { q = "ab"; t = "ab"; want_match = true; }
        else if i == 1 { q = "AB"; t = "ab"; want_match = true; }
        else if i == 2 { q = "ab"; t = "a_b"; want_match = true; }
        else if i == 3 { q = "ab"; t = "xaybz"; want_match = true; }
        else if i == 4 { q = "k"; t = "kense"; want_match = true; }
        else if i == 5 { q = "ks"; t = "kense"; want_match = true; }
        else if i == 6 { q = "fm"; t = "fooMap"; want_match = true; }
        else if i == 7 { q = "abc"; t = "a-b-c"; want_match = true; }
        else if i == 8 { q = "ba"; t = "ab"; want_match = false; }
        else if i == 9 { q = "abc"; t = "ab"; want_match = false; }
        else if i == 10 { q = "z"; t = "abc"; want_match = false; }
        else if i == 11 { q = "aa"; t = "a"; want_match = false; }
        else if i == 12 { q = "ab"; t = ""; want_match = false; }
        else if i == 13 { q = "xyz"; t = "xy"; want_match = false; }
        else if i == 14 { q = "kk"; t = "kense"; want_match = false; }
        else { q = "zz"; t = "z_a"; want_match = false; }

        var res = text_fuzzy::FuzzyMatch { .. };
        let rc = text_fuzzy::score_match(q, t, res);
        var post = rc == 0;
        if want_match {
            if !res.matched || res.first_pos < 0 { post = false; }
        } else {
            if res.matched || res.score != 0 || res.first_pos != -1 { post = false; }
        }
        law(k, want_match, res.matched, post);
        k += 1;
    }
    var pos: i64[>..] = [];
    var mp = text_fuzzy::FuzzyMatch { .. };
    let rmp = text_fuzzy::match_positions("fm", "fooMap", pos, mp);
    law(k, true, rmp == 0 && mp.matched, pos.len == 2 && pos[0] == 0 && pos[1] == 3 && text_fuzzy::is_subsequence("fm", "fooMap")); k += 1;
    var cs = text_fuzzy::FuzzyMatch { .. };
    let rcs = text_fuzzy::score_match_case_sensitive("fM", "fooMap", cs);
    law(k, true, rcs == 0 && cs.matched, text_fuzzy::compare_match(cs, mp) == 0); k += 1;
}
