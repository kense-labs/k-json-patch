namespace json_patch;

import std;
import json;

inline fn valid(text: const u8[:]) -> bool {
    var r = json::reader(text); json::skip(r); return json::finish(r);
}
inline fn child(text: const u8[:], key: const u8[:]) -> i64, i64 {
    var r = json::reader(text); let kind = json::peek(r);
    if kind != '{' && kind != '[' { return -1, -1; }
    r.pos += 1; var index = 0;
    loop {
        let c = json::peek(r); if c == '}' || c == ']' || c == 0 { return -1, -1; }
        var match_key = false;
        if kind == '{' {
            var buf: u8[>..] = []; let name = json::read_string(r, buf);
            match_key = name == key;
            if json::peek(r) != ':' { return -1, -1; } r.pos += 1;
        } else { let digits = str(index); match_key = digits[..] == key; }
        json::peek(r); let start = r.pos; json::skip(r);
        if r.error.len != 0 { return -1, -1; }
        if match_key { return start, r.pos; }
        if json::peek(r) != ',' { return -1, -1; }
        r.pos += 1; index += 1;
    }
}
fn resolve_pointer(text: const u8[:], pointer: const u8[:]) -> i64, i64 {
    if !valid(text) { return -1, -1; }
    var r = json::reader(text); json::peek(r); var lo = r.pos; json::skip(r); var hi = r.pos;
    if pointer.len == 0 { return lo, hi; }
    if pointer[0] != '/' { return -1, -1; }
    var depth = 0; var start = 1;
    for end in 1..pointer.len + 1 {
        if end < pointer.len && pointer[end] != '/' { continue; }
        depth += 1; if depth > 64 { return -1, -1; }
        var name: u8[>..] = []; var i = start;
        while i < end {
            if pointer[i] == '~' { i += 1; if i == end || pointer[i] < '0' || pointer[i] > '1' { return -1, -1; }
                name.push(if pointer[i] == '1' { '/' } else { '~' }); }
            else { name.push(pointer[i]); } i += 1; }
        let a, b = child(text[lo..hi], name); if a < 0 { return -1, -1; }
        hi = lo + b; lo += a; start = end + 1;
    }
    return lo, hi;
}
inline fn pointer_diagnostic(text: const u8[:], p: const u8[:]) -> u8[>..] {
    let a, b = resolve_pointer(text, p); if a < 0 { return str("invalid document or path ", p); } return str("");
}

inline fn patch_diagnostic(text: const u8[:], path: const u8[:], value: const u8[:]) -> u8[>..] {
    if !valid(value) { return str("invalid replacement at ", path); } return pointer_diagnostic(text, path);
}
fn apply_patch(text: const u8[:], path: const u8[:], value: const u8[:], out: u8[>..]&) -> bool {
    if patch_diagnostic(text, path, value).len != 0 { return false; }
    let a, b = resolve_pointer(text, path); if a < 0 { return false; }
    out.append(text[..a]); out.append(value); out.append(text[b..]); return true;
}
