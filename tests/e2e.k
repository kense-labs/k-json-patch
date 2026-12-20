import std;
import json_patch from "..";

fn main() {
    var out: u8[>..] = []; assert(json_patch::apply_patch("{\"中文\":[null]}", "/中文/0", "{\"x\":true}", out));
    assert(out[..] == "{\"中文\":[{\"x\":true}]}");
    assert(!json_patch::apply_patch("[]", "/0", "1", out));
    var out2: u8[>..] = [];
    assert(json_patch::apply_patch("{\"a/b~c\":[0,null]}", "/a~1b~0c/1", "7", out2) && out2[..] == "{\"a/b~c\":[0,7]}");
    print("E2E OK");
}
