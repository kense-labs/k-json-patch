namespace json_patch;

import std;
import json;

inline fn valid(text: const u8[:]) -> bool {
    var r = json::reader(text); json::skip(r); return json::finish(r);
}

inline fn parse_array_index(key: const u8[:]) -> i64 {
    if key.len == 0 { return -1; }
    if key.len == 1 {
        let c = key[0];
        return if c >= '0' && c <= '9' { c - '0' } else { -1 };
    }
    if key[0] == '0' { return -1; }
    var v: i64 = 0;
    for b in key {
        if b < '0' || b > '9' { return -1; }
        v = v * 10 + (b - '0');
    }
    return v;
}

inline fn child(text: const u8[:], key: const u8[:]) -> i64, i64 {
    var r = json::reader(text); let kind = json::peek(r);
    if kind != '{' && kind != '[' { return -1, -1; }
    r.pos += 1;
    if kind == '[' {
        let target = parse_array_index(key);
        if target < 0 { return -1, -1; }
        var index: i64 = 0;
        loop {
            let c = json::peek(r); if c == ']' || c == 0 { return -1, -1; }
            let start = r.pos; json::skip(r);
            if r.error.len != 0 { return -1, -1; }
            if index == target { return start, r.pos; }
            if json::peek(r) != ',' { return -1, -1; }
            r.pos += 1; index += 1;
        }
    }
    var buf: u8[>..] = [];
    loop {
        let c = json::peek(r); if c == '}' || c == 0 { return -1, -1; }
        buf.resize(0);
        let name = json::read_string(r, buf);
        let match_key = name == key;
        if json::peek(r) != ':' { return -1, -1; } r.pos += 1;
        json::peek(r); let start = r.pos; json::skip(r);
        if r.error.len != 0 { return -1, -1; }
        if match_key { return start, r.pos; }
        if json::peek(r) != ',' { return -1, -1; }
        r.pos += 1;
    }
}

fn resolve_pointer(text: const u8[:], pointer: const u8[:]) -> i64, i64 {
    var r = json::reader(text);
    json::peek(r);
    var lo = r.pos;
    json::skip(r);
    var hi = r.pos;
    if !json::finish(r) { return -1, -1; }
    if pointer.len == 0 { return lo, hi; }
    if pointer[0] != '/' { return -1, -1; }
    var depth: i64 = 0;
    var start: i64 = 1;
    var name: u8[>..] = [];
    for end in 1..pointer.len + 1 {
        if end < pointer.len && pointer[end] != '/' { continue; }
        depth += 1; if depth > 64 { return -1, -1; }
        var has_tilde = false;
        for j in start..end {
            if pointer[j] == '~' { has_tilde = true; break; }
        }
        var a: i64 = -1;
        var b: i64 = -1;
        if !has_tilde {
            a, b = child(text[lo..hi], pointer[start..end]);
        } else {
            name.resize(0);
            var i = start;
            while i < end {
                if pointer[i] == '~' {
                    i += 1;
                    if i == end || pointer[i] < '0' || pointer[i] > '1' { return -1, -1; }
                    name.push(if pointer[i] == '1' { '/' } else { '~' });
                } else {
                    name.push(pointer[i]);
                }
                i += 1;
            }
            a, b = child(text[lo..hi], name);
        }
        if a < 0 { return -1, -1; }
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
    if !valid(value) { return false; }
    let a, b = resolve_pointer(text, path); if a < 0 { return false; }
    out.append(text[..a]); out.append(value); out.append(text[b..]); return true;
}

inline fn replace_patch(text: const u8[:], path: const u8[:], value: const u8[:], out: u8[>..]&) -> bool {
    return apply_patch(text, path, value, out);
}

inline fn test_patch(text: const u8[:], path: const u8[:], expected: const u8[:]) -> bool {
    var er = json::reader(expected);
    json::peek(er);
    let elo = er.pos;
    json::skip(er);
    let ehi = er.pos;
    if !json::finish(er) { return false; }
    let a, b = resolve_pointer(text, path);
    if a < 0 { return false; }
    return text[a..b] == expected[elo..ehi];
}

inline fn copy_patch(text: const u8[:], from_path: const u8[:], to_path: const u8[:], out: u8[>..]&) -> bool {
    let fa, fb = resolve_pointer(text, from_path);
    if fa < 0 { return false; }
    let ta, tb = resolve_pointer(text, to_path);
    if ta < 0 { return false; }
    out.append(text[..ta]);
    out.append(text[fa..fb]);
    out.append(text[tb..]);
    return true;
}

fn remove_patch(text: const u8[:], path: const u8[:], out: u8[>..]&) -> bool {
    if path.len == 0 || path[0] != '/' { return false; }
    var last_slash: i64 = 0;
    for i in 0..path.len {
        if path[i] == '/' { last_slash = i; }
    }
    let parent_path = path[0..last_slash];
    let plo, phi = resolve_pointer(text, parent_path);
    if plo < 0 { return false; }
    let a, b = resolve_pointer(text, path);
    if a < 0 { return false; }
    // Locate the full member/element span inside parent [plo..phi]
    var r = json::reader(text[plo..phi]);
    let kind = json::peek(r);
    if kind != '{' && kind != '[' { return false; }
    r.pos += 1;
    var idx: i64 = 0;
    var target_start: i64 = -1;
    var target_end: i64 = -1;
    var prev_comma: i64 = -1;
    var next_comma: i64 = -1;
    loop {
        let c = json::peek(r);
        if c == '}' || c == ']' || c == 0 { break; }
        let item_start = plo + r.pos;
        if kind == '{' {
            var buf: u8[>..] = [];
            let _ = json::read_string(r, buf);
            if json::peek(r) != ':' { return false; }
            r.pos += 1;
        }
        json::peek(r);
        let val_start = plo + r.pos;
        json::skip(r);
        let val_end = plo + r.pos;
        if val_start == a && val_end == b {
            target_start = item_start;
            target_end = val_end;
            if json::peek(r) == ',' { next_comma = plo + r.pos + 1; }
            break;
        }
        if json::peek(r) != ',' { break; }
        prev_comma = plo + r.pos;
        r.pos += 1;
        idx += 1;
    }
    if target_start < 0 { return false; }
    if next_comma >= 0 {
        out.append(text[..target_start]);
        out.append(text[next_comma..]);
    } else if prev_comma >= 0 {
        out.append(text[..prev_comma]);
        out.append(text[target_end..]);
    } else {
        out.append(text[..target_start]);
        out.append(text[target_end..]);
    }
    return true;
}
