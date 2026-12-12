namespace binaryfmt_elf;
import std;
struct Info {
    table: i64 = 0, count: i64 = 0, index: i64 = 0, kind: i64 = 0, offset: i64 = 0, size: i64 = 0, symbol: i64 = 0,
}
fn elf_diagnostic(rc: i64) -> const u8[:] {
    let names = ["ok", "unsupported ELF header", "invalid section table", "invalid section range", "invalid name", "invalid symbol table", "section or symbol missing"];
    if rc < 0 || rc >= names.len { return "unknown"; } return names[rc];
}
fn fits(total: i64, off: i64, size: i64) -> bool {
    return off >= 0 && size >= 0 && off <= total && size <= total - off;
}
fn number(b: const u8[:], pos: i64, n: i64) -> i64 {
    if n < 1 || n > 8 || !fits(b.len, pos, n) || (n == 8 && b[pos + 7] >= 128) { return -1; }
    var v: i64 = 0; for j in n { v = v * 256 + b[pos + n - 1 - j]; } return v;
}
fn match_name(b: const u8[:], base: i64, length: i64, at: i64, want: const u8[:]) -> i64 {
    if !fits(b.len, base, length) || at < 0 || at >= length { return -1; }
    for i in length - at { if b[base + at + i] == 0 { return if b[base + at..base + at + i] == want { 1 } else { 0 }; } }
    return -1;
}
fn read_sections(b: const u8[:], target: const u8[:], symbol: const u8[:], out: Info&) -> i64 {
    if b.len < 64 || b[0] != 127 || b[1..4] != "ELF" || b[4] != 2 || b[5] != 1 || b[6] != 1 || number(b, 16, 2) != 1 || number(b, 20, 4) != 1 || number(b, 52, 2) != 64 { return 1; }
    let base = number(b, 40, 8); let n = number(b, 60, 2); let names = number(b, 62, 2);
    if base < 64 || n == 0 || names <= 0 || names >= n || number(b, 58, 2) != 64 || !fits(b.len, base, n * 64) { return 2; }
    let strings = base + names * 64;
    if number(b, strings + 4, 4) != 3 { return 2; }
    let start = number(b, strings + 24, 8); let len = number(b, strings + 32, 8);
    if !fits(b.len, start, len) { return 3; }
    var result = Info { table: base, count: n, .. };
    for i in n {
        let pos = base + i * 64;
        let kind = number(b, pos + 4, 4); let offset = number(b, pos + 24, 8); let size = number(b, pos + 32, 8);
        if size < 0 || !fits(b.len, offset, if kind == 8 { 0 } else { size }) { return 3; }
        let same = match_name(b, start, len, number(b, pos, 4), target);
        if same < 0 { return 4; }
        if i > 0 && same == 1 && result.index == 0 { result.index = i; result.kind = kind; result.offset = offset; result.size = size; }
    }
    if result.index == 0 { return 6; }
    if symbol.len > 0 {
        for i in n {
            let pos = base + i * 64; if number(b, pos + 4, 4) != 2 { continue; }
            let off = number(b, pos + 24, 8); let bytes = number(b, pos + 32, 8); let link = number(b, pos + 40, 4);
            if number(b, pos + 56, 8) != 24 || bytes % 24 != 0 || link >= n { return 5; }
            let strtab = base + link * 64; if number(b, strtab + 4, 4) != 3 { return 5; }
            let s = number(b, strtab + 24, 8); let l = number(b, strtab + 32, 8);
            for j in bytes / 24 {
                let entry = off + j * 24; let found = match_name(b, s, l, number(b, entry, 4), symbol);
                if found < 0 { return 5; }
                if found == 1 && number(b, entry + 6, 2) == result.index { result.symbol = entry; }
            }
        }
        if result.symbol == 0 { return 6; }
    }
    out = result; return 0;
}
