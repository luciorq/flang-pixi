#!/usr/bin/env python3
"""Find Mach-O weak-bind entries that dyld will corrupt (zig linker bug).

zig's Mach-O linker (0.17.0, 0.17.1, 0.18.0-dev master as of 2026-12-03)
writes the weak-bind table without BIND_OPCODE_SET_ADDEND_SLEB: every weak
bind gets addend 0. The slot itself is rebased to the right value
(symbol + addend), but at load dyld applies the weak bind and overwrites it
with symbol + the bind stream's running addend (the addend of an earlier
entry, often 0). A slot is corrupted exactly when the value the linker
stored differs from what dyld will write. docs/10 2026-12-03,
reproducer tests/macho-weak-addend/weak_addend.cpp.

Usage: check-macho-weak-addend.py [--objdump PATH] FILE...
       check-macho-weak-addend.py [--objdump PATH] --new-in-prefix PREFIX
         (build tripwire: every Mach-O file under PREFIX/bin and PREFIX/lib
          that no installed package in PREFIX/conda-meta owns, i.e. the files
          the running recipe produced; host dependencies are skipped)
Exit 1 if any file has a corrupted slot (prints a summary per file).
Needs llvm-objdump (Mach-O aware); reads files as data only.
"""
import argparse, json, os, re, shutil, struct, subprocess, sys

def run(od, args):
    return subprocess.run([od] + args, capture_output=True, text=True, check=True).stdout

def segments(od, path):
    """[(vmaddr, vmsize, fileoff, filesize)] from LC_SEGMENT_64."""
    segs, cur = [], None
    for line in run(od, ["--macho", "--private-headers", path]).splitlines():
        t = line.split()
        if not t:
            continue
        if t[0] == "cmd":
            cur = {} if t[1] == "LC_SEGMENT_64" else None
            if cur is not None:
                segs.append(cur)
        elif cur is not None and t[0] in ("vmaddr", "vmsize", "fileoff", "filesize") and len(t) > 1:
            cur[t[0]] = int(t[1], 0)
    return [(s["vmaddr"], s["vmsize"], s["fileoff"], s["filesize"]) for s in segs if "vmaddr" in s]

def stub_ranges(od, path):
    """[(start, end)] of __stubs/__stub_helper/__auth_stubs sections."""
    out = []
    for line in run(od, ["--macho", "--section-headers", path]).splitlines():
        t = line.split()
        if len(t) >= 4 and t[0].isdigit() and t[1] in ("__stubs", "__stub_helper", "__auth_stubs"):
            out.append((int(t[3], 16), int(t[3], 16) + int(t[2], 16)))
    return out

def symbols(od, path):
    """Exported symbols (weak binds target exported weak definitions; a
    bind to a symbol imported from a dylib stays unresolved here)."""
    addr = {}
    for line in run(od, ["--macho", "--exports-trie", path]).splitlines():
        m = re.match(r"^\s*0x([0-9a-fA-F]+)\s+(\S+)", line)
        if m:
            addr[m.group(2)] = int(m.group(1), 16)
    return addr

def check(od, path):
    out = run(od, ["--macho", "--weak-bind", path])
    binds = []
    for line in out.splitlines():
        t = line.split()
        # __got slots hold whole-symbol addresses (addend 0 is right and the
        # pre-bind value is irrelevant); only data pointers can carry addends.
        if len(t) >= 6 and t[3] == "pointer" and t[1] != "__got":
            binds.append((int(t[2], 16), int(t[4]), t[5]))
    if not binds:
        return 0, 0, []
    segs, syms, stubs = segments(od, path), symbols(od, path), stub_ranges(od, path)
    data = open(path, "rb").read()
    bad, unknown = [], 0
    for vaddr, addend, sym in binds:
        seg = next((s for s in segs if s[0] <= vaddr < s[0] + s[1]), None)
        if seg is None or sym not in syms:
            unknown += 1
            continue
        off = seg[2] + (vaddr - seg[0])
        if off + 8 > seg[2] + seg[3]:
            unknown += 1
            continue
        raw = struct.unpack_from("<Q", data, off)[0]
        # zig's old linker uses classic dyld info (no chained fixups): the
        # slot holds the full rebased 64-bit value. Compare all 64 bits —
        # libc++ on Apple arm64 sets bit 63 of RTTI name pointers
        # (non-unique type_info, addend -2**63), which is legitimate.
        expect = (syms[sym] + addend) & 0xFFFFFFFFFFFFFFFF
        # A pointer to a function's stub (zig stores these for weak function
        # definitions) is benign: after the bind it points at the definition,
        # the same function (measured on flang-23 23.1.5, 1000 slots).
        if any(a <= raw < b for a, b in stubs):
            continue
        if raw and raw != expect:
            delta = (raw - syms[sym]) & 0xFFFFFFFFFFFFFFFF
            delta = delta - (1 << 64) if delta >= 1 << 63 else delta
            bad.append((vaddr, sym, delta, addend))
    return len(binds), unknown, bad

def new_in_prefix(prefix):
    owned = set()
    meta = os.path.join(prefix, "conda-meta")
    for j in os.listdir(meta) if os.path.isdir(meta) else []:
        if j.endswith(".json"):
            try:
                owned.update(json.load(open(os.path.join(meta, j))).get("files", []))
            except (OSError, ValueError):
                pass
    out = []
    for sub in ("bin", "lib"):
        for root, _, names in os.walk(os.path.join(prefix, sub)):
            for n in names:
                f = os.path.join(root, n)
                if os.path.islink(f) or os.path.relpath(f, prefix) in owned:
                    continue
                with open(f, "rb") as fh:
                    magic = fh.read(4)
                if magic in (b"\xcf\xfa\xed\xfe", b"\xfe\xed\xfa\xcf"):  # 64-bit Mach-O
                    out.append(f)
    return sorted(out)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--objdump", default=shutil.which("llvm-objdump") or "llvm-objdump")
    ap.add_argument("--new-in-prefix")
    ap.add_argument("files", nargs="*")
    a = ap.parse_args()
    if a.new_in_prefix:
        a.files += new_in_prefix(a.new_in_prefix)
        if not a.files:
            sys.exit("no Mach-O files produced by this recipe under " + a.new_in_prefix)
    rc = 0
    for f in a.files:
        n, unknown, bad = check(a.objdump, f)
        print(f"{f}: weak binds {n}, unresolved {unknown}, CORRUPTED {len(bad)}")
        for vaddr, sym, delta, addend in bad[:10]:
            print(f"   0x{vaddr:x} -> {sym} + {delta}, dyld writes + {addend}")
        if bad:
            rc = 1
    sys.exit(rc)

if __name__ == "__main__":
    main()
