import std;
import http_upload from "..";

fn main() {
    // 01: upload 100 bytes in two parts
    var st = http_upload::new_upload(100, 64);
    let r1 = http_upload::upload_part(st, 0, 64, 0xabc1);
    assert(r1.ok && r1.uploaded == 64 && r1.remaining == 36 && !r1.completed);
    let r2 = http_upload::upload_part(st, 64, 36, 0xdef2);
    assert(r2.ok && r2.uploaded == 100 && r2.completed && st.parts == 2);

    // 02: diagnostics for bad offset, overshoot, missing checksum, already completed
    let e0 = http_upload::upload_part(st, 100, 1, 0x1);
    assert(!e0.ok && e0.rc == 1 && http_upload::upload_diagnostic(e0.rc) == "invalid_upload_config_or_completed");
    var st2 = http_upload::new_upload(100, 64);
    assert(http_upload::upload_part(st2, 0, 40, 0x11).ok);
    let e1 = http_upload::upload_part(st2, 20, 20, 0x22);
    assert(!e1.ok && e1.rc == 2 && http_upload::upload_diagnostic(e1.rc) == "offset_continuity_mismatch");
    let e2 = http_upload::upload_part(st2, 40, 65, 0x22);
    assert(!e2.ok && e2.rc == 3 && http_upload::upload_diagnostic(e2.rc) == "invalid_part_length");
    let e3 = http_upload::upload_part(st2, 40, 20, 0);
    assert(!e3.ok && e3.rc == 4 && http_upload::upload_diagnostic(e3.rc) == "missing_part_checksum");

    // 03: replay determinism
    var a = http_upload::new_upload(50, 50);
    var b = http_upload::new_upload(50, 50);
    assert(http_upload::upload_part(a, 0, 50, 0x999).ok && http_upload::upload_part(b, 0, 50, 0x999).ok);
    assert(a.digest == b.digest);
    // diagnostic coverage
    assert(http_upload::upload_diagnostic(0) == "ok");
    assert(http_upload::upload_diagnostic(1) == "invalid_upload_config_or_completed");
    assert(http_upload::upload_diagnostic(2) == "offset_continuity_mismatch");
    assert(http_upload::upload_diagnostic(3) == "invalid_part_length");
    assert(http_upload::upload_diagnostic(4) == "missing_part_checksum");
    assert(http_upload::upload_diagnostic(99) == "unknown_upload_error");
    assert(http_upload::upload_diagnostic(-1) == "unknown_upload_error");
    print("E2E OK");
}
