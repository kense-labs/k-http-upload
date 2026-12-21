namespace http_upload;
import std;
import .internal.http_upload_core;

struct UploadState {
    total_size: i64  = 0,
    max_part:   i64  = 1024,
    uploaded:   i64  = 0,
    parts:      i64  = 0,
    digest:     u64  = 1469598103934665603,
    completed:  bool = false,
}

struct UploadResult {
    ok:        bool = false,
    rc:        i64  = 0,
    uploaded:  i64  = 0,
    remaining: i64  = 0,
    completed: bool = false,
}

inline fn new_upload(total_size: i64, max_part: i64) -> UploadState {
    return UploadState {
        total_size: total_size,
        max_part:   max_part,
        completed:  total_size == 0,
        ..
    };
}

inline fn upload_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_upload_config_or_completed"; }
    if rc == 2 { return "offset_continuity_mismatch"; }
    if rc == 3 { return "invalid_part_length"; }
    if rc == 4 { return "missing_part_checksum"; }
    return "unknown_upload_error";
}

inline fn upload_part(st: UploadState&, offset: i64, part_len: i64, checksum: u64) -> UploadResult {
    if st.total_size <= 0 || st.max_part <= 0 || st.completed {
        return UploadResult { ok: false, rc: 1, uploaded: st.uploaded, remaining: st.total_size - st.uploaded, completed: st.completed };
    }
    if offset != st.uploaded {
        return UploadResult { ok: false, rc: 2, uploaded: st.uploaded, remaining: st.total_size - st.uploaded, completed: st.completed };
    }
    if part_len <= 0 || part_len > st.max_part || st.uploaded + part_len > st.total_size {
        return UploadResult { ok: false, rc: 3, uploaded: st.uploaded, remaining: st.total_size - st.uploaded, completed: st.completed };
    }
    if checksum == 0 {
        return UploadResult { ok: false, rc: 4, uploaded: st.uploaded, remaining: st.total_size - st.uploaded, completed: st.completed };
    }
    st.uploaded += part_len;
    st.parts += 1;
    st.digest = http_upload_core::mix_checksum(st.digest, checksum, part_len);
    st.completed = st.uploaded == st.total_size;
    return UploadResult {
        ok:        true,
        rc:        0,
        uploaded:  st.uploaded,
        remaining: st.total_size - st.uploaded,
        completed: st.completed,
    };
}
