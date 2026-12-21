namespace text_fuzzy_core;
import std;

inline fn to_lower_ascii(b: u8) -> u8 {
    if b >= 65 && b <= 90 { return (b + 32) as u8; }
    return b;
}

inline fn is_sep(b: u8) -> bool {
    return b == 47 || b == 45 || b == 95 || b == 32 || b == 46;
}

inline fn is_upper(b: u8) -> bool {
    return b >= 65 && b <= 90;
}

inline fn is_lower(b: u8) -> bool {
    return b >= 97 && b <= 122;
}
