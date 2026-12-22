import std;
import json_patch from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let doc = "[0,1,2,3,4,5,6,7]";
    for i in 32 {
        let j = i % 16;
        let path = str("/", j);
        var out = str("=");
        let ok = json_patch::apply_patch(doc, path, if i < 16 { "9" } else { "[" }, out);
        var want = str("=", doc);
        if j < 8 { want[2 + 2 * j] = '9'; }
        law(i, i < 8, ok, if ok { out[..] == want[..] } else { out[..] == "=" });
    }
    var cp: u8[>..] = [];
    let ok_cp = json_patch::copy_patch("{\"a\":7,\"b\":0}", "/a", "/b", cp);
    law(32, true, ok_cp, cp[..] == "{\"a\":7,\"b\":7}" && json_patch::test_patch(cp, "/b", "7"));
    var rm: u8[>..] = [];
    let ok_rm = json_patch::remove_patch("[1,2,3]", "/1", rm);
    law(33, true, ok_rm, rm[..] == "[1,3]");

    let message = json_patch::patch_diagnostic("[0]", "/0", "[");
    law(34, true, message[..] == "invalid replacement at /0", message.len > 0);
}
