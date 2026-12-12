import std;
import json_patch from "..";

fn main() {
    var out: u8[>..] = []; assert(json_patch::apply_patch("{\"中文\":[null]}", "/中文/0", "{\"x\":true}", out));
    assert(out[..] == "{\"中文\":[{\"x\":true}]}");
    assert(!json_patch::apply_patch("[]", "/0", "1", out));
    print("E2E OK");
}
