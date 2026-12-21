namespace text_fuzzy;
import std;
import .internal.text_fuzzy_core;

struct FuzzyMatch {
    matched:   bool = false,
    score:     i64  = 0,
    first_pos: i64  = -1,
}

inline fn fuzzy_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    return "empty query not allowed";
}

inline fn score_match(query: const u8[:], target: const u8[:], out: FuzzyMatch&) -> i64 {
    out = FuzzyMatch { .. };
    if query.len == 0 {
        return 1;
    }
    if query.len > target.len {
        return 0;
    }
    var q_idx:     i64 = 0;
    var score:     i64 = 0;
    var prev_pos:  i64 = -2;
    var first_pos: i64 = -1;
    for t_idx in target.len {
        if q_idx >= query.len { break; }
        if text_fuzzy_core::to_lower_ascii(target[t_idx]) == text_fuzzy_core::to_lower_ascii(query[q_idx]) {
            if first_pos < 0 { first_pos = t_idx; }
            score += 10;
            if t_idx == 0 {
                score += 8;
            } else if text_fuzzy_core::is_sep(target[t_idx - 1]) || (text_fuzzy_core::is_lower(target[t_idx - 1]) && text_fuzzy_core::is_upper(target[t_idx])) {
                score += 6;
            }
            if prev_pos >= 0 {
                if t_idx == prev_pos + 1 {
                    score += 5;
                } else {
                    score -= (t_idx - prev_pos - 1);
                }
            }
            prev_pos = t_idx;
            q_idx += 1;
        }
    }
    if q_idx == query.len {
        out = FuzzyMatch { matched: true, score: score, first_pos: first_pos };
    }
    return 0;
}

inline fn is_subsequence(query: const u8[:], target: const u8[:]) -> bool {
    if query.len == 0 { return false; }
    if query.len > target.len { return false; }
    var qi: i64 = 0;
    var ti: i64 = 0;
    while ti < target.len && qi < query.len {
        if text_fuzzy_core::to_lower_ascii(target[ti]) == text_fuzzy_core::to_lower_ascii(query[qi]) {
            qi += 1;
        }
        ti += 1;
    }
    return qi == query.len;
}

inline fn match_positions(query: const u8[:], target: const u8[:], positions: i64[>..]&, out: FuzzyMatch&) -> i64 {
    out = FuzzyMatch { .. };
    if query.len == 0 { return 1; }
    if query.len > target.len { return 0; }
    let base_len = positions.len;
    var q_idx:     i64 = 0;
    var score:     i64 = 0;
    var prev_pos:  i64 = -2;
    var first_pos: i64 = -1;
    for t_idx in target.len {
        if q_idx >= query.len { break; }
        if text_fuzzy_core::to_lower_ascii(target[t_idx]) == text_fuzzy_core::to_lower_ascii(query[q_idx]) {
            if first_pos < 0 { first_pos = t_idx; }
            positions.push(t_idx);
            score += 10;
            if t_idx == 0 {
                score += 8;
            } else if text_fuzzy_core::is_sep(target[t_idx - 1]) || (text_fuzzy_core::is_lower(target[t_idx - 1]) && text_fuzzy_core::is_upper(target[t_idx])) {
                score += 6;
            }
            if prev_pos >= 0 {
                if t_idx == prev_pos + 1 {
                    score += 5;
                } else {
                    score -= (t_idx - prev_pos - 1);
                }
            }
            prev_pos = t_idx;
            q_idx += 1;
        }
    }
    if q_idx == query.len {
        out = FuzzyMatch { matched: true, score: score, first_pos: first_pos };
    } else {
        while positions.len > base_len { let _ = positions.pop(); }
    }
    return 0;
}

inline fn score_match_case_sensitive(query: const u8[:], target: const u8[:], out: FuzzyMatch&) -> i64 {
    out = FuzzyMatch { .. };
    if query.len == 0 { return 1; }
    if query.len > target.len { return 0; }
    var q_idx:     i64 = 0;
    var score:     i64 = 0;
    var prev_pos:  i64 = -2;
    var first_pos: i64 = -1;
    for t_idx in target.len {
        if q_idx >= query.len { break; }
        if target[t_idx] == query[q_idx] {
            if first_pos < 0 { first_pos = t_idx; }
            score += 10;
            if t_idx == 0 {
                score += 8;
            } else if text_fuzzy_core::is_sep(target[t_idx - 1]) || (text_fuzzy_core::is_lower(target[t_idx - 1]) && text_fuzzy_core::is_upper(target[t_idx])) {
                score += 6;
            }
            if prev_pos >= 0 {
                if t_idx == prev_pos + 1 {
                    score += 5;
                } else {
                    score -= (t_idx - prev_pos - 1);
                }
            }
            prev_pos = t_idx;
            q_idx += 1;
        }
    }
    if q_idx == query.len {
        out = FuzzyMatch { matched: true, score: score, first_pos: first_pos };
    }
    return 0;
}

inline fn compare_match(a: FuzzyMatch, b: FuzzyMatch) -> i64 {
    if a.matched != b.matched { return if a.matched { 1 } else { -1 }; }
    if !a.matched { return 0; }
    if a.score != b.score { return if a.score > b.score { 1 } else { -1 }; }
    if a.first_pos != b.first_pos { return if a.first_pos < b.first_pos { 1 } else { -1 }; }
    return 0;
}
