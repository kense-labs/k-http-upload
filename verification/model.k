import std;
import http_upload from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let offs = [0, 20, 40, 50];
    let lens = [0, 20, 60, 65];
    let crcs: u64[2] = [0, 0x1234];
    for oi in 4 {
        for li in 4 {
            for ci in 2 {
                var st = http_upload::new_upload(100, 60);
                assert(http_upload::upload_part(st, 0, 40, 0x1111).ok);
                let r = http_upload::upload_part(st, offs[oi], lens[li], crcs[ci]);
                let exp = offs[oi] == 40 && lens[li] > 0 && lens[li] <= 60 && (40 + lens[li] <= 100) && crcs[ci] != 0;
                let post = if exp {
                    r.rc == 0 && st.uploaded == 40 + lens[li] && st.completed == (st.uploaded == 100)
                } else {
                    r.rc != 0 && st.uploaded == 40 && !st.completed
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
