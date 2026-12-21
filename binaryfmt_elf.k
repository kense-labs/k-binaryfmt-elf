namespace binaryfmt_elf;
import std;
struct Info {
    table: i64 = 0, count: i64 = 0, index: i64 = 0, kind: i64 = 0, offset: i64 = 0, size: i64 = 0, symbol: i64 = 0,
}
inline fn elf_diagnostic(rc: i64) -> const u8[:] {
    let names = ["ok", "unsupported ELF header", "invalid section table", "invalid section range", "invalid name", "invalid symbol table", "section or symbol missing"];
    if rc < 0 || rc >= names.len { return "unknown"; } return names[rc];
}
inline fn fits(total: i64, off: i64, size: i64) -> bool {
    return off >= 0 && size >= 0 && off <= total && size <= total - off;
}
inline fn u16_le(b: const u8[:], pos: i64) -> i64 {
    if pos < 0 || pos > b.len - 2 { return -1; }
    return (b[pos] as i64) | ((b[pos + 1] as i64) << 8);
}
inline fn u32_le(b: const u8[:], pos: i64) -> i64 {
    if pos < 0 || pos > b.len - 4 { return -1; }
    return (b[pos] as i64) | ((b[pos + 1] as i64) << 8) | ((b[pos + 2] as i64) << 16) | ((b[pos + 3] as i64) << 24);
}
inline fn u64_le(b: const u8[:], pos: i64) -> i64 {
    if pos < 0 || pos > b.len - 8 || b[pos + 7] >= 128 { return -1; }
    return (b[pos] as i64) | ((b[pos + 1] as i64) << 8) | ((b[pos + 2] as i64) << 16) | ((b[pos + 3] as i64) << 24)
         | ((b[pos + 4] as i64) << 32) | ((b[pos + 5] as i64) << 40) | ((b[pos + 6] as i64) << 48) | ((b[pos + 7] as i64) << 56);
}
inline fn number(b: const u8[:], pos: i64, n: i64) -> i64 {
    if n == 2 { return u16_le(b, pos); }
    if n == 4 { return u32_le(b, pos); }
    if n == 8 { return u64_le(b, pos); } else { if n < 1 || n > 8 || !fits(b.len, pos, n) { return -1; } var v: i64 = 0; for j in n { v = (v << 8) | (b[pos + n - 1 - j] as i64); } return v; }
}
inline fn match_name(b: const u8[:], base: i64, length: i64, at: i64, want: const u8[:]) -> i64 {
    if !fits(b.len, base, length) || at < 0 || at >= length { return -1; }
    let slice = b[base + at..base + length];
    let wlen = want.len;
    var eq = true;
    for i in slice.len {
        let c = slice[i];
        if c == 0 { return if eq && i == wlen { 1 } else { 0 }; }
        if eq { if i >= wlen || c != want[i] { eq = false; } }
    }
    return -1;
}
fn read_sections(b: const u8[:], target: const u8[:], symbol: const u8[:], out: Info&) -> i64 {
    if b.len < 64 || b[0] != 127 || b[1] != 69 || b[2] != 76 || b[3] != 70 || b[4] != 2 || b[5] != 1 || b[6] != 1 || u16_le(b, 16) != 1 || u32_le(b, 20) != 1 || u16_le(b, 52) != 64 { return 1; }
    let base = u64_le(b, 40); let n = u16_le(b, 60); let names = u16_le(b, 62);
    if base < 64 || n == 0 || names <= 0 || names >= n || u16_le(b, 58) != 64 || !fits(b.len, base, n << 6) { return 2; }
    let strings = base + (names << 6);
    if u32_le(b, strings + 4) != 3 { return 2; }
    let start = u64_le(b, strings + 24); let len = u64_le(b, strings + 32);
    if !fits(b.len, start, len) { return 3; }
    var result = Info { table: base, count: n, .. };
    for i in n {
        let pos = base + (i << 6);
        let kind = u32_le(b, pos + 4); let offset = u64_le(b, pos + 24); let size = u64_le(b, pos + 32);
        if size < 0 || !fits(b.len, offset, if kind == 8 { 0 } else { size }) { return 3; }
        let same = match_name(b, start, len, u32_le(b, pos), target);
        if same < 0 { return 4; }
        if i > 0 && same == 1 && result.index == 0 { result.index = i; result.kind = kind; result.offset = offset; result.size = size; }
    }
    if result.index == 0 { return 6; }
    if symbol.len > 0 {
        for i in n {
            let pos = base + (i << 6); if u32_le(b, pos + 4) != 2 { continue; }
            let off = u64_le(b, pos + 24); let bytes = u64_le(b, pos + 32); let link = u32_le(b, pos + 40);
            if u64_le(b, pos + 56) != 24 || bytes % 24 != 0 || link >= n { return 5; }
            let strtab = base + (link << 6); if u32_le(b, strtab + 4) != 3 { return 5; }
            let s = u64_le(b, strtab + 24); let l = u64_le(b, strtab + 32);
            let cnt = bytes / 24;
            for j in cnt {
                let entry = off + j * 24; let found = match_name(b, s, l, u32_le(b, entry), symbol);
                if found < 0 { return 5; }
                if found == 1 && u16_le(b, entry + 6) == result.index { result.symbol = entry; }
            }
        }
        if result.symbol == 0 { return 6; }
    }
    out = result; return 0;
}
