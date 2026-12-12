import std;
import json_patch from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let doc = "[0,1,2,3,4,5,6,7]";
    for i in 32 { let j = i % 16; let path = str("/", j); var out = str("=");
        let ok = json_patch::apply_patch(doc, path, if i < 16 { "9" } else { "[" }, out);
        var want = str("=", doc); if j < 8 { want[2 + 2 * j] = '9'; }
        law(i, i < 8, ok, if ok { out[..] == want[..] } else { out[..] == "=" }); }
}
