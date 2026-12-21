namespace http_upload_core;
import std;

inline fn mix_checksum(acc: u64, part_crc: u64, part_len: i64) -> u64 {
    return (acc ^ part_crc ^ (part_len as u64)) * 1099511628211;
}
