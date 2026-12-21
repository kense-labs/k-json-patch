import std;
import json_patch from "..";

fn main() {
    var out: u8[>..] = [];
    assert(json_patch::apply_patch("{\"中文\":[null]}", "/中文/0", "{\"x\":true}", out));
    assert(out[..] == "{\"中文\":[{\"x\":true}]}");
    assert(!json_patch::apply_patch("[]", "/0", "1", out));
    var out2: u8[>..] = [];
    assert(json_patch::apply_patch("{\"a/b~c\":[0,null]}", "/a~1b~0c/1", "7", out2) && out2[..] == "{\"a/b~c\":[0,7]}");

    // test_patch
    assert(json_patch::test_patch("{\"a\":1,\"b\":[2,3]}", "/b/1", "3"));
    assert(!json_patch::test_patch("{\"a\":1,\"b\":[2,3]}", "/b/1", "4"));

    // replace_patch & copy_patch
    var out3: u8[>..] = [];
    assert(json_patch::replace_patch("[1,2,3]", "/1", "9", out3) && out3[..] == "[1,9,3]");
    var out4: u8[>..] = [];
    assert(json_patch::copy_patch("{\"a\":42,\"b\":0}", "/a", "/b", out4) && out4[..] == "{\"a\":42,\"b\":42}");

    // remove_patch
    var out5: u8[>..] = [];
    assert(json_patch::remove_patch("[1,2,3]", "/1", out5) && out5[..] == "[1,3]");
    var out6: u8[>..] = [];
    assert(json_patch::remove_patch("{\"a\":1,\"b\":2}", "/a", out6) && out6[..] == "{\"b\":2}");
    var out7: u8[>..] = [];
    assert(json_patch::remove_patch("{\"a\":1,\"b\":2}", "/b", out7) && out7[..] == "{\"a\":1}");

    print("E2E OK");
}
