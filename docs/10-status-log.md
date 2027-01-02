# 10 — Status log

**Append-only.** Newest entry at the top. This is the first thing to read when
picking the project up in a new session, and the last thing to update before
putting it down.

Record: what you ran, on what, what happened. Failures are more valuable than
successes here — a recorded failure stops the next session from repeating it.

---

## Current state at a glance

*(rewritten 2026-11-12; dated lines added on top since, newest first, last
2027-01-02. The table and the 2026-12-04 paragraph below are the
conda-forge-zig generation's record; the 23.1.1 tables are in the entries
2026-09-18 → 2026-10-11)*

Platforms ordered by value to [r-zig-pixi](11-r-zig-integration.md), not ease.
Every subdir ships, linux-64 included: r-zig-pixi uses flang-zig on its
five platforms (linux-64 since 2026-10-03) and adds win-arm64 in its
release 11.

**2027-01-02:** flang-rt-zig `_10` / llvm-openmp `_10` published on six
subdirs (decision 6a, CI run 53205378621, commit 38acdc2); lld-zig `_4` /
flang-zig `_6` / wasm `_1` unchanged.

**2027-01-01:** flang-rt-zig 9 on osx-64 and osx-arm64 records the build
machine's SDK path (debug info of `libclang_rt.osx.a`); code unaffected.
Fixed in flang-rt-zig `_10`.

**2026-12-30:** release 9 published (decision 1a, CI run 52624041776,
commit 950c8e4): lld-zig `_4` / flang-zig `_6` / flang-rt-zig `_9` /
llvm-openmp `_9` on six subdirs and flang-zig-wasm32/64 `_1` on linux-64.
One Zig shim on every platform from core (decision 5a); flang-rt-zig 9
ships compiler-rt builtins on macOS. lld `_3` / flang `_5` / flang-rt and
llvm-openmp `_8` join retain.

**2026-12-24:** main f5eb420 holds core v0.6.0 vendored and the llvm-zig
CI cache (decision 4a); the first six-target run on main (51598846408)
fills the cache. Core v0.6.1 (metadata only) re-vendored on branch
chore/core-v0.6.1.

**2026-12-21:** flang-rt-zig `_8` / llvm-openmp `_8` on six subdirs are
published (CI run 50710698161, commit 0b4b9c8): the macOS runtime has no
C++ static destructors (dlclose crash with zig's Mach-O linker, docs/12
§8). `_7` (2026-12-20, omp.h `match` guard) is retained for r-zig build
19. `test.yml` green on six runners. zig-toolchain-core v0.6.0 is
vendored on branch chore/core-v0.6.0; CI caches llvm-zig on branch
feat/llvm-cache (decision 4a, docs/08 "llvm-zig cache").

**2026-12-18:** flang-rt-zig `_6` / llvm-openmp `_6` on six subdirs are
published (CI run 50186966776, commit 3b62029, entry 2026-12-18): libomp
shares a process with another OpenMP runtime. lld-zig `_3` / flang-zig
`_5` and the wasm compilers `_0` are unchanged; flang-rt-zig `_5` /
llvm-openmp `_5` join retain.

**2026-12-17:** lld-zig `_3` / flang-zig `_5` / flang-rt-zig `_5` /
llvm-openmp `_5` on six subdirs plus the WebAssembly compilers
flang-zig-wasm32 / flang-zig-wasm64 `_0` (linux-64) are the published
release (commit 0a35a50, CI run 49848253776, entry 2026-12-17): linux
builds without ASLR, no .pyc. The `_3` set stays (retain); the `_4` set
was pruned the same day (decision 40a).

**2026-12-16:** flang-zig `_4` / flang-rt-zig `_4` / llvm-openmp `_4`
with lld-zig `_2` (main 19ed516, CI run 49560880108) are the published
release (entry 2026-12-16): libomp without host-library probes, no lld-zig
on macOS, core v0.3.1 canonicalizer. The `_3` set stays (retain).

**2026-12-13:** lld-zig `_2` / flang-zig `_3` / flang-rt-zig `_3` /
llvm-openmp `_3` (commit 4302f08, byte-identical across hosts) are the
published release (entry 2026-12-13); linux-aarch64 was also reproduced
natively in the omicron VM, so all six subdirs have a cross-host byte
check. The 2026-12-07 set was deleted on 2026-12-14; only the
builds r-zig 15–17 pin are retained.

**2026-12-07:** the release below is superseded by lld-zig `_1` / flang-zig
`_2` / flang-rt-zig `_2` / llvm-openmp `_2`, built with **upstream zig 0.17.1**
(ziglang.org) on all six subdirs and published (entry 2026-12-07); the
older builds stay on universe as `retain` entries. The table is kept as the
record of the conda-forge-zig generation.

| LLVM **23.1.5**, conda-forge zig **0.17.0** | linux-64 | osx-arm64 | osx-64 | win-64 | linux-aarch64 | win-arm64 |
|---|---|---|---|---|---|---|
| build host / mode | gamma, native | omicron, native | omicron, Rosetta | kappa, native | gamma, cross | kappa, cross |
| 1 · llvm-zig `_0` (build-only, never published) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| 1.5 · lld-zig `_0` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| 2 · flang-zig `_1` (macOS fold fix 2026-12-04; pins `lld-zig ==23.1.5 *_0`) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| 3 · flang-rt-zig `_1` (requires `llvm-openmp ==23.1.5 zig_*`) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| 3 · llvm-openmp `zig_*_1` (libomp, an output of the flang-rt-zig recipe) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| recipe tests (hello, modules, OpenMP incl. `omp_many_args`) | ✅ | ✅ | ✅ | ✅ | cross: skipped | cross: skipped |
| `test.yml` (smoke incl. `fold.f90`, OpenMP with the `zig_*` libomp, ABI probe on unix; run 47381573839) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| published to prefix.dev `universe` (2026-11-12; flang-zig `_1` 2026-12-04) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |

✅ pass · ❌ fail · ⬜ not attempted

**Where things stood (2026-12-04; superseded by the dated lines above).** The third aligned release, LLVM
23.1.5, is published on all six subdirs: lld-zig 0, **flang-zig 1** (the
macOS fold fix, 2026-12-04 entry), flang-rt-zig 1, llvm-openmp 1
(`release` in `scripts/build-alignment.json`; `check-build-alignment.py`
OK). Retained beside it (`retain` in the same file): the 23.1.5 set
r-zig-pixi's published builds pin (lld 0 / flang 0 / flang-rt 1 /
llvm-openmp 1). No 23.1.1 file is left on universe: 6/7/11 was pruned
2026-12-04, 5/6/10 went in r-zig's universe trim 2026-12-05 together with
its r-zig-toolchain consumers (prune now: keep 6, retained 24, delete 0). `test.yml` run 47381573839 against universe is green on
all six runners. flang-rt-zig requires the channel's `llvm-openmp
==23.1.5 zig_*`, a dependency that strict channel priority filters, so
**consumers list universe before conda-forge**; universe has no base or
override channel on prefix.dev since 2026-11-12 (the base relation ranked
conda-forge above universe). Tools: rattler-build 0.80, pixi 0.84.2,
`prefix-dev/setup-pixi` v0.11.3. r-zig-pixi's release 11 (its PR #48)
switches to this release.

## Next actions, in order

*(rewritten 2026-12-17, decision 39a; the restart map is `RESTART_PROMPT.md`)*

0. ~~Publish flang-rt-zig 10 / llvm-openmp 10~~ done 2027-01-02 (decision
   6a, entry 2027-01-02). `test.yml` run
   53249479384 green on six runners. Left: merge PR 6.
1. ~~Retain clean-up~~ done 2027-01-01 (decision 5a): 54 files pruned,
   entry 2027-01-01 (later). flang-rt-zig 9 / llvm-openmp 9 are in
   `retain` since 2027-01-02 (r-zig-pixi's build 21 locks the release-9
   set).
2. ~~Merged remote branches~~ done: origin has only `main` (checked
   2026-12-24).
3. **Next toolchain step (decision 25a):** LLVM stays 23.1.5 until the
   next zig bump; that bump is one wave on all six subdirs with the byte
   gate (CI vs one independent host build). Open choice for that wave:
   keep `setarch -R` (decision 30a) or take zig-toolchain-core v0.3.3's
   `address_space` (option 30b, not taken).
4. ~~Native validation of the published release~~ done: `test.yml`
   against universe, run 50106334726, the `_5` set green on six runners
   (2026-12-17). The weekly schedule (Mondays 06:17Z) keeps it running.
5. ~~osx-arm64 parity vs CRAN's experimental flang 23~~ done
   2026-12-25 (entry 2026-12-25 (later)): CRAN's 23.1.1 and ours agree
   on output, modules, objects and runtime API; both lacked macOS
   compiler-rt builtins (complex division link), fixed in flang-rt-zig 9.
6. ~~Hygiene~~ done 2026-12-24 (branch `chore/hygiene`):
   `docs/11-r-integration.md` deleted (old duplicate of
   `docs/11-r-zig-integration.md`, in no index); `test.yml`'s OpenMP step
   already names the channel's llvm-openmp; `stage-release.sh` takes the
   macOS and Windows channels from `STAGE_OSX_SRC` / `STAGE_WIN_SRC`
   (defaults unchanged, empty skips). `docs/12` drafts stay unfiled by
   decision (user 2026-12-21: no upstream report, docs/12 §8 included).
7. **osx-64 llvm-zig is near the 6-hour job limit** (macos-26-intel,
   3h15m-5h17m, cancelled at 6h twice). CI caches llvm-zig, keyed on its
   inputs (decision 4a, docs/08 "llvm-zig cache"). A change of
   the stage action or the vendored core makes every key new, so each such
   merge needs one six-target dispatch on `main`; the one for e1bfe0d is
   run 53073460451 (2026-12-31).
8. ~~Shims on core (decisions 45a, 46a, 5a)~~ done: published as release 9
   and merged (e1bfe0d, 2026-12-30); `test.yml` against universe green on
   six runners with the release-9 builds (run 52747139684). The
   flang-rt/omp `_6` set (12 files) is pruned (decision 3a), from delta's
   local channel too (decision 4a of 2026-12-31).
9. **zig-toolchain-core v0.7.0** (tagged 2027-01-01, merge commit
   05574bd) adds M-23, `-fno-cxx-modules` on C++ compiles for macOS
   (Apple's SDK 27 math.h leaves DBL_MAX undeclared under C++20). Vendor it
   or a later tag at the next full rebuild, not for build 10 (a new core
   rebuilds every package). Our shim takes only `query_words` from core, so
   check our own macOS C++ compiles before a runner moves to SDK 27.

## 2027-01-02 — flang-rt-zig 10 / llvm-openmp 10 published (decision 6a)

**CI:** run 53205378621 at 38acdc2, publish off, all jobs green (five
native targets, cross win-arm64, smoke on six runners, wasm).

**Byte gates, all identical to CI's files:** linux-64 = omega, osx-64 =
iota, osx-arm64 = omicron (three host builds of the same tree, 2027-01-01
21:48-22:01Z). First release with both macOS architectures gated. The
run's other 20 packages (llvm-zig 4, lld-zig 4, flang-zig 6, wasm 1) equal
main's run 53073460451, so release 9's published files.

**Content against `_9`:** only the two copies of `libclang_rt.osx.a` on
osx-64 and osx-arm64 differ; every other installed file on six subdirs is
identical. No package has an SDK path or a runner's home path, and the
macOS archives have no debug info.

**Published:** 12 files uploaded from gamma (flang-rt-zig and llvm-openmp,
six subdirs); each answers 303 and downloads back identical; llvm-zig is
absent (404 on six). delta's local channel has the same 12.

| subdir | flang-rt-zig 10 | llvm-openmp 10 |
|---|---|---|
| linux-64 | ccc80259040b7951 | 56afb0d9597d9313 |
| linux-aarch64 | 2ba76a73a6bdcb5d | a5e7086535975975 |
| osx-64 | 20fd71f382cbd0b3 | e2518a7094e86450 |
| osx-arm64 | cd19369a1f525804 | 86e892b35e8fdf4a |
| win-64 | cb3fff630167e4c4 | 514e3009fdbe22b0 |
| win-arm64 | 25162e367bbb6a2b | 5ac17ade107b74f7 |

`scripts/build-alignment.json`: release 10 / 10, `next_release` empty,
flang-rt-zig 9 / llvm-openmp 9 join `retain` (r-zig build 21 pins them).

**Tested from universe:** `test.yml` run 53249479384 (at 38acdc2), green on
six runners; each installed the `_10` pair.

**Next:** merge PR 6.

## 2027-01-01 (later) — 54 unpinned files pruned (decision 5a)

Checked again in universe's repodata just before the delete: published
r-zig-compilers 18 / 19 / 20 pin flang-zig `*_5` and flang-rt-zig `*_5` /
`*_7` / `*_8`, flang-zig 5 pins lld-zig `*_3`, and llvm-openmp is required
by version only. Nothing outside the deleted set pinned a deleted file;
r-zig-pixi agreed (2026-12-31).

`retain` trimmed to lld-zig 3 / flang-zig 5 / flang-rt-zig and llvm-openmp
5, 7, 8. `prune-universe.py`: keep 24 / retained 48 / delete 54, then
`--apply`. Deleted on all six subdirs: lld-zig 0, 2; flang-zig 0, 1, 3;
flang-rt-zig 1, 3; llvm-openmp 1, 3. The 54 files answer 404, the 72 kept
ones still resolve, and `check-build-alignment.py` is OK. Delta's local
channel dropped the same 54 files (`exclude.tsv`, tag gone-2027-01-01).

Also removed (decision 7a): the merged worktrees `flang-pixi-hygiene` and
`flang-pixi-shim` with their local branches, and omega's `~/rz/flang-wasm`
(5.7 GB).

## 2027-01-01 — flang-rt-zig 9's macOS builtins record the build machine's SDK; fixed in build 10

**Found in a review of release 9:** iota's osx-64 flang-rt-zig 9
(f6fc6b50...) and CI's published one (55c1e90d...) are not identical. The
2026-12-30 entry listed only the llvm-openmp match for osx-64. The
difference is `libclang_rt.osx.a` alone: 140 of its 167 objects carry DWARF
with the SDK path, `/Applications/Xcode_26.6.app/.../MacOSX26.5.sdk` in
CI's and `/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk` in iota's.
`__text` is identical in every object, so programs are not affected. The
published osx-arm64 flang-rt-zig 9 holds CI's path too; none of the other
24 files of release 9 has one. The linux byte gates cannot see this.

**Cause:** compiler-rt's `darwin_add_builtin_libraries`
(`CompilerRTDarwinUtils.cmake`) empties `CMAKE_C_FLAGS`, so build.sh's
`-g0` never reached the builtins and zig cc emits DWARF by default.
`-mcpu=baseline`, the prefix maps and hidden visibility were not lost (the
shim and compiler-rt set them).

**Fix (flang-rt-zig 10 / llvm-openmp 10, branch
`chore/after-release-9`):** on osx, `-g0` goes into
`CMAKE_C_FLAGS_RELEASE` and `CMAKE_ASM_FLAGS_RELEASE`, which compiler-rt
keeps. A build-time check fails if `libclang_rt.osx.a` contains
`__debug_info` or an SDK path. It caught the first version of the fix, which
had the C variable only: `floatundidf.S`, `floatundisf.S` and
`floatundixf.S` still had debug info.

**Tested (iota, native osx-64, 06:24-06:48Z, release 9's llvm-zig 4 /
lld-zig 4 / flang-zig 6):** two builds, compiler-rt against the default SDK
and against MacOSX15.4.sdk. Payloads identical in both packages, all recipe
tests pass. Against the published `_9`: only the two copies of
`libclang_rt.osx.a` differ (643,032 to 140,704 bytes, `__text` identical);
llvm-openmp's payload is identical. flang-rt-zig 10 fc4282ac..., llvm-openmp
10 5cec46d9... (uncommitted tree with this recipe; osx-64), added to delta's
local channel. osx-arm64 is not built yet.

**osx-arm64 (CI run 53153225570 at dbc799d, failed):** the build-time check
stopped flang-rt-zig 10 on osx-arm64: `__debug_info` in `libclang_rt.osx.a`.
arm64 adds one C++ builtin, `aarch64/emupac.cpp`; compiler-rt empties
`CMAKE_CXX_FLAGS` as well, and osx-64 has no C++ builtin, so iota could not
show it. `-g0` now goes into `CMAKE_CXX_FLAGS_RELEASE` too (checked with zig
0.17.1 on that one file: debug info without it, none with it). The recipe
file changes, so the host builds of build 10 at dbc799d no longer count.

**Before publishing:** one CI run; linux-64 equal to omega, osx-64 equal to
iota and osx-arm64 equal to omicron (docs/14 asks for one macOS comparison
per release; this defect needs both architectures).

## 2026-12-30 — release 9 published (decision 1a)

**CI:** run 52624041776 at 950c8e4 (attempt 2, all jobs green: five
native targets, cross win-arm64, smoke on six runners). Attempt 1 failed
two jobs. osx-64 llvm-zig: the artifact upload failed with ENOTFOUND
(transient). win-64: the llvm-zig cache check reported "canonicalize changed
the cached" file, because Git for Windows' `sha256sum` writes
`<hash> *<name>` and the check's awk matched `$2` against the bare name. The
canonicalized file equalled the cached one (891fdf8c...). The win-64 cache
entry was deleted and the failed jobs rerun (win-64 rebuilt llvm-zig, same
891fdf8c...). The awk fix is commit 1bde51c (strip a leading `*`); it changes
only the cache check, not a package, and run 52624041776 predates it.

**Byte gates:**

| set | reference | result |
|---|---|---|
| linux-64 flang-rt-zig 9 / llvm-openmp 9 | omega rebuild at git archive 950c8e4 (2026-12-29, all tests pass) | 955cb0c5... / 38d534cb... identical |
| linux-64 lld 4 / flang 6 / llvm-zig 4 / wasm32 1 / wasm64 1 | omega cold chain (entry 2026-12-25) | d4ac1630 / 881d41c2 / a4fd97b5 / 4e264c09 / a25f01f7 identical |
| linux-aarch64 llvm-zig 4 / lld 4 / flang 6 / flang-rt 9 / llvm-openmp 9 | omicron linux-arm VM chain from git archive 950c8e4 (2026-12-29, CF-RESULT=0) | 479b4147 / 217b0e44 / 45d9ba41 / 2ca20f7d / 3a8af7b2 identical |
| osx-64 llvm-openmp 9 | iota native build (entry 2026-12-25 (evening)) | fed84159 identical |
| osx-64 flang-rt-zig 9 | iota native build (same) | **not identical**: f6fc6b50 on iota, 55c1e90d from CI (added 2027-01-01, see that entry) |

omega came back with 52 of 104 CPUs online (0-51); the rebuild ran on
those.

**Published (gamma):** 26 files (lld-zig, flang-zig, flang-rt-zig,
llvm-openmp on six subdirs; flang-zig-wasm32/64 on linux-64; each file's
`info/index.json` checked: subdir, 23.1.5, build numbers 4/6/9/9/1), with
`pixi run rattler-build -v upload prefix --channel universe --skip-existing
upload/*/*.conda` (rattler-build 0.81.0). Set kept in
`/data/gamma/luciorq/workspaces/temp/flang-pixi-shim/ci-51774362417-a1.8scD/r9/upload/`.

**Verified:** every file answers HEAD 303 and downloads byte-identical to
the CI artifact; llvm-zig absent from all six repodata files;
`check-build-alignment.py`: OK (lld _4, flang _6, flang-rt/llvm-openmp _9 on
all six). `prune-universe.py` dry run: delete (12), the flang-rt-zig /
llvm-openmp `_6` set, outside retain since before this release.
r-zig-pixi checked universe's repodata: no published r-zig* pins `_6`
(r-zig-compilers 18 pins flang-rt-zig `*_5`, 19 `*_7`; build 20 will pin
`*_8`; llvm-openmp only `>=23.1.5`). User decision 3a: pruned with
`prune-universe.py --apply` (batchDeletePackageVariants true; the files
answer 404; a second dry run lists delete (0)).

**Config:** `scripts/build-alignment.json`: `release` = lld 4 / flang 6 /
flang-rt 9 / llvm-openmp 9 / wasm32 1 / wasm64 1; `next_release` emptied;
`retain` 23.1.5 gains lld 3, flang 5, flang-rt 8, llvm-openmp 8.

## 2026-12-25 (evening) — CI run of feat/zig-shim-core; osx-64 builtins fixed (Mac Catalyst off)

User: decision 1a (publish release 9 once CI is green and linux-64
equals omega). Run 51774362417 on 61cf59b, six targets:
- Attempt 1: llvm-zig missed the cache (new key: core src/ is an input)
  and built on five targets (win-arm64 comes later, from win-64's); lld,
  flang-zig green except osx-64 flang-zig, "The hosted runner lost
  communication with the server" after 46 min, no log kept. Re-run of the
  failed jobs (attempt 2): osx-64 flang-zig green.
- **llvm-zig / lld-zig / flang-zig vs main's run 51598846408, all five
  built targets: pkg payload identical in all 15 packages** (only
  info/index.json and info/recipe/* differ). This is the `rebuild_llvm`
  check of next action 7 as well: llvm-zig rebuilt from scratch on five
  runners and matched.
- linux-64 llvm-zig 4 a4fd97b5…, lld-zig 4 d4ac1630…, flang-zig 6
  881d41c2… **equal omega's references** (entry 2026-12-25).
- linux-64 flang-rt-zig 9 64b6ed53…, llvm-openmp 9 7ecb326f… do NOT equal
  omega's 36235ecf… / 03c35a7f…. Payload: flang-rt-zig 9 = main's 8 plus
  `etc/conda/test-files/flang-rt-zig/1/complex_div.f90`, llvm-openmp 9 =
  8, as on omega; CI's info/recipe equals commit 61cf59b (the .bat/.ps1
  files with the CRLF .gitattributes asks for). So the difference is
  info/ only: omega's rebuild at 04:18Z took the recipe dir before a later
  comment edit. The fix below changes info/recipe/build.sh again, so the
  gate for these two needs an omega rebuild at the final commit anyway.
- **osx-64 flang-rt-zig failed** (attempt 2, 20:59Z): `error: unable to
  parse target query 'x86_64-apple-macos10.7': UnknownOperatingSystem` on
  the first builtin. compiler-rt's `COMPILER_RT_ENABLE_MACCATALYST`
  (default: a compiler probe, `COMPILER_RT_HAS_DARWIN_TARGET_VARIANT_FLAG`)
  adds `-target <arch>-apple-macos10.7 -darwin-target-variant
  <arch>-apple-ios13.1-macabi` to every macOS builtin; the probe came out
  on for osx-64 and off for osx-arm64 (the run's arm64 libclang_rt.osx.a:
  276 objects, one LC_BUILD_VERSION each, platform macos). Fix: build.sh
  sets `COMPILER_RT_ENABLE_MACCATALYST=OFF` on osx (a no-op on arm64).
  Catalyst apps do not link flang's runtime.
- iota, osx-64 native, mac-stage.sh with the run's osx-64 llvm-zig 4 /
  lld 4 / flang-zig 6, 21:30-21:42Z: built, recipe tests pass,
  `complex_div: OK 0.7000 -0.1000`; libclang_rt.osx.a x86_64, 167
  objects, platform macos minos 11.0, defines ___divdc3 / ___divsc3 /
  ___muldc3. Against main's flang-rt-zig 8 (osx-64) the payload adds only
  the two libclang_rt.osx.a copies and complex_div.f90; llvm-openmp's
  payload is identical. iota sha256 (reference, not a gate): flang-rt-zig
  9 f6fc6b50…, llvm-openmp 9 fed84159….
- CI artifacts and comparisons on gamma:
  `/data/gamma/luciorq/workspaces/temp/flang-pixi-shim/ci-51774362417-a1.8scD/`
  (cmp-main-vs-branch.txt, iota/).

## 2026-12-25 (later) — osx-arm64 parity vs CRAN's flang 23.1.1; macOS compiler-rt builtins fixed

**Parity (Next actions 5, never done before).** CRAN's experimental flang
for arm64 macOS is now 23.1.1 (`flang-23.1.1-darwin22.6.0.tar.xz` from
mac.r-project.org/tools, sha256 d622136b9c0c2030986cc786edd673ae5a52acdd25e5123d12c9edca5f84016d).
Run on omicron (macOS 26.4, SDK 26.4) in ~/rz/flang-parity with
`tests/cran-parity/parity.sh`, against the published flang-zig 5 /
flang-rt-zig 8 (zig_305a1c2). CRAN's tarball expects /opt/R/flang-23:
its bin/flang-23 is a launcher that execs the real driver by absolute
path and adds `-fintrinsic-modules-path <root>/lib/clang/23/finclude/flang/<arch>-<os>`
(the same fix as our flang.cfg: the driver's own triple carries the
host's macOS version), and its dylibs name /opt/R/flang-23/lib; the
script calls the real driver with that flag and
DYLD_FALLBACK_LIBRARY_PATH (with DYLD_LIBRARY_PATH, CRAN's libc++ went in
front of the system one and our flang-23 aborted with std::bad_cast: a
test-setup effect, ours loads libSystem only).
- Smoke programs (hello, fold, modules) and a numeric kernel (matmul,
  intrinsics, complex arithmetic, Bessel, gamma/erf, norm2, list-directed
  output of denormals, -0 and huge) at -O0, -O2 and -O3: identical output
  from both compilers at each level.
- ABI probe (tests/abi, C half by zig cc): passes with both.
- Module files: `mod_a.mod` is byte-identical (`!mod$ v1 sum:8a8b458ba7a37e52`);
  a module compiled by either compiler is used by a program compiled by
  the other, all four pairs run and agree. The intrinsic modules
  (iso_fortran_env, iso_c_binding, ieee_arithmetic, __fortran_builtins,
  __fortran_type_info, omp_lib) are byte-identical.
- Objects across runtimes: an object from either compiler linked by the
  other's driver and runtime gives the same output (4/4 for two
  programs).
- Runtime archive: the same `_Fortran*` entry points; CRAN's
  libflang_rt.runtime.a also exports ~16,700 C++ library symbols that
  ours keeps hidden (docs/16 §3d). Objects minos 11.0 (CRAN: one at 13.0).
  CRAN also ships libflang_rt.runtime.0.dylib, which its driver prefers.
- **Both fail the same link:** a program with a run-time complex
  division (`(1d0,2d0)/a`) stops with `___divdc3` undefined, with CRAN's
  flang and with ours. Apple's arm64 libSystem has no ___divdc3 /
  ___divsc3; clang-family drivers link `<resource dir>/lib/darwin/libclang_rt.osx.a`
  for it, and neither distribution ships one. R packages are not
  affected (R links shared objects with the C compiler: Apple clang on
  CRAN, zig cc with its own compiler_rt in r-zig-pixi), only links done
  by the flang driver itself. Consistent with r-zig's just-works run the
  same night (omicron, 152 R packages with flang-zig 5 / flang-rt-zig 8):
  151 built and load, the one failure is V8 (no v8.h), and no build log
  has ___divdc3, ___muldc3, an undefined symbol or a flang error.

**Fix, flang-rt-zig 9 (macOS).** flang-rt-zig's build already relocated
compiler-rt's Darwin builtins into the resource dir (2026-09 block in
build.sh), but there were none to relocate: the CI log says "OSX
supported builtin arches:" (empty) and "Not generating lipo target for
clang_rt.osx because no input libraries exist". compiler-rt's
`darwin_test_archs` for the builtins compiles a test with `-v` and treats
any output matching CMake's flag-failure patterns as a failure; zig's cc1
line (`-triple arm64-apple-macosx11.0.0-unknown` and later words with
"option") matches `unknown .*option`, so arm64 was dropped (reproduced
on gamma with zig 0.17.1). build.sh now sets, on osx only,
`DARWIN_osx_BUILTIN_ARCHS=<arm64|x86_64>` (darwin_test_archs keeps a set
value), `DARWIN_osx_SKIP_CC_KEXT=ON`, `CMAKE_LIPO=<llvm-zig's llvm-lipo>`,
and on osx-arm64 `COMPILER_RT_HAS_AARCH64_SME=OFF`: the Apple SME ABI
routines (arm_apple_sme_abi.s, for SME streaming-mode code, which flang
does not emit) are assembled with `-march=armv8a+sme`, which zig cc reads
as a CPU name ("unknown CPU: 'armv8a'", omicron try 2). A check after the
relocation fails the build when libclang_rt.osx.a is missing.
- omicron, osx-arm64, mac-stage.sh with main's CI llvm-zig 3 / lld 3 /
  flang 5 (lld_build set to 3 in that test tree only), 2026-12-25
  04:08-04:13Z: built; libclang_rt.osx.a is a one-arch (arm64) fat
  archive of 276 objects, all minos 11.0, defining ___divdc3, ___divsc3,
  ___muldc3; libflang_rt.runtime.a unchanged in size (7,958,872 bytes).
  The flang driver links it with no flag (checked first with a stand-in
  archive): `(1+2i)/(1+3i)` = (0.7,-0.1).
- New test `complex_div.f90` (tests/, so CI's smoke runs it on six
  subdirs; and flang-rt-zig's recipe test on every native build): passed
  in the omicron build's recipe test. It passes with the published
  packages on linux-64 too (gamma, pixi exec). Until flang-rt-zig 9 is
  published, test.yml's weekly run against universe will fail it on
  osx-arm64: merge this branch with the release.
- osx-64 builds the same block with x86_64 (not run locally: iota was
  busy); CI is its first build.
- linux-64 rebuilt on omega with this tree (flang-rt-zig only, 04:18-04:22Z,
  same channel as the 5a chain): against main's CI build the payload is
  identical except the new test file `etc/conda/test-files/flang-rt-zig/1/complex_div.f90`;
  llvm-openmp's payload is identical; the recipe test ran complex_div
  (OK). New release-gate references for this tree: flang-rt-zig 9
  36235ecf477f1bd3fecc235526b73ba67a48c1f9e497fefe0fccbd739df11029,
  llvm-openmp 9 03c35a7f8c7898df9e918b85f512da0e3833c9826d0cd033fc7c183019489e28
  (they replace the 5a entry's 7504540a… / e8d79d16…; the other five
  packages' sha256s there stand: their recipes did not change).

## 2026-12-25 — decision 5a implemented (branch feat/zig-shim-core): one Zig shim from core

User away (2026-12-24: "implement everything in your backlog ... ready to
publish when I am back"), so 5a is built now, on its own branch, as the
next release (lld-zig 4 / flang-zig 6 / flang-rt-zig 9 / llvm-openmp 9 /
flang-zig-wasm32/64 1, llvm-zig 4 build-only; `next_release` in
scripts/build-alignment.json). It can ship alone or wait for the zig bump.
- `zig-shim.zig` (byte-identical in the four recipe dirs) is now the shim
  on every platform: cc, c++, ar, ranlib, libtool and (Windows) rc. Built
  by `build.sh` / `build.bat` with the upstream zig and the vendored core
  (`--dep ztc -Mroot=zig-shim.zig -Mztc=<core>/src/root.zig`), copied
  once per tool into `$SRC_DIR/zig-shims` (unix) or next to zig.exe
  (Windows); the paths CMake sees are the old ones. The bash heredoc
  shims are gone. Core's `src/` reaches the build as a recipe `path:`
  source (`zig-toolchain-core/src`, not shipped), and the llvm-zig cache
  key now hashes `vendor/zig-toolchain-core/src/` too.
- From core: `query_words.isQuery` and `query_words.target`. A query
  (`-dumpversion`, `-dumpmachine`, `-v`, `-###`, `-print-*`, no input) is
  not a link (no `-Wl,--strip-debug`, `-Wl,-S` or `-s`: ZT-176), and the
  shim's own target loses the glibc floor on it (M-21). CMake passes its
  own floored `--target` on linux (CMAKE_*_COMPILER_TARGET), which the
  shim leaves alone, as before.
- Everything else as the earlier shims did it, in their word order (unix
  order on linux/macOS, the Windows shim's on Windows): `-fno-sanitize=
  undefined`, `-mcpu=baseline`, the three `-ffile-prefix-map`s
  (`ZIG_SHIM_PKG` names the `/usr/src/<pkg>` side on unix, as the
  heredocs hard-coded it; Windows keeps `PKG_NAME`), the macOS darwin
  target rewrite, `-target-sdk-version` (`ZIG_SHIM_SDK_VERSION`, set from
  MACOSX_DEPLOYMENT_TARGET by build.sh, as the heredoc baked it), the
  ld64-dylib hand-off, the Windows `-s` / `-object-file-name`, and the
  `--exclude-libs` drop (not on Windows, where the old shim passed it).
  ar gets `D` and ranlib `-D` on Windows too now (llvm-ar's default
  there already; unix unchanged).
- Argv check (gamma, zig 0.17.1, a fake zig that prints its words): the
  old shims (main's build.sh heredoc for each of the four recipes, main's
  `zig-shim.zig`) against the new one, 92 calls per unix platform and 86
  per Windows platform. Linux and macOS: identical except the 16 query
  calls. Windows: identical except the queries (no `-s`), ar/ranlib's
  `D`, and the darwin rewrite (never reached on Windows). Repeated
  natively on delta's win2025 VM (2026-12-25 01:13-01:18Z, golden after):
  the shim builds with build.bat's exact `--dep ztc` line, the same 25 of
  86 calls differ for the same reasons, and beside the real zig a
  compile, `zig-ar qc`, `zig-ranlib`, a link and a run work (the child's
  exit code 3 comes back; `-dumpmachine` exit 0).
- **linux-64 cold chain on omega** (2026-12-25 00:38-02:41Z, rb-stage,
  CPUs 48-103 beside libs' and just-works' builds, tree = this branch's
  working copy; recipe files checked equal to the branch afterwards):
  llvm-zig 39 min, lld 7, flang 27, flang-rt 10, wasm 40. Each package
  against main's CI build (run 51598846408, f5eb420) member by member:
  the payload (`pkg-*.tar.zst`) is identical in all seven (llvm-zig 6636
  members, flang-zig 450, flang-rt-zig 66, llvm-openmp 6, lld-zig 6,
  wasm32/64 4 each); only `info/index.json` and the `info/recipe/` copies
  differ. So on linux-64 the shim change moves no byte of the payload.
  omega's files (the release gate's independent build; kept in
  omega:~/flang-pixi-scratch/shim5a/src/channel/linux-64 until the
  release): lld-zig 4 d4ac1630…, flang-zig 6 881d41c2…, flang-rt-zig 9
  7504540a…, llvm-openmp 9 e8d79d16…, flang-zig-wasm32 1 4e264c09…,
  flang-zig-wasm64 1 a25f01f7…, llvm-zig 4 a4fd97b5….
  The commit only adds docs on top of that tree, so CI's linux-64 build
  of the pushed branch must give these same sha256s.
- Real zig on the queries (x86_64): with the floor and the strip flag,
  `-dumpmachine` / `-print-target-triple` print
  `x86_64-unknown-linux-gnu.2.17` and exit 1; without, the triple without
  `.2.17` and exit 0. Paths (`-print-file-name=`, `-print-resource-dir`)
  are the same either way.

## 2026-12-24 (later) — decision 5a: one Zig shim on every platform, at the next zig bump

User chose 5a for the shims-on-core question (options in the entry
2026-12-21 (later)). At the next zig bump `zig-shim.zig` becomes the shim
on linux, macOS and Windows: compiled into `$SRC_DIR` / `%SRC_DIR%` by each
`build.sh` / `build.bat`, with its target and query/link classification
taken from the vendored core (`ztc.query_words`), so query-only calls lose
the glibc floor and `-Wl,--strip-debug` (ZT-176). The bash heredoc shims go
away. Nothing new ships: the packages carry the shim source in
`info/recipe` only, as win-64 flang-zig _5 does today. Not a separate
toolchain package (5b) and not libs' `zig-toolchain` (5c). Release gate
unchanged: CI linux-64 equals an omega cold build.

## 2026-12-24 — zig-toolchain-core v0.6.1 re-vendored (branch chore/core-v0.6.1)

Core released v0.6.1 (user 2026-12-24). Tag object 0b07b02, commit
9fa9c69705125c02ae9ef7ea01f2a8fa6e083a42, good signature (RSA
A375CE22...6C607A). Against v0.6.0 it changes only `build.zig.zon`
(`.version` "0.0.0" -> "0.6.1") and a README paragraph ("No code or API
change"); `git diff v0.6.0 v0.6.1 -- tools src` is empty.
- `vendor/zig-toolchain-core/` replaced with `git archive v0.6.1`; the
  diff is those two files. Tree hash e9c07b0485e71a4a2dae9a6bac28ce0a
  bdca601a075630547fe529a705c6e0c (gamma, zig 0.17.1, the tag's
  `tools/tree-hash.zig`); libs-zig-pixi has no v0.6.1 record yet, so CI's
  `vendor` job is the second computation.
- No package changes: the canonicalizer and the Mach-O check are the same
  bytes, and the llvm-zig cache key (which hashes
  `tools/canonicalize-conda/` only) stays the same.
- Main before this: f5eb420 (merges c7dd055 core v0.6.0, f5eb420
  llvm-zig cache); all feature branches and worktrees removed; run
  51598846408 (six targets, main) is filling the llvm-zig cache.

## 2026-12-21 (later) — llvm-zig cached in CI (decision 4a, branch feat/llvm-cache); shims on core waiting

**Decision 4a (user 2026-12-21):** reuse llvm-zig between CI runs through
the actions cache. Branch `feat/llvm-cache` (from `chore/core-v0.6.0`,
which it needs for the vendored canonicalizer path):
- `.github/actions/stage/action.yml`: input `cache` (none | use |
  rebuild, llvm-zig only); steps key, restore, use-from-cache, result,
  save. Key and behaviour in docs/08 "llvm-zig cache".
- `build.yml`: dispatch input `rebuild_llvm`; the `llvm` jobs and the
  win-arm64 cross llvm-zig step pass `cache`.
- setup-pixi `cache-write` only on `main` (stage action, census): the
  repository cache held 12.3 GB on 2026-12-21 (65 entries, a ~2.8 GB pixi
  set per ref), over the 10 GB cap, and LRU eviction would take llvm-zig.

Evidence before any CI run:
- llvm-zig reproduces across runs: linux-64 `zig_203c1ce_3` is
  51e96184... in CI 49848253776 (2026-12-17 release gate) and in CI
  50710698161 (build 8, 2026-12-21).
- The vendored canonicalizer leaves that 720 MB file byte-identical, so a
  cached package passes the canonicalize step unchanged (which the result
  step checks).
- The key, use-from-cache and result steps were run locally from the
  action file (gamma, a stand-in package): miss saves the package, its
  sha256 and the key; hit restores it; rebuild with equal bytes reports
  MATCHES; rebuild with other bytes warns DIFFERS and keeps the entry; a
  corrupted entry fails with the `gh cache delete` remedy. The key was the
  same in all five runs.
- actionlint: no new findings (the four it reports were there before:
  three runner labels it does not know, one shellcheck note in publish).
- On GitHub (branch feat/llvm-cache ef699a4, `targets=linux-aarch64`,
  user decision 6a, 2026-12-22): run 50923380462 missed
  (`Cache not found`), built llvm-zig in 77 min and saved
  `llvm-zig-linux-aarch64-native-1797379200-375657cfd436ad7b03f1d55d`
  (650 MB). Run 50946156530 hit: sha256 OK, canonicalize left it
  unchanged, llvm job 6 min 36 s. Both runs green, and their five
  packages are byte-identical: llvm-zig 3 6b578554..., lld-zig 3
  0a0b9d34..., flang-zig 5 7478dfe7..., flang-rt-zig 8 6c51a98d...,
  llvm-openmp 8 9f0fb373... (not compared with the published `_8`: this
  branch changes info/recipe, so whole-file hashes differ anyway).
  Not yet run: Windows bash (win-64, the win-arm64 cross step).

**Shims on core (Next actions 8): waiting (user 2026-12-21).** The user
asked whether design A puts a compiled shim into the packages. It does
not, and neither does today's Windows shim: `build.bat` compiles
`zig-shim.zig` into `%SRC_DIR%` and `build.sh` writes the bash shims into
`$SRC_DIR/zig-shims`; only recipe files travel, as source, in
`info/recipe` (checked: the published win-64 `flang-zig _5` holds
`info/recipe/zig-shim.zig` and no shim executable). Under A, `build.sh`
would compile it the same way. Options recorded for the decision:
- A at the next zig bump: one Zig shim compiled at build time on every
  platform, nothing shipped.
- A toolchain package in this repo (the shim plus the CMake toolchain
  bits) on all six subdirs, built before llvm-zig: tested once and
  versioned, but a new package to gate and publish per subdir, a stage 0
  in CI, and a shim change still rebuilds all four packages.
- libs-zig-pixi's `zig-toolchain` for both projects: today a linux-64,
  cross-only toolchain for static libraries (its own rules: `-g0`, the
  setjmp shim, strip, `/zig-libs` prefixes). Flang builds natively on five
  runners and needs its own rules (`-mcpu=baseline`, the ld64 dylib
  redirect, prefix maps), so libs would build it on all six subdirs and
  carry flang's rules, and each project's releases would wait on the
  other's. Core already shares the rules as source.

## 2026-12-21 — zig-toolchain-core v0.6.0 vendored, recipe comments, clean-up, `test.yml` on 7/8 (branch chore/core-v0.6.0)

**User decisions (2026-12-21):** README to builds 7/8 (1a, on main);
stale recipe comments fixed now (2b); delete everything not needed any
more (3a); retain clean-up waits until r-zig-pixi publishes and cleans its
own packages; reuse llvm-zig in CI (design below, choice pending);
re-vendor core now (46a), with the comments; no upstream report.

**Core v0.6.0 vendored (decisions 45a, 46a):**
- `vendor/zig-toolchain-core/` is `git archive v0.6.0` (tag object
  30ec9f4, commit 502383693c1e11bc6581a2304bd8d92a0a8b6570; good signature,
  RSA A375CE22…6C607A). 56 files, `.gitattributes` (`* -text`) included;
  `.gitignore` un-ignores `vendor/**` (the fixture `in.conda`).
- Tree hash 4e8141e8964a548b4754d753fd2e9a8cb1fe2d4b64f9c64d1be8554d9bb493e3
  (the tag's `tools/tree-hash.zig`, zig 0.17.1, gamma). The same method
  gives v0.5.0's recorded ded01b15…7fec; libs-zig-pixi records the same
  hash for the same commit. Record: `vendor/zig-toolchain-core.txt`.
- CI: new `build.yml` job `vendor` (sha-pinned zig 0.17.1 linux tarball,
  `scripts/check-vendor.sh`) fails on any tree difference. Local check OK.
- The build now runs the vendored tools: `rb-stage.sh`, `rb-stage.bat`
  and the stage action call `vendor/zig-toolchain-core/tools/
  canonicalize-conda/canonicalize-conda.py` and `.../check-macho-
  relocatable/check-macho-relocatable.py`; the copies in `scripts/` are
  removed. Both were already byte copies of v0.6.0's (the canonicalizer is
  unchanged since v0.3.1), so no package changes. Check: the vendored
  canonicalizer leaves the published llvm-openmp-23.1.5-zig_89e26e6_8.conda
  byte-identical (9788162b…).
- Not done yet: the shims do not call core (Next actions 8; design below).

**Recipe comments (2b):** the ten "next release, not yet released" lines
(llvm-zig 2/3, lld-zig 2/3, flang-zig 3/4/5, flang-rt-zig 3/4/5) now say
when each build was published (or built, for llvm-zig, which is never
uploaded) and that the `_4` set was pruned. Comments travel in
`info/recipe`, so the next build of each package carries them; payloads
do not change.

**`test.yml` against universe (run 50899312172, main 6e421c2):** green on
all six native runners with flang-rt-zig 8 / llvm-openmp 8, lld-zig 3,
flang-zig 5 (the README's "last green" moves to 2026-12-21).

**Clean-up (3a):** scratch build trees deleted, chain scripts and logs
kept: omicron `~/rz/flang-dtors`, `~/rz/flang-tw` and the
conda-forge-zig-era `~/flang-pixi-rbout` (7.4 GB, 2026-10-10); iota
`~/rz/flang-dtors-x64`; omega `~/rz/flang-dtors8`, `~/rz/flang-omp6`,
`~/rz/flang-omph`, `~/rz/flang-wasm` (its `pcache`/`rcache` stay: every
omega chain script uses them). gamma `flang-pixi-repro/`: 24 GB to 900 KB
(package copies, extracted trees, the consumer-test env, the staged
Ubuntu arm64 image and zig tarballs removed; checksum lists, publish
sets, verify logs and repro sources kept).

**Design: reuse llvm-zig in CI (Next actions 7; user chose A, decision 4a, entry 2026-12-21 (later)).** llvm-zig is the same
bytes in every run that does not change its inputs (checked on every
release since 2026-12-13), and osx-64 spends 3-5 h, twice over the 6 h
limit, rebuilding it.
- A, content-keyed cache: the llvm job computes a key from everything that
  reaches llvm-zig's bytes (packages/llvm-zig/recipe/**, pixi.lock,
  rb-stage.sh, the stage action, the vendored canonicalizer,
  `source_date_epoch`, the target) and restores the `.conda` from
  `actions/cache` on a hit, skipping the build; a miss builds and saves.
  All six targets fit (about 3.5 GB of the 10 GB repository cache); an
  entry unused for 7 days is evicted and rebuilt. A `rebuild_llvm`
  dispatch input forces a fresh build. The job summary records hit or
  miss and the sha256.
- B, explicit reuse: a dispatch input `llvm_from_run=<run id>` makes the
  llvm job download that run's `channel-<target>` artifact (90-day
  retention) and check a key file stored with it; a mismatch fails the
  job. Manual, and the reused run id goes into docs/10.
- C, both: A by default, B as an override.
- The byte gate is unchanged: omega's chain builds linux-64 from the same
  commit, and any change to llvm-zig's inputs changes the key.

**Design: shims on core (Next actions 8).** core's `query_words` is Zig,
so a bash shim cannot call it directly.
- A, one Zig shim on every platform: `zig-shim.zig` (today the Windows
  multi-call shim, byte-identical in the four recipes) takes over the unix
  heredoc's logic (exclude-libs drop, darwin target rewrite, the ld64
  dylib redirect, prefix maps, `--strip-debug` / `-S` / SDK version) and
  imports the vendored core for the query target and `isQuery`. build.sh
  compiles it with the build's zig, as build.bat already does. Gate: every
  package's payload must equal the release-8 set, since compile and link
  lines do not change.
- B, keep the bash shims and add a small core-backed helper that the shim
  calls for every compiler invocation: a smaller change, but one extra
  process per call (LLVM makes thousands) and logic in two languages.
- C, wait for the next zig bump (46a's original timing); the vendored core
  stays as it is.
- Any shim change goes into `info/recipe`, so it ships with the next
  release of each package.

## 2026-12-20 — release PUBLISHED: flang-rt-zig 8 / llvm-openmp 8, macOS runtime without static destructors (commit 0b4b9c8, CI run 50710698161; published 2026-12-21)

**Finding (just-works, r-zig build 19 osx-arm64 first tier, 865/902 ok):**
CRAN tweedie (Fortran 90, flang-rt-zig 7 static in tweedie.so) installs,
loads and computes; `dyn.load(so); dyn.unload(so)` then R's exit dies
with SIGSEGV (rc 139). linux-64 is fine. Not caused by build 7: every
flang-rt build has the same static initializer.

**Root cause (omicron, 2026-12-20; docs/12 §8 second effect):**
- macOS crash report: `exit` → `__cxa_finalize_ranges` → call into an
  unmapped address whose offset (0x4e6f8) is
  `Fortran::runtime::Lock::~Lock()`, registered by
  `__GLOBAL__sub_I_external_unit.cpp` with
  `__cxa_atexit(dtor, lock, &__dso_handle)`.
- tweedie.so: `___dso_handle` = `__mh_dylib_header` = 0xc4780 in
  `(__DATA,__data)`, set by zig's Mach-O linker (flang-rt only references
  the symbol). dlclose does not match the entries to the image, dyld
  unmaps it, exit calls the stale entry.
- Plain C repro with upstream zig 0.17.1 (`~/rz/flang-tw/dso`, run2.sh):
  the `__cxa_atexit(..., &__dso_handle)` handler is skipped at dlclose and
  exit segfaults; an `atexit()` handler from the same dylib runs at
  dlclose (Apple's atexit uses dladdr).
- r-zig's stress unloads every package (stress.R 1236-1261); in the
  902-row osx-arm64 tier tweedie is the only exit crash (C++ images from
  zig stayed mapped after dlclose in the repro).

**Change:**
- build.sh: `-fno-c++-static-destructors` added to CXXFLAGS on osx-*; the
  runtime's static objects are process-lifetime locks.
  `CloseAllExternalUnits` (plain atexit) unchanged.
- libomp keeps its static destructors (`-fc++-static-destructors` in
  OMP_CXXFLAGS, after the global flags; libomp.dylib is linked by
  ld64.lld, whose `___dso_handle` is right). Checked with zig 0.17.1: the
  negative flag removes the object's `___cxa_atexit` reference, the later
  positive flag restores it.
- Tripwire (osx): `nm -mA libflang_rt.runtime.a` has no undefined
  `___cxa_atexit`.
- flang-rt-zig 8 / llvm-openmp 8 (`next_release`); lld-zig 3 / flang-zig 5
  unchanged; source_date_epoch stays 1797379200. linux and Windows
  flags unchanged, so their flang-rt and libomp payloads should equal 7's
  (only the build number differs).
- Coordination: r-zig-pixi-ed agrees (no core Darwin rule until a C++ case
  crashes; the zig linker facts stay with the user, no drafts) and will
  test tweedie and cartogramR on 8 through delta's mirror.

**Gate:**
- Local osx-arm64 build (omicron, heavy lock 15:24-15:29Z): `git archive`
  of af24034 (a `git stash create` snapshot of this branch's working tree,
  tree 4db44d59; the user commits), flang-rt-zig only, seeded with CI
  50554064240's osx-arm64 llvm-zig 3 / lld-zig 3 / flang-zig 5 in both
  `channel/` and the rattler-build output dir (only the output dir is
  exempt from `--exclude-newer`; seeding `channel/` alone fails the solve
  because the seeds carry exactly the epoch). CF-RESULT=0 in 5 min; all
  tripwires OK, including the new one. flang-rt-zig 8 be71073e…,
  llvm-openmp 8 cd08ab44….
- dlopen/dlclose/exit test (`~/rz/flang-dtors/test.sh`): a Fortran dylib
  with formatted I/O, linked by upstream zig 0.17.1 against each runtime.
  Runtime 7: 4 `___cxa_atexit` references, image unmapped, exit SIGSEGV
  (rc 139) with or without the I/O call. Runtime 8: 0 references, rc 0
  both ways.
- llvm-openmp 8 payload identical to CI's llvm-openmp 7 (osx-arm64).
- Scratch channel for r-zig's tweedie / cartogramR / mixed (flang-rt 7 +
  llvm-openmp 8) test: omicron `~/rz/flang-dtors/scratch-chan`. Not on
  delta's mirror: build 19's packages take `llvm-openmp >=23.1.5 zig_*`,
  so an `_8` there would reach fresh build-19 solves untested
  (r-zig-pixi-ed).
- r-zig-pixi-ed on omicron (15:35-15:51Z, build 19 tree with only the two
  osx-arm64 lock entries swapped to the scratch files, --frozen): tweedie
  built on runtime 8 has 0 `___cxa_atexit` refs; dyn.load/dyn.unload +
  exit rc 0 3/3, library + dtweedie + unloadNamespace rc 0 2/2 (runtime 7
  baseline: rc 139 2/2); cartogramR stress ok. Mixed case (fresh build-19
  consumer: llvm-openmp 8 + flang-rt 7): -fopenmp SHLIB with Rinternals.h
  before omp.h runs 4 threads, data.table 4 threads ok, tweedie ok.
- Placement: `_8` stays off delta's mirror and ships with r-zig build 20
  (pins ==8) after CI builds all six subdirs (osx-64 untested so far);
  recorded in r-zig's DECISIONS/HANDOVER.
- Windows is unaffected (just-works, build 19 first tier on delta's
  win2025 VM, 17:00Z: 849/897 ok, 0 unexpected, no Fortran failure):
  tweedie's dyn.unload is clean. tweedie fails under `make -j12`
  (`Semantic errors in findAccelStart.f90`) and installs on the serial
  retry; that is module build order in the package's Makevars, not flang.
- osx-64 local gate on iota (native Intel Mac, like CI's macos-26-intel;
  same snapshot af24034, seeded with CI 50554064240's osx-64 llvm-zig 3 /
  lld 3 / flang 5; 20:46-20:58Z): rb-stage green with all tripwires;
  flang-rt-zig 8 d3ee4e68…, llvm-openmp 8 d94b0cee…; llvm-openmp 7 vs 8
  payload identical. dlopen/dlclose/exit test (upstream zig 0.17.1
  x86_64-macos): runtime 7 (4 `___cxa_atexit` refs) rc 139 with and
  without a Fortran call; runtime 8 (0 refs) rc 0 both. Same result as
  osx-arm64. Local files only, not on delta's mirror.
- **Gated 2026-12-21 (user: decision 2a, commit 0b4b9c8):**
  - omega chain of `git archive 0b4b9c8` (sha256 3a2e7aec…,
    ~/rz/flang-dtors8; llvm-zig 3 / lld-zig 3 / flang-zig 5 seeded from
    CI-identical files, only flang-rt-zig built): CF-RESULT=0, runtime,
    libomp and omp.h tripwires OK. flang-rt-zig 8 6b67bca5…, llvm-openmp
    8 9788162b….
  - CI `build.yml` run 50710698161 (six targets, publish off): all jobs
    green, publish job skipped. linux-64 flang-rt-zig 8 / llvm-openmp 8
    byte-identical to omega. The 20 unchanged files (lld-zig 3,
    flang-zig 5, llvm-zig 3, the wasm pair) are identical to CI run
    50554064240's (= the published files). Tripwires: runtime OK on six
    (the new no-`__cxa_atexit` line on osx-64 and osx-arm64), libomp OK
    on six, omp.h OK on six.
  - Payload 7 vs 8 (CI, all six subdirs): llvm-openmp identical
    everywhere; flang-rt-zig identical on linux-64, linux-aarch64,
    win-64, win-arm64; on osx-64 and osx-arm64 only
    `lib/libflang_rt.runtime.a` and its `lib/clang/23/lib/darwin/` copy
    differ, the intended change.
  - CI's macOS payloads equal the locally tested ones (omicron
    osx-arm64, iota osx-64); only `info/recipe/recipe.yaml` differs
    (recipe comments edited after snapshot af24034). r-zig's tweedie,
    cartogramR and mixed-case results therefore apply to the CI bytes.
  - Artifacts on gamma: `omp8-release/ci-50710698161/` (ci.sha256,
    publish-set.txt + .sha256: the 12 `_8` files).
- **Published 2026-12-21 (user: decision 3b, "publish everything now").**
  The 12 files of the publish set (CI run 50710698161, no rebuild)
  uploaded to prefix.dev universe with `rattler-build upload prefix
  --skip-existing`; each answers HEAD 303 and downloads back identical to
  publish-set.sha256 (`omp8-release/ci-50710698161/prefix-verify.txt`).
  flang-rt-zig 7 / llvm-openmp 7 join retain: r-zig build 19 pins the
  `_7` pair and publishes next, so prune-universe.py must keep them. Published before r-zig build 20 instead
  of with it: Linux and Windows payloads equal 7, the macOS change only
  removes the dlclose/exit crash.

## 2026-12-19 — release PUBLISHED: flang-rt-zig 7 / llvm-openmp 7 (commit b382554, CI run 50554064240; decision 48a, published 2026-12-20)

**Finding (r-zig-pixi, CRAN compat rerun on linux-64):** omp.h's two
`#pragma omp begin declare variant match(device={kind(host|nohost)})`
blocks (omp.h:545-552, inside `#if _OPENMP >= 201811`) are macro-expanded
under -fopenmp. R's Rinternals.h:996 has `#define match Rf_match` (unless
R_NO_REMAP), so a C file including R's headers before omp.h fails with
"expected 'match', 'adjust_args', or 'append_args' clause". 1 of 900 CRAN
packages (cartogramR). Upstream LLVM main still has the unguarded blocks;
conda-forge's llvm-openmp ships the same header. No upstream report
(decision 49b).

**Checked on gamma (zig 0.17.1, the omp.h of our published `_6`):** the
failure reproduces for x86_64-linux-gnu.2.17, aarch64-macos and
x86_64-windows-gnu; push_macro/#undef/pop_macro around the two blocks
compiles on all three, `match` works again after the header, and the
header still compiles without -fopenmp. Of R's remaps only `match`
collides with a word in those pragmas.

**Change:**
- `0003-openmp-omp-h-guard-match-macro.patch` on `omp.h.var`.
- Tripwire in build.sh and build.bat: `omp_h_match.c` (the remap, then
  `#include <omp.h>`) compiles with `${ZIG_CC} -fopenmp` against the
  installed header; compile only, so the cross builds run it too.
- flang-rt-zig 7 / llvm-openmp 7 (`next_release`); lld-zig 3 / flang-zig 5
  unchanged; `source_date_epoch` stays 1797379200, so CI's rebuilt lld-zig
  3 / flang-zig 5 must equal the published files.
- llvm-openmp `about.description` mentions the header fix.

**Gate:**
- omega chain of `git archive b382554` (sha256 0014d3e4…, ~/rz/flang-omph):
  CF-RESULT=0 in 36 min (cached inputs); libomp and omp.h tripwires OK.
  flang-rt-zig 7 6243d416…, llvm-openmp 7 e4720e16…; lld-zig 3, flang-zig
  5 and llvm-zig 3 identical to the published files.
- The built omp.h with R's real headers (gamma, zig 0.17.1,
  x86_64-linux-gnu.2.17): `#include <R.h>`, `<Rinternals.h>`, `<omp.h>`,
  an `omp parallel` region and a `match()` call compile with -fopenmp
  (rc 0); the published `_6` header fails the same file (rc 1).
- CI `build.yml` run 50554064240 (six targets): all jobs green
  (2026-12-19T23:31Z to 2026-12-20T09:22Z; osx-64 llvm-zig 2h59m), publish
  job skipped. linux-64 flang-rt-zig 7 / llvm-openmp 7 / lld-zig 3 /
  flang-zig 5 / llvm-zig 3 byte-identical to the omega chain. omp.h and
  libomp tripwires OK on all six (cross win-arm64 included); every
  built omp.h has the push/pop guard. lld-zig 3, flang-zig 5 and
  flang-zig-wasm32/64 0 on all six subdirs byte-identical to the files
  published on prefix.dev (repodata sha256). Artifacts on gamma:
  `flang-pixi-repro/omp7-release/ci-50554064240/` (ci.sha256).
- Mirror, other five subdirs (2026-12-20T09:28Z): the CI's flang-rt-zig 7
  / llvm-openmp 7 for linux-aarch64, osx-64, osx-arm64, win-64 and
  win-arm64 added (`rz-push.sh add flang`); all 12 build-7 files
  downloaded back over HTTP with file and repodata sha256 equal to CI
  (`mirror-verify.txt`); r-zig-pixi-ed told the names and sha256.
  r-zig b19int relocked on all 12 `_7` files (lock 5c4d0a47) for its
  stress run; libs-zig-pixi has no dependency on either package.
- Downstream (r-zig-pixi-ed, 2026-12-20): r-zig build 19 on the `_7`
  pair (lock 5c4d0a47, pin commit 084fbac): full R builds with 0
  unexpected failures on omega linux-64 (11 ok), omicron osx-arm64 and
  osx-64 (11 ok each), delta win-64 (14 ok); cartogramR, the `match`
  case, builds everywhere. r-zig build 19 packages (six subdirs + wasm,
  ref 084fbac) are on delta's mirror pinned to `_7`; release order:
  these 12 `_7` files go to prefix.dev before r-zig's CI publish. Full
  order: libs publish, flang `_7` upload (the CI files on the mirror, no
  rebuild; r-zig's lock pins their sha256), `rz-push.sh sync`, r-zig lock
  check, r-zig PR.
  Publish set: `omp7-release/ci-50554064240/publish-set.txt` (+ .sha256).
- Retain evidence for the publish (universe repodata, 2026-12-20): no
  published package pins flang-rt-zig / llvm-openmp `_6`. r-zig 18 pins
  `flang-rt-zig *_5` (already retained) and takes `llvm-openmp >=23.1.5
  zig_*` unpinned. llvm-openmp 6 and 7 payloads differ only in `omp.h` on
  all six subdirs (libomp byte-identical), so r-zig 18 with openmp 7 gets
  the same runtime. blast 2.17.0 on universe (`llvm-openmp >=23.1.1`,
  unpinned) also moves to 7, safe for the same reason (r-zig-pixi-ed
  confirmed independently). Proposal: retain unchanged (6 not added).
- **Local channel (user away, mandate 2026-12-19):** omega's linux-64
  flang-rt-zig 7 / llvm-openmp 7 added to delta's universe mirror
  (`rz-push.sh add flang`), downloaded back identical; r-zig-pixi-ed told
  the file names. prefix.dev publish waits for the user.
- **Published 2026-12-20 (user: decision 1a).** The 12 files of the
  publish set (CI run 50554064240, no rebuild) uploaded to prefix.dev
  universe at 23:56-23:57Z with `rattler-build upload prefix
  --skip-existing`; each answers HEAD 303 and downloads back identical to
  publish-set.sha256 (`omp7-release/ci-50554064240/prefix-verify.txt`).
  Retain unchanged. libs' build-19 set is independent (no libs recipe
  depends on llvm-openmp or flang-rt-zig), so the flang upload did not
  wait for it.
- Consumer test through the mirror (gamma, pixi 0.87.0, empty
  RATTLER_CACHE_DIR and PIXI_CACHE_DIR, which the shared cache's sharded
  prefix.dev index would otherwise shadow; channels mirror then
  conda-forge, linux-64, with r-base): the lock names flang-rt-zig /
  llvm-openmp zig_89e26e6_7, flang-zig _5, lld-zig _3; R headers + the
  installed omp.h + `match()` compile with -fopenmp; `flang -fopenmp`
  with `use omp_lib` runs 4 threads on the env's libomp.so.

## 2026-12-18 — release PUBLISHED: flang-rt-zig 6 / llvm-openmp 6 (commit 3b62029, CI run 50186966776; decision 43a)

**What:** the libomp-coexistence release prepared in the 2026-12-17 entry
(patch 0002: library registration is an early return; macOS link with
`-Wl,-unexported_symbol,__Z*`). 12 files, two packages on six subdirs.
lld-zig 3 / flang-zig 5 / flang-zig-wasm32/64 0 are not re-uploaded.

**Gate:**
- CI run 50186966776: green on attempt 2. Attempt 1 lost osx-64 llvm-zig
  to the 6-hour job limit (no log); attempt 2 took 4h57m (Next actions 7).
- libomp tripwires OK on linux-64, linux-aarch64, osx-64, osx-arm64:
  no `__Z` exports and no weak exports on macOS, no UND
  `shm_open`/`shm_unlink` on Linux.
- Byte gate: CI's linux-64 flang-rt-zig 6 (e97da7ff…) and llvm-openmp 6
  (c16c68f3…) are identical to omega's chain of `git archive 3b62029`;
  CI's lld-zig 3, flang-zig 5, llvm-zig 3 and the wasm pair are identical
  to the published files (source_date_epoch 1797379200 kept).
- Two OpenMP runtimes in one process (r-zig-pixi's runtime-capabilities
  session, with r-zig-slim build 18):
  - linux-64 (omega, python ctypes beside conda-forge's libomp): `_5`
    aborts with OMP Error #15 in both orders, `_6` exits 0 in both.
    r-zig's build-19 wheel beside MKL's libiomp5: 3/3 in each order with
    `_6`; R-first aborts with `_5`.
  - win-64 (`zig_2c0d875_6`, sha256 1cfd1aa9…): MKL and conda-forge
    libomp 23.1.7, both orders, 20/20.
  - win-arm64 (`zig_6573887_6`, sha256 fe85d1c5…): conda-forge libomp
    23.1.7, both orders, 10/10 (no MKL build exists there).
  - macOS: tripwires only, no two-runtime run.

**Publish:** uploaded from gamma
(`pixi run rattler-build -v upload prefix --channel universe
--skip-existing`), finished 2026-12-18T18:58:58Z; all 12 answer HEAD 303
and download back byte-identical (12/12). Files and sha256:
`/data/gamma/luciorq/workspaces/temp/flang-pixi-repro/omp6-release/ci-50186966776/publish-set.sha256`.
`check-build-alignment.py`: OK (lld 3 / flang 5 / flang-rt 6 / omp 6).

**Alignment file:** release flang-rt-zig 6 / llvm-openmp 6;
`next_release` emptied; flang-rt-zig 5 and llvm-openmp 5 added to retain
(r-zig-pixi build 18 pins flang-rt-zig `*_5`).

## 2026-12-17 — next release prepared: libomp beside another OpenMP runtime (decisions 41a, 42a; branch feat/omp-coexist)

**Request (r-zig-pixi runtime-capabilities, branch docs-runtime-capabilities
a0fab67):** R with our libomp fails in a process that has a second OpenMP
runtime: macOS beside torch's/scikit-learn's libomp crashes or aborts with
"OMP: Error #15" (5 of 60 runs pass); Linux beside MKL's libiomp5 and
Windows x64 beside MKL's libiomp5md.dll abort with Error #15. Two causes:
(1) macOS only: libomp.dylib exported 22 weak C++ template symbols, which
dyld merges across the two runtimes; (2) every libomp registers itself for
the process and the second one aborts. r-zig's prototype (its flags on
linux-64, linux-aarch64, osx-64, osx-arm64) passed 60/60 on macOS arm64
beside torch 2.15 and scikit-learn 1.10, 40/40 on linux-64 beside torch,
MKL's libiomp5 and libgomp, data.table's 11,129 tests with 8 threads, and
R's make check on six subdirs. Windows was only checked by renaming the
registration variable in our shipped DLL (10/10 beside MKL).

**What the registration is (LLVM 23.1.5 `kmp_runtime.cpp`):**
`__kmp_register_library_startup` writes `__KMP_REGISTERED_LIB_<pid>` (env
var, plus a /dev/shm file via shm_open on Linux); finding a live neighbour
aborts unless `KMP_DUPLICATE_LIB_OK` is true, which only sets
`__kmp_duplicate_library_ok`, read by nothing else. Returning at once is
the same as `KMP_DUPLICATE_LIB_OK=TRUE` for every process, minus the env
var and the shm file. Registration is the only shm_open/shm_unlink caller.

**Changes (flang-rt-zig recipe only):**
- `0002-openmp-no-duplicate-runtime-registration.patch`: both functions
  return at once, unconditionally (r-zig's prototype had an
  `RZ_OMP_PRIVATE` guard; decision 41a: no switch).
- build.sh, osx-*: `-Wl,-unexported_symbol,__Z*` in `OMP_LDFLAGS`
  (ld64.lld). Must ship with the patch: the duplicate check used to hide
  cause 1.
- Tripwires: macOS libomp.dylib exports no `__Z*` and no weak external
  symbol; Linux libomp.so imports neither shm_open nor shm_unlink (proves
  the patch is in; librt may drop out of NEEDED).
- llvm-openmp `about.description`: no longer refuses a second runtime;
  `KMP_DUPLICATE_LIB_OK` has no effect.
- `run_constraints: intel-openmp <0.0a0` kept (decision 42a); revisit after
  a Windows test beside MKL on a real build.
- Build number 6 (flang-rt-zig and llvm-openmp; flang-rt-zig unchanged
  otherwise). `next_release` flang-rt-zig 6 / llvm-openmp 6; lld-zig 3 /
  flang-zig 5 not rebuilt for release. `source_date_epoch` stays
  1797379200, so CI's rebuilt lld-zig 3 and flang-zig 5 must equal the
  published files.

**Gate before publishing:** CI (`build.yml`, six targets) green; its
linux-64 packages equal an omega chain of the same commit; its lld-zig 3 /
flang-zig 5 equal universe's; r-zig-pixi runs
`prototypes/tests/two-openmp-windows.R` (mkl-first, r-first) against CI's
win-64 libomp.dll.

Zig-toolchain-core: nothing moves there now (a libomp source patch and a
libomp-only link flag). A generic Mach-O check for exported weak/C++
symbols could later serve all three repos (register rule: shared code only
from the release after the current one).

## 2026-12-17 (test) — `test.yml` against universe: the `_5` set green on all six runners

Run 50106334726 (main efccda1, defaults: source universe, version 23.1.5,
six targets): smoke, OpenMP and the ABI probe (unix) pass on linux-64,
linux-aarch64, osx-64, osx-arm64, win-64 and win-arm64. The logs show what
was solved: flang-zig `_5`, flang-rt-zig `_5` and llvm-openmp `_5` on every
subdir, lld-zig `_3` on the four non-macOS subdirs (none on macOS,
decision 21a).

## 2026-12-17 (later) — universe pruned: the `_4` set deleted (18 files), retain shrunk (decision 40a)

r-zig-pixi reported the `_5` set (with lld-zig 3) green on all six
subdirs (build, toolchain, verify-tree, smoke, rzig-test; strict stress run
on linux-64), and wave 19's series pins `_5`. No published consumer ever
pinned the `_4` set: only r-zig's unshipped wave 19 lock did, before it
moved to `_5`. So flang-zig 4 / flang-rt-zig 4 / llvm-openmp 4 left
`retain` in `scripts/build-alignment.json`; lld-zig 2 stays with the `_3`
set, which r-zig's unshipped wave 19 lock still pins until that wave ships.

`prune-universe.py` dry run (on a temporary copy of the config first, then
the real one): keep 24 / retained 54 / delete 18, exactly flang-zig,
flang-rt-zig and llvm-openmp `_4` on six subdirs. `--apply` on the user's
word: `batchDeletePackageVariants: True`. After it: dry run delete 0,
`check-build-alignment.py` OK, the `_4` URLs answer 404 and the `_5` ones
redirect (303) as before.

## 2026-12-17 — release PUBLISHED: lld-zig 3 / flang-zig 5 / flang-rt-zig 5 / llvm-openmp 5 + flang-zig-wasm32/64 0 (commit 0a35a50, CI run 49848253776; decision 38a)

**Gate (decision 34c, linux-64 only):** all 7 linux-64 packages of CI run
49848253776 (feat/flang-wasm 0a35a50, ubuntu-26.04, ASLR off) are
byte-identical to omega's independent chain of 38c9ef8 (same recipe tree,
2026-12-16 16:30–17:29Z; 0a35a50 adds only the CI wasm job). Whole-file
sha256:

| package | sha256 (CI = omega) |
|---|---|
| llvm-zig _203c1ce_3 (not published) | 51e961845710080a9f3f56bd4774232aca39b049f4b226b9400ddfc2291b8070 |
| lld-zig _3 | 6b4906a64c4ab731ee5aa3e862b948f1ba43347bf4847dc9d3fca78ec2fc5d8c |
| flang-zig _5 | 7060fc6950822ba8f2a1097c12adbca6312107dcd9eb7614b8396a3ec1d70272 |
| flang-rt-zig _5 | 1ee48032614410a961d368679696098d507e3d9f8c2a468e6cb0c87fb5e40e29 |
| llvm-openmp _5 | e70e4c5d0440d862ecec906b9606d4093a5fc8efa42b2ad99d9c0367bf9302c6 |
| flang-zig-wasm32 _0 | 57e49e87aeae173737aeb224d9c74c92882484710d81b5291afe5f4243f3b0be |
| flang-zig-wasm64 _0 | 61ced483abd8720999759e71adc27e039b371c0447bc2df43381ee8ba9dc0cb4 |

Every other job of the run passed: builds and recipe tests on five native
subdirs, the four win-arm64 cross builds, smoke on all six subdirs.

**Published (gamma, `rattler-build upload prefix --channel universe
--skip-existing`, ~/.pixi/bin/pixi):** 26 files from the run's channel
artifacts: lld-zig 3, flang-zig 5, flang-rt-zig 5, llvm-openmp 5 on all six
subdirs, flang-zig-wasm32 0 and flang-zig-wasm64 0 on linux-64. Before the
upload none of the 26 existed (404 each) and the prefix.dev credential was
live. After it, all 26 were downloaded back from universe: 26/26 sha256
match. `check-build-alignment.py` against the live channel: OK. llvm-zig
not uploaded.

**build-alignment.json:** release = the numbers above, `next_release` = {},
retain 23.1.5 adds lld-zig 2 / flang-zig 4 / flang-rt-zig 4 /
llvm-openmp 4: r-zig-pixi relocked its wave 19 to the `_4` set (its
decision S3 a) and checked it on all six subdirs (build, toolchain,
verify-tree, smoke, rzig-test; 2026-12-16). The `_3` set stays until that
wave ships. The alignment checker and prune-universe.py cover the four
six-subdir packages only; the wasm compilers are never pruned by them.

Files and hashes: gamma
`/data/gamma/luciorq/workspaces/temp/flang-pixi-repro/wasm-release/`
(`publish-set.txt`, `publish-set.sha256`, `omega.clean`, `ci-full.sha256`).

## 2026-12-16 (later) — wasm release gate scope, clean-up (decisions 34c, 35b, 36a/b, 37b)

- **Omega chain from 38c9ef8 (16:30–17:29Z): CF-RESULT=0**, all 7 linux-64
  packages built and passed their recipe tests (llvm-zig 27 min, lld-zig
  2, flang-zig 10, flang-rt-zig 3, flang-zig-wasm 17). sha256 list on gamma:
  `/data/gamma/luciorq/workspaces/temp/flang-pixi-repro/wasm-release/omega.sha256`.
  CI run 49848253776 (0a35a50, six targets, publish=false; the recipes are
  the same as 38c9ef8) is the other side of the byte check.
- **Decision 34c:** the release gate compares CI with omega on linux-64
  only. The wasm compilers are linux-64 packages, and the other subdirs
  change only by the epoch, 30a (linux) and 33a.
- **Decision 35b:** no second CI run for win-arm64. The `.pyc` cause is
  explained file by file (runner check above), and 33a removes it.
- **Decision 36a:** the omicron VM's 24.04 golden, its efivars and the 24.04
  cloud image are deleted (also on gamma, with `scripts.bak-2404/` and
  `seed.bak-2404/`). README and `scripts/common.sh` now describe one golden.
- **Decision 36b, and merged leftovers:**
  - omega `~/rz/flang-wasm`: the first wasm chain's `o/`, the extracted
    tree, three old source tars and the old chain scripts/logs are removed.
    `o-38c9ef8/`, `repo-38c9ef8.tar` and the caches stay.
  - gamma: the CI downloads of 48957478115 and of the runner check are
    removed (checksum lists and `publish-18.txt` kept). So are the package
    copies in `flang-pixi-e6/` and `flang-pixi-fold-fix/` (their logs and
    evidence, which the entries cite, stay) and the unreferenced scratch
    dirs (`-e3-seed`, `-e5check`, `-zigsrc`, `-zigup`, `-wasm`).
  - Local branches `ci/runners-2026-12` and `feat/omp-no-host-probes`
    deleted (both merged). The remote copies, plus
    `fix/win-crt-private-cache`, are for the user to delete.
- **Decision 37b:** omega's `/usr/local/bin/pixi` (0.84.2) stays as it is
  and is never used. Build scripts call the user-installed
  `~/.pixi/bin/pixi` and otherwise only tools from environments whose
  provenance flang-pixi controls (pixi.lock); no system-wide tools.

## 2026-12-16 — wasm release: main merged in, source_date_epoch 1797379200 (branch feat/flang-wasm)

- main (the published `_4` release, the runner move) merged into
  feat/flang-wasm. `build-alignment.json`: `release` from main (lld 2 /
  flang 4 / flang-rt 4 / llvm-openmp 4, `_3` retained), `next_release` from
  this branch (lld-zig 3, flang-zig 5, flang-rt-zig 5, llvm-openmp 5,
  flang-zig-wasm32 0, flang-zig-wasm64 0; llvm-zig 3 is never published).
- `source_date_epoch` 1797379200 (2026-12-16T00:00Z) for this release, so
  the solver's `--exclude-newer` and the package stamps move with it.
- Next: omega chain from `git archive` of the merge commit (llvm-zig →
  lld-zig → flang-zig → flang-rt-zig → flang-zig-wasm, now with 30a and
  33a), then CI integration of wasm.yaml and the CI-vs-omega byte check.

## 2026-12-16 — no .pyc in any package (decision 33a; branch feat/flang-wasm)

- **Why.** The runner byte check (main's docs/10, 2026-12-16 gate result)
  found the only run-to-run difference in win-arm64 llvm-zig: 20 `.pyc`
  files whose `co_filename` embeds rattler-build's random packaging dir
  (`...\Temp\llvm-zig<6 random chars>\...`). That llvm-zig's sha256 then
  shows up in the rendered recipes of every win-arm64 package built on it.
  Only the cross build makes `.pyc`: rattler-build finds the build env's
  python there; the native packages have none.
- **Change.** `build.python.skip_pyc_compilation: ["**/*.py"]` in all five
  recipes (llvm-zig, lld-zig, flang-zig, flang-rt-zig, wasm.yaml). Every
  recipe has `python` in its build env, so each could hit this. Rendered on
  linux-64: present in every output (flang-rt-zig's two, wasm.yaml's two).
- Effect: win-arm64 llvm-zig ships its `.py` files without `.pyc`, as the
  native subdirs already do. Lands with the wasm release; its CI run is
  the check that win-arm64 is byte-stable from run to run.

## 2026-12-16 — linux builds run without ASLR (decision 30a; branch feat/flang-wasm)

- **Why.** libs found that zig 0.17.1's x86_64 code generation can depend on
  memory addresses (libs S8-F59). libssh's kex.c at -O3 compiles to one of two
  objects, the same SSE sequence with xmm registers swapped (11 bytes, same
  size). It flipped in 7 of 40 compiles with ASLR on, and was 30 of 30
  identical with `setarch -R`. The old runners already alternated: libs #33's
  PR and main runs gave different win-64 libssh.a. flang-pixi hasn't seen it
  yet (omega vs CI 5/5 on 2026-12-13; runner check 14/14 so far), but the
  LLVM/flang builds compile far more code.
- **Change.** `scripts/rb-stage.sh` and `.github/actions/stage/action.yml`
  run rattler-build under `setarch "$(uname -m)" -R` on linux.
  ADDR_NO_RANDOMIZE is inherited by every child (zig, cmake, the shims), so
  it covers more than libs' wrapper-only rule (zig-toolchain-core v0.3.3
  `address_space`, tag e6c5c75, tree hash 3536cd04…0388; decision 30b, not
  taken). A host that refuses the personality stops the build instead of
  building with ASLR on. macOS and Windows are unchanged.
- Limits: repeatable on one host and environment; a different environment
  size or kernel layout can still settle on the other variant, so the
  cross-host byte checks stay.
- Lands with the wasm release, after the llvm-openmp 4 release and the
  runner byte check (run 49698571703). Its gate is the usual one: CI against
  a local omega build, file by file.

## 2026-12-15 (wasm) — flang-zig-wasm32 / flang-zig-wasm64 prepared (decisions 28b, 29a; branch feat/flang-wasm)

Built and tested locally on omega; not in CI, not published. Request from
the r-zig feat-wasm lane (r-zig-pixi PR #85,
`.github/devdocs/feat-wasm/PLAN.md`; user decisions W-P8, W-P9, W-P10,
W-P12 there).

- **Decision 28b:** a release of its own on LLVM 23.1.5, after the
  llvm-openmp 4 release that is in CI now. **Decision 29a:** the wasm
  Fortran runtime (libflang-rt) and emscripten come from emscripten-forge;
  flang-pixi builds only the compilers.
- **Why separate packages.** emscripten-forge's patch 0003 replaces the
  host `sizeof()` in RTBuilder.h, DescriptorModel.h and DataLayout.h with
  compile-time wasm sizes (FLANG_WASM64 picks ILP32 or LP64), so a patched
  flang emits wasm sizes for every target and cannot be the native
  compiler. flang-zig stays unpatched.
- **llvm-zig 3 / lld-zig 3:** `llvm_targets_to_build` is now
  `X86;AArch64;WebAssembly` (the wasm compilers link this LLVM; wasm-ld
  gets its LTO backend). Every package rebuilds: flang-zig 5, flang-rt-zig
  5, llvm-openmp 5 (pins lld-zig 3); `next_release` updated.
- **New recipe `packages/flang-zig/recipe/wasm.yaml`** beside flang-zig's,
  reusing its build.sh and variants. Outputs `flang-zig-wasm32` and
  `flang-zig-wasm64` (build 0), linux-64 only (W-P12). Each ships one
  executable, `bin/<target>-flang` (`wasm32-unknown-emscripten-flang`,
  `wasm64-unknown-emscripten-flang`); the driver takes its target from that
  name, and nothing clashes with flang-zig's or emscripten-forge's
  `bin/flang` or emscripten's `bin/wasm-ld`. Run dep: `__glibc >=2.17`
  only (emscripten-forge's flang needs glibc 2.43).
- **Patches (`packages/flang-zig/recipe/wasm/`):** emscripten-forge
  emscripten-6x `flang_emscripten-wasm` 0001–0004 (ef-*), plus r-zig's
  COMMON fix as 0005 (uninitialized COMMON and BIND(C) variables become
  weak definitions on wasm, whose object format has no common symbols;
  wasm-ld keeps the first weak definition, not the largest). All apply
  with `git apply` on llvmorg-23.1.5 after our 0001.
- **build.sh:** `FLANG_WASM_TARGET` switches to the wasm build:
  `-DFLANG_WASM64=ON|OFF -DFLANG_RUNTIME_F128_MATH_LIB=`, only the
  `flang` target, installed as `bin/<target>-flang`; no flang-new dedup,
  no driver config file, zig-toolchain.txt under `share/<package>/`.
  flang-zig's own build is unchanged when the variable is unset.
- **rb-stage.sh:** `scripts/rb-stage.sh flang-zig-wasm linux-64` builds
  both outputs; the package glob is now `<name>-<digit>*`, so flang-zig's
  never matches flang-zig-wasm32's.
- Recipe tests: `--version` reports the wasm target; `-c hello.f90` gives
  a wasm object (`\0asm`); `-S -emit-llvm` has the wasm triple; a COMMON
  block without BLOCK DATA compiles and lowers to `@blk_ = weak`.
- Rendered on linux-64 (both outputs, 6 patches) and skipped on osx-arm64.
- **First omega chain (91e2c1f, 2026-12-15T19:00Z):** llvm-zig 3, lld-zig
  3, flang-zig 5 and flang-rt-zig 5 built and passed their tests by 19:46Z.
  flang-zig-wasm32 built but failed its first test: `--version` said
  `Target: x86_64-conda-linux-gnu`. flang's driver reads a target prefix
  from the program name before any target is registered, so
  `TargetRegistry::lookupTarget` rejects it and the prefix is ignored;
  clang's driver registers its targets first. With an explicit
  `--target=wasm32-unknown-emscripten` the same binary wrote a wasm object.
  Patch 0006 v1 (be5a667) only called `llvm::InitializeAllTargetInfos()`
  first; the rebuild (20:00Z) still compiled for the host, because clang's
  driver also inserts `-target <prefix>` itself
  (clang/tools/driver/driver.cpp `insertTargetAndModeArgs`) and flang's
  never does. Patch 0006 v2 does both, inserting after the `-fc1` check so
  the driver's own frontend calls keep `-fc1` first (wasm.yaml only).
- **Wasm stage from 3b518df (omega, 20:28–20:45Z): all recipe tests
  pass** for flang-zig-wasm32 and flang-zig-wasm64 (`Target:
  wasm<N>-unknown-emscripten` from the program name, `\0asm` objects, the
  wasm triple in the IR, the COMMON block as `@blk_ = weak`), on top of the
  91e2c1f packages. sha256 (local, linux-64, not published):

  | package | sha256 |
  |---|---|
  | llvm-zig-23.1.5-zig_203c1ce_3 | b8a200df…cb2c |
  | lld-zig-23.1.5-zig_89e26e6_3 | 8d19d576…9665 |
  | flang-zig-23.1.5-zig_89e26e6_5 | 500aef7c…fc87 |
  | flang-rt-zig-23.1.5-zig_89e26e6_5 | 2711f5ad…44d0 |
  | llvm-openmp-23.1.5-zig_89e26e6_5 | af5ae93c…acdf |
  | flang-zig-wasm32-23.1.5-zig_89e26e6_0 | 6aa86902…90b6 |
  | flang-zig-wasm64-23.1.5-zig_89e26e6_0 | bf3e363d…8d8d |

  The packages stay in omega `~/rz/flang-wasm/o/linux-64/` for r-zig's
  feat-wasm tests.
- **r-zig feat-wasm tests against these two packages: no difference from
  emscripten-forge's flang_emscripten-wasm32 23.1.6** (emscripten 6.0.8
  link, node 26, `-fintrinsic-modules-path` to emscripten-forge's
  libflang-rt finclude; evidence on gamma
  `/data/gamma/luciorq/workspaces/temp/r-zig-pixi/wasm/w1/fz/ftest.out`):
  1. Two-file COMMON without BLOCK DATA, compiled with no `--target` and no
     wrapper (the program-name rule of 0006): `W blk_` (0x20 / 0x40), the
     program prints 4.5; the wasm64 IR has `@blk_ = weak` and the
     wasm64-unknown-emscripten triple.
  2. R 4.6.2's 43 Fortran sources with an explicit `--target` (the
     override path): 0 failures. R's lapack, reg-BLAS, lm-tests,
     d-p-q-r-tests, p-r-random-tests and arith-true give identical output;
     reg-tests-1d differs only in timings.
  3. mvtnorm 1.5-0 builds; pmvnorm 0.6501779 / 0.822204 and qmvnorm 1.6322,
     the same as native r-zig.
- Next: CI integration (build.yml, linux-64 only, with the byte check
  against these local packages), after the llvm-openmp 4 release; publish
  only on the user's word.

## 2026-12-16 — release PUBLISHED: flang-zig 4 / flang-rt-zig 4 / llvm-openmp 4 (main 19ed516, CI run 49560880108); runner move merged (decisions 31a, 32a)

- **Decision 31a:** `ci/runners-2026-12` merged into main without a PR
  (fast-forward; CI files and docs only). The gate is in the CI entry
  below: 25 of 30 identical, the 5 win-arm64 differences come only from
  llvm-zig's `.pyc` paths (fixed for the next release on feat/flang-wasm,
  decision 33a).
- **Decision 32a:** publish the 18 files of run 49560880108 (old runners,
  the release commit 19ed516): flang-zig, flang-rt-zig and llvm-openmp
  `_4` on all six subdirs. lld-zig stays the published `_2` (2026-12-13):
  CI's rebuild of `_2` has different bytes (new epoch, new canonicalizer)
  and was not uploaded; never llvm-zig. The five native subdirs are
  byte-identical across two independent CI runs (49560880108 and
  49698571703).
- **Before:** publish preflight on gamma GO (token valid, pixi.lock
  476cf5fb in sync, rattler-build 0.81.0). Each file's `info/index.json`
  checked (subdir, 23.1.5, build `_4`, `zig_` string); no `_4` on universe
  before the upload.
- **Ran (gamma):** `pixi run rattler-build -v upload prefix --channel
  universe --skip-existing <18 files>` from the downloaded run; it printed
  nothing, rc 0.
- **After:** all 18 files downloaded back from universe have the CI
  sha256s (18 of 18). `scripts/check-build-alignment.py` against the live
  channel: lld-zig `_2`, flang-zig / flang-rt-zig / llvm-openmp `_4` on
  every subdir, build alignment OK.
- `scripts/build-alignment.json`: `release` = lld 2 / flang 4 / flang-rt
  4 / llvm-openmp 4, `next_release` = {} (feat/flang-wasm sets its own),
  `retain` gains flang-zig, flang-rt-zig and llvm-openmp `_3`. No
  published r-zig build pins `_3` (r-zig-compilers _15 pins flang-zig `_0`
  and flang-rt-zig `_1`, _16/_17 flang-zig `_1` and flang-rt-zig `_1`), but
  r-zig's unreleased build 18 and wave 19 pin `_3` exactly (pixi.lock
  4fc10982). Keep `_3` until an r-zig release ships on `_4` or r-zig's user
  drops it; r-zig-pixi-ed reports when that changes.
- File list:
  `/data/gamma/luciorq/workspaces/temp/flang-pixi-repro/runner-check/publish-18.txt`.

## 2026-12-15 (CI) — runners to the 26 generation and pixi 0.87.0 (decision 26); LLVM stays 23.1.5 (decision 25a)

- **Decision 25a.** This release stays on LLVM 23.1.5. The move to the
  newest 23.1.x comes with the next zig bump, unless a 23.1.x fix
  matters to flang, flang-rt or libomp first. The LLVM version does not
  follow zig: zig 0.17.1 bundles clang 22.1.8 and only builds our tree
  (ADR-5 rule: one pinned tarball, tracking conda-forge flang, which is at
  23.1.7; upstream released 23.1.8 on 2026-12-15).
- **Versions checked 2026-12-15.** Already latest: actions/checkout
  v7.0.1, upload-artifact v7.0.2, download-artifact v8.0.2,
  prefix-dev/setup-pixi v0.11.3, rattler-build 0.81.0 (pixi.lock), zig
  0.17.1, and the windows-2025 / windows-11-arm labels.
- **Decision 26.** Runner labels ubuntu-24.04 → ubuntu-26.04,
  ubuntu-24.04-arm → ubuntu-26.04-arm, macos-15-intel → macos-26-intel,
  macos-15 → macos-26 (build.yml targets and census, test.yml).
  setup-pixi's pixi-version v0.84.2 → v0.87.0 (build.yml, test.yml,
  actions/stage). `pixi lock --check` passes with pixi 0.87.0 and the lock
  is unchanged. The user had already moved every build machine to pixi
  0.87.0.
- **omicron linux-arm VM.** New golden from the Ubuntu 26.04 arm64 cloud
  image (SHA256SUMS verified with gpgv against Ubuntu's cloud-image key)
  with pixi 0.87.0. The 24.04 golden is kept as
  `golden/linux-arm64-golden-24.04.qcow2`; `UBUNTU=24.04 scripts/reset.sh`
  selects it. delta's win2025 VM is r-zig's image (pixi 0.84.2); r-zig
  updates it in its own runner PR, and until then installing 0.87.0 per run
  in the overlay is fine with them.
- **Gate (decision 27a).** The workflow change does not touch the
  recipes. Run 49560880108 (main 19ed516, old runners, publish=false)
  finishes as the reference; then this branch runs on the new runners
  with the same `source_date_epoch` (1797292800), and all six subdirs are
  compared file by file. Nothing built on the new runners is published
  before they match.
- **Gate result (2026-12-16).** Run 49698571703 (this branch, a9628c8, new
  runners, publish=false, all jobs green) against 49560880108: **25 of 30
  `.conda` files byte-identical**, all five native subdirs (llvm-zig,
  lld-zig, flang-zig, flang-rt-zig, llvm-openmp on linux-64,
  linux-aarch64, osx-64, osx-arm64, win-64). The 5 win-arm64 files differ,
  and not because of the runners: that cross job runs on windows-2025 in
  both runs.
  - Root: win-arm64 llvm-zig (unpublished) carries 20 `.pyc` files
    (libscanbuild, libear, clang-format, opt-viewer, scan-view) whose
    `co_filename` embeds rattler-build's random packaging dir
    (`C:\Users\RUNNER~1\AppData\Local\Temp\llvm-zig<6 random chars>\...`).
    6 bytes differ in each, at the same size, plus `info/paths.json`.
    The native llvm-zig packages have no `.pyc` at all: rattler-build only
    finds a python to byte-compile with in the cross build (`python` is in
    the build env, and build != target).
  - lld-zig, flang-zig, flang-rt-zig and llvm-openmp for win-arm64: every
    payload file is identical. Only `info/recipe/rendered_recipe.yaml`
    differs, at the same size: it records the win-arm64 llvm-zig's sha256,
    md5 and size from the build env.
  - Pre-existing, so it predates the runner move. Every earlier
    win-arm64 cross build had the same random directory in it.
  - Comparison files on gamma:
    `/data/gamma/luciorq/workspaces/temp/flang-pixi-repro/runner-check/`
    (`old.sha256`, `new.sha256`, both downloaded runs).

## 2026-12-15 (later) — next release tested locally; merged to main without a PR (decision 24c); source_date_epoch 1797292800

- **Local test (decision 23a).** flang-rt-zig 4 was built alone from
  `git archive 356a790`, on top of 4302f08's llvm-zig, lld-zig and
  flang-zig (CI 48957478115 artifacts), on omega (linux-64) and omicron
  (osx-arm64). Both builds passed all recipe tests, including the OpenMP
  ones (omp_many_args). The macOS build env took lld-zig `zig_305a1c2_2`
  from the new direct build dep.
- **Trace.** A ctypes `__kmpc_fork_call` parallel region with
  OMP_TOOL_VERBOSE_INIT=stdout and LD_DEBUG=libs (linux):

  | Check | published `_3` | new `_4` |
  |---|---|---|
  | linux-64 libarcher.so lookup | yes | no |
  | linux-64 libmemkind.so lookup | yes | no |
  | osx-arm64 libarcher.so lookup | yes | no |
  | probe strings in libomp | present | absent |
  | OMP_TOOL_LIBRARIES tool still opened (linux-64) | yes | yes |

  New llvm-openmp sha256: linux-64 0345077…b4b, osx-arm64 1a428ea…db5
  (test builds only, stamped with the old epoch; not published).
- **rattler-build exclude-newer.** The cutoff from `source_date_epoch`
  excludes a package whose timestamp equals the cutoff in every channel
  except rattler-build's own output dir. A single-package build from
  prebuilt inputs must copy the inputs into the output dir and index it;
  a local channel alone fails with "excluded because the package is
  uploaded after the cutoff date". TZ=UTC does not change this.
- **CI run 49534311013** (six targets, publish=false) was cancelled by the
  user during llvm-zig osx-64; the jobs that finished (census, llvm-zig
  linux-64 / linux-aarch64 / osx-arm64 / win-64) were green.
- **Decision 24c:** the branch goes to main by a local merge, no PR.
- `source_date_epoch` is now 1797292800 (2026-12-15T00:00:00Z). The
  release build must come from the commit that carries it.

## 2026-12-15 — next release prepared (branch feat/omp-no-host-probes): libomp without host-library probes (22a), no lld-zig on macOS (21a), core v0.3.1 canonicalizer

Not built yet. The test plan is at the end of this entry.

- **libomp host lookups (decision 22a, r-zig request L1).** Measured on
  gamma 2026-12-14 with LD_DEBUG=libs on the published linux-64
  llvm-openmp `_3`, and by r-zig in R on omega 2026-12-15. libomp looks up
  `libarcher.so` (the OMPT default-tool probe in ompt-general.cpp, when the
  runtime initializes and OMP_TOOL_LIBRARIES is unset; `OMP_TOOL=disabled`
  stops it) and `libmemkind.so` (`__kmp_init_memkind` in kmp_alloc.cpp, at
  the first parallel region; no switch). Both use a bare name, so a host
  copy would load. Strings in the 4302f08 binaries: linux-64 and
  linux-aarch64 have both; osx-64 and osx-arm64 have libarcher.so only
  (memkind is compiled out on Darwin); win-64 and win-arm64 have neither.
  libittnotify is loaded only when INTEL_LIBITTNOTIFY64 is set and stays
  as it is. libomptarget, hwloc and OMPD were already off.
  New `packages/flang-rt-zig/recipe/0001-openmp-no-host-library-probes.patch`
  turns both blocks into `#if 0`. OMPT stays, so tools named in
  OMP_TOOL_LIBRARIES still load. `LIBOMP_OMPT_SUPPORT=OFF` was rejected
  because it breaks OMPT tools.
- **lld-zig on macOS (decision 21a).** flang.cfg has no `-fuse-ld` on
  macOS, so the flang driver links with Apple's ld and never uses lld-zig.
  flang-zig's lld-zig run dep is now `if: not osx`. flang-rt-zig got
  ld64.lld for the macOS libomp dylib link only through that run dep, so
  it now lists `lld-zig ==23.1.5 *_2` as a direct osx build dep (context
  `lld_build`).
- **canonicalize-conda.py = core v0.3.1** (commit 5e37a94, tree hash
  c9b7f1db…5940): it sorts index.json depends/constrains and the finalized
  run lists. On the 4302f08 files this changes exactly 8 packages
  (flang-zig and flang-rt-zig on linux and osx: index.json and
  rendered_recipe.yaml), checked 2026-12-14.
- Build numbers: flang-zig 4, flang-rt-zig 4, llvm-openmp 4 (`next_release`).
  lld-zig stays 2 and llvm-zig is unchanged. `source_date_epoch` is still
  1796688000; set the new release's value before building it (done in the
  entry above: 1797292800).
- The recipes render on osx-arm64, linux-64 and win-64: the patch is
  listed everywhere, and lld-zig is a run dep off macOS and a build dep of
  flang-rt-zig on macOS only.
- Test plan: flang-rt-zig-only builds from `git archive <branch commit>`
  on top of 4302f08's llvm-zig, lld-zig and flang-zig (CI 48957478115
  artifacts), on omega (linux-64) and omicron (osx-arm64). Then the recipe
  tests, plus an LD_DEBUG / DYLD_PRINT_LIBRARIES trace through a parallel
  region that must show no libarcher or libmemkind lookup. Then a CI run on
  all six subdirs.

## 2026-12-14 — universe pruned: the 2026-12-07 set deleted (24 files), retain shrunk (decision 19a / 20a)

Decision 19a asked r-zig-pixi-ed which old 23.1.5 builds any installable
package still pins. Its answer matched universe's repodata (all 7 subdirs):
the only r-zig builds on universe are 15, 16 and 17;
r-zig-compilers 15 pins flang-zig `*_0`, 16 and 17 pin flang-zig `*_1`;
both flang-zig builds pin lld-zig `*_0`; all three pin flang-rt-zig `*_1`.
llvm-openmp is asked for only as `>=23.1.5 zig_*`. rz-cran is a test
channel on delta, and the PyPI wheels bundle libomp. flang's own locks pin
none of these builds.

- `retain` 23.1.5 (commit c09b96d): lld-zig `[0]`, flang-zig `[0, 1]`,
  flang-rt-zig `[1]`, llvm-openmp `[1]`. llvm-openmp `_1` is not needed
  by any solve, but r-zig's pixi.lock at the 15–17 commits names it by URL
  and hash, as do user locks from that time.
- `scripts/prune-universe.py --apply` (decision 20a):
  `batchDeletePackageVariants: True`. It deleted lld-zig `_1`, flang-zig `_2`,
  flang-rt-zig `_2` and llvm-openmp `_2` on all six subdirs.
- Check: the dry run afterwards shows keep 24, retained 30, delete 0.
  Deleted file URLs return 404 and kept ones 200. Public repodata still
  listed the deleted builds right after the delete (the same lag as on
  upload).
- r-zig build 18 (wave 18, unpublished) pins the current set. When the
  user retires r-zig 15–17 from universe, the remaining retain entries can
  go too.

## 2026-12-13 — linux-aarch64 reproduced natively: 5 of 5 byte-identical to CI 48957478115 (commit 4302f08)

Decision 18a, on the new native linux-aarch64 VM on omicron (decision 17a:
Ubuntu 24.04.5 arm64, QEMU + hvf, 6 vCPU / 16 GiB, `~/vms/linux-arm`, ssh
port 2224). linux-aarch64 was the only subdir with no independent
cross-host byte check (decision 10a): until now it was built only by CI.

- Input: `git archive 4302f08` (tar sha256 `5b232154…`), the locked env
  (`pixi install --locked`) and `scripts/rb-stage.sh` for llvm-zig →
  lld-zig → flang-zig → flang-rt-zig, `CPU_COUNT=6`.
- Time: 14:04Z → 15:22Z (llvm-zig 50 min, lld-zig 2 min, flang-zig
  22 min, flang-rt-zig 4 min).
- Result: all five `.conda` files have the same sha256 as the CI
  artifacts, which are the published universe files:

| file | sha256 |
|---|---|
| flang-rt-zig-23.1.5-zig_9514942_3 | `5c9a4657…d5112542` |
| flang-zig-23.1.5-zig_9514942_3 | `fd8334ac…4e3b434a` |
| lld-zig-23.1.5-zig_9514942_2 | `1f8828c5…135ae30e` |
| llvm-openmp-23.1.5-zig_9514942_3 | `82edf79a…bfd61bb0` |
| llvm-zig-23.1.5-zig_d27439d_2 (not published) | `e6cecbc4…17ef6e5b` |

- Before the chain: ci-smoke SMOKE PASS and ci-omp OPENMP PASS in the VM
  on the published zig_9514942.
- After: VM stopped and reset to the golden overlay, both omicron locks
  released, r-zig-pixi-ed and libs told. Log on gamma:
  `/data/gamma/luciorq/workspaces/temp/flang-pixi-repro/vm-linux-arm/chain-4302f08.log`.

All six subdirs of the 4302f08 release now have an independent byte check.

## 2026-12-13 — release PUBLISHED: lld-zig 2 / flang-zig 3 / flang-rt-zig 3 / llvm-openmp 3 (commit 4302f08, reproducible) on all six subdirs

**Decision (user, 15a):** publish the 24 non-llvm-zig files of CI run
48957478115 (branch fix/win-crt-private-cache, commit 4302f080), the files
already on delta's local channel. No rebuild.

**Before:** linux-64, osx-arm64 and win-64 byte-identical to independent
builds on omega, omicron and the delta win2025 VM (15 of 15, entry above).
r-zig-pixi tested the set with a dev lock against delta (2500beec on r-zig
b74f803; toolchain, rzig-test, R build, verify-tree, smoke, pkg-parity) on
linux-64, osx-arm64, osx-64, win-64 and win-arm64: all green. macOS
libomp.dylib: minos 11.0, sdk 11.0, LC_RPATH `@loader_path/../lib`, only
libSystem linked. Not covered there: linux-aarch64 (r-zig's CI after its
relock), and whether the CRT change of 9d39064 reaches win-arm64.

**Ran (gamma):** each file's `info/index.json` checked (subdir, 23.1.5,
build numbers 2/3/3/3, `zig_` string), then
`pixi run rattler-build -v upload prefix --channel universe --skip-existing <24 files>`
(rattler-build 0.81.0, `~/.rattler` key; it printed nothing). Preflight:
token valid, lock in sync.

**Verified:** GraphQL lists all 24 with matching sha256, none hidden,
blocked, yanked or quarantined; the public repodata listed them some time
later (sha256 matching); llvm-zig absent. `check-build-alignment.py`: OK;
`prune-universe.py` dry run: keep 24 / retained 54 / delete 0.

**Config:** `scripts/build-alignment.json`: `release` = lld 2 / flang 3 /
flang-rt 3 / llvm-openmp 3; `next_release` emptied; `retain` 23.1.5 gains
lld 1 / flang-zig 2 / flang-rt 2 / llvm-openmp 2 (r-zig-pixi's current lock
pins them). Without that entry the prune dry run listed the 2026-12-07 set
for deletion.

**Local channel (delta):** `rz-push.sh sync`: 24 local builds replaced by
the published (identical) files; flang has no local builds left there.

**Native validation:** `test.yml` against universe, run 49112850396:
**green on all six runners**; its log shows every runner installed the new
set (the six build strings above, lld `_2`, the others `_3`).

**Peers:** r-zig-pixi relocks onto the set (one PR for its user);
libs-zig-pixi told.

## 2026-12-07 — reproducible builds: flang path backport, prefix maps, no VC revision; flang-zig 3 rebuild is bit-for-bit (branch feat/flang-repro-path)

**Goal (user, 2026-12-07):** reproducible builds of r-zig and of R packages
built with it, and our own recipes reproducible too. Rattler-build updated to
0.81.0 for this work (user: "update if needed"; no reproducibility change
in 0.80.1–0.81.0, the lock pins it exactly, which `rebuild` relies on).

**What made our packages differ** (E6 local vs hosted CI, same recipe, same
build strings, linux-64, compared member by member):
- the git revision of the checkout in version strings (`LLD 23.1.5
  (https://github.com/luciorq/flang-pixi 67574df…)`), CI being a git checkout;
- absolute build-directory paths through `__FILE__` (libomp's KMP asserts,
  flang's CHECK), e.g. `…/rattler-build_flang-rt-zig-split_<ts>/work/openmp/…`;
- archive mtimes and `index.json` timestamp; `about.json` channel URLs.

**Changes (all four recipes):**
1. `0001-flang-keep-source-path-as-given.patch` (flang-zig): backport of
   llvm-project 2b36039c6d49 (#212669, main 2026-09-03, LLVM 24); lowering no
   longer makes the source path absolute, so user objects hold the name as
   given. Recipe test: the same file compiled in two dirs gives the same
   object (`cmp` / `fc /b`).
2. zig shims (unix `build.sh` heredoc and Windows `zig-shim.zig`):
   `-ffile-prefix-map` for `$SRC_DIR` → `/usr/src/<pkg>`, `$PREFIX` →
   `/opt/prefix`, `$BUILD_PREFIX` → `/opt/build-prefix` (Windows: both slash
   spellings). zig cc / c++ 0.17.1 honour it (tested; harmless on link lines).
3. `-DLLVM_APPEND_VC_REV=OFF` in every CMake configure (sh and bat).
4. Timestamps: rattler-build stamps archives with the build time but
   `rattler-build rebuild -p <pkg>` reuses the original timestamp and
   `SOURCE_DATE_EPOCH` (a trivial recipe: identical). **`rebuild` also
   reuses the original work directory** (`<out>/bld/rattler-build_<pkg>_<ts>`,
   from the rendered recipe), so it proves determinism at the same path,
   not path independence; and `rb-stage.sh` deletes `<out>/bld` at each
   stage, so a rebuild must not overlap a later stage in the same output dir
   (the first llvm-zig rebuild failed that way: `$SRC_DIR/llvm` vanished).
   Path independence is checked separately: the chain built again in another
   directory, payloads compared file by file.
5. Linux link lines get `-Wl,--strip-debug` from the shims: zig compiles
   glibc's start files (`start-2.33.S`, `elf-init-2.33.c`) itself, outside
   the shim flags, and their DWARF recorded the build directory as comp_dir.
   llvm-zig's unstripped `libexec/llvm` utilities (count, not, FileCheck, …)
   differed between two build dirs only by that. (`zig objcopy --strip-debug`
   is "unimplemented" in 0.17.1.)
6. llvm-config compiles in LLVM_SRC_ROOT / LLVM_OBJ_ROOT (`--src-root`,
   `--obj-root`; `BuildVariables.inc`, written at configure time): build.sh
   rewrites them to `/usr/src/llvm-zig[/build]` before building and fails if
   a build path is left.
7. flang's compile-job cap (`flang_parallel_compile_jobs`, "2") was a
   variant, so it entered the build-string hash, and rattler-build does not
   pass an exported FLANG_PARALLEL_COMPILE_JOBS into the build: on omega
   (104 cores, 91 GB) flang compiled 2 files at a time (load ~6). Now
   build.sh / build.bat derive it at configure time: one job per 4 GB free,
   2..CPU_COUNT (16 GB CI runners stay at 2-3). Output does not depend on it.
8. **Byte-identical packages** (user: "Can we make it deterministic?"):
   rattler-build 0.81 takes the build time from the clock (`src/lib.rs`
   `Timestamp::now()`, no option; rattler-build PR #2323 `--timestamp` open
   since 2026-03) and writes local provenance (build dirs, channel URLs,
   dependency url/channel/timestamps) into `about.json` and
   `rendered_recipe.yaml`. New `scripts/canonicalize-conda.py`, run by
   rb-stage.sh/.bat after each build and BEFORE the package enters the local
   channel (so the next stage records canonical dependency hashes): member
   mtimes and `index.json` timestamp → the epoch (`SOURCE_DATE_EPOCH`, else
   HEAD's commit time); the output dir → `/rb-out`, the channel dir →
   `/local-channel` (Windows: three path spellings); the build-dir time
   suffix and the `_placehold` padding (its length follows the build path)
   normalized; zip entries with fixed dates; tar.zst recompressed at zstd 19
   with fixed parameters. Payload files and `paths.json` are untouched.
   Python 3.14+ from the LOCKED default env (pixi.toml `python >=3.14`,
   lock: python 3.15.2, zstd 1.6.0), so the compressor is pinned too.
   Trade-offs: the provenance paths in the rendered recipe become
   placeholders; packaging takes ~5.5 min more for llvm-zig (830 MB → 714 MB
   with level 19); the `index.json` timestamp no longer orders rebuilds with
   the same build number (we never reuse one).
   First test: the two independent llvm-zig 2 builds (rc, rc2-other-dir)
   normalized post hoc: **byte-identical**, sha256 `78a673f6…`.
   Found on the way: (a) rattler-build solves from its output dir too, whose
   index kept the pre-canonical hashes ("hash mismatch" at the next stage) →
   rb-stage re-indexes it (`rattler-index fs "$out" --force`); (b) the
   rendered recipe's `staging_library_name_map.library_to_package` (a hash
   map) comes out in a different order each run → sorted; (c) multi-output
   build dirs are `rattler-build_<name>-split_<secs>` (no hash) → the time
   suffix rule is generic. (b) is a rattler-build nondeterminism worth an
   upstream report (the user decides).
9. Numbers (next release): llvm-zig 2, lld-zig 2, flang-zig 3 (`lld_build`
   2), flang-rt-zig / llvm-openmp 3; `next_release` in build-alignment.json.

**Results (omega, linux-64):**
- flang-zig 3 (against E6 llvm-zig 1 / lld-zig 1) built, tests passed
  (including the two-directory object test); `rattler-build rebuild`: **SHA256
  match, bit-for-bit identical** (`b764b721…`), at the original path (see 4).
- r-zig-pixi (just-works lane, F71): mvtnorm built by R CMD INSTALL at two
  paths with flang-zig 3 gives the same tarball and the same mvtnorm.so
  (string `mvt.f`); with flang-zig 0 they differed. Their count: 144 of 148
  CRAN packages path-independent on linux with this flang and two R changes.
  R's Fortran compiles use `-O2`, no `-g`, and relative names (120 of 120).
- First two-directory chain (before 5-7): lld-zig 2 payload identical
  (only index.json timestamp, about.json channel URL and rendered recipe
  differ); llvm-zig 2: 6,629 of 6,646 files identical, the rest were the
  utilities of 5 and llvm-config of 6.
- **Whole chain, byte-identical (2026-12-07, omega, linux-64):** built
  independently in `~/flang-pixi-scratch/rc` and `rc2-other-dir`, each stage
  normalized by rb-stage before the next consumed it (flang-rt-zig /
  llvm-openmp re-normalized after fix (b)/(c); the script is idempotent),
  every recipe test passing on the normalized dependencies. All five
  `.conda` files are the same bytes in both directories:
  llvm-zig 2 `7713bd9e…`, lld-zig 2 `5202ee55…`, flang-zig 3 `00ea5ba4…`,
  flang-rt-zig 3 `2eadfdb0…`, llvm-openmp 3 `69e4fe62…`
  (SOURCE_DATE_EPOCH=1796601600). The whole chain took ~42 min per
  directory at CPU_COUNT=12 (flang ~13 min; was ~60 at the old -j2 cap);
  peak single compile 4.1 GB (flang lib/Lower OpenMP.cpp), free memory never
  under ~38 GB with both chains running.
- **Across hosts (2026-12-08):** commit 36d7d2d built on omega (rc,
  SOURCE_DATE_EPOCH = its commit time 1796692344) and by hosted CI (run
  47963500759, PR #2). llvm-zig linux-64: 6,645 of 6,646 members identical,
  every binary included; only `rendered_recipe.yaml` differed, by the build
  host's virtual packages (`__glibc=2.43` / `__archspec=cascadelake` on omega,
  `2.39` / `zen2` on the runner). The normalizer now drops their values
  (`- __glibc`, `- __archspec`, … for unix/linux/glibc/archspec/osx/win/
  cuda). Re-normalized with it, omega's and CI's llvm-zig are
  **byte-identical** (`e806b037…`). CI's normalize step adds ~20 min to the
  4-core linux-64 llvm-zig job (2 h 08 min vs 1 h 27 min).
- **macOS across hosts (2026-12-08):** commit 36d7d2d, llvm-zig osx-arm64 on
  omicron (macOS 26.4.1, M2) vs CI (macos-15, 15.8.2, M1): 787 of 6,642
  files differed. In `clang-format`, every byte before the code signature
  matched except the 16-byte `LC_UUID`; `__LINKEDIT` (the signature) was
  25,760 vs 48,160 bytes. Two causes, two fixes:
  1. zig 0.17.1's Mach-O UUID hashes the debug map (N_OSO = the input
     objects' absolute paths) even when the output is stripped later: the same
     object linked from two paths got two UUIDs (gamma test); with `-Wl,-S`
     the UUID is path-independent (and no build path is left). The unix
     shims pass `-Wl,-S` on osx link lines; `zig-ld64-dylib.sh` passes `-S`
     to ld64.lld.
  2. rattler-build re-signs every Mach-O file it rewrites with
     `/usr/bin/codesign -f -s -` (`macos/link.rs`), so the signature follows
     the host's macOS; `RATTLER_BUILD_BUILTIN_CODESIGN=1` switches to its
     built-in signer. Set in rb-stage.sh / .bat and the CI stage action.
  The omicron chain was stopped (lock released) to rerun with both fixes.
  **Correction to 2 (same day):** with `RATTLER_BUILD_BUILTIN_CODESIGN=1` the
  omicron llvm-zig test was killed (`llvm-config --version`: status 137);
  `codesign -v`: "invalid signature (code or signature have been modified)",
  flags `adhoc,linker-signed`, on llvm-config, clang-23, libLTO.dylib.
  rattler-build's built-in signer (`arwen_codesign` with `with_linker_signed`)
  wrote signatures macOS 26 rejects. Not `-Wl,-S` (a `-Wl,-S` test binary,
  and the same after `llvm-strip --strip-all`, verify and run). rattler-build
  relinked every binary ("Relinking …": it adds `$PREFIX/lib` as an rpath
  where none resolves there, and dedups rpaths) and so re-signed every one.
  Fix instead: **no relinking on osx** (`dynamic_linking: binary_relocation:
  ${{ not osx }}` in llvm/lld/flang-zig and both flang-rt outputs; linux
  renders unchanged, osx `false`). Our CMake builds already write
  `@loader_path` rpaths and `@rpath` install names, so each binary keeps the
  deterministic, valid signature from zig's linker / llvm-strip. New tripwire
  `scripts/check-macho-relocatable.py` (rb-stage.sh/.bat, CI stage action):
  fails on any LC_RPATH / LC_*DYLIB path that is not `@rpath/`,
  `@loader_path`, `@executable_path`, `/usr/lib/` or `/System/Library/`
  (CI's relinked osx-arm64 llvm-zig: 126 Mach-O files OK). The built-in
  signer setting is removed.
  **Lost run (same day):** the macOS-only dispatch (48050654662, 96d19b2)
  cancelled the six-target run on 3d31099 (48043161716): `build.yml`'s
  concurrency group was workflow + ref with `cancel-in-progress`. omega's and
  kappa's 3d31099 chains were stopped (kappa lock released). The group is now
  per run for dispatches (`github.run_id`) and per ref only for PR checks.
  **Tripwire caught the first unrelinked osx build** (omicron, a079456):
  126 llvm-zig binaries kept `LC_RPATH <build dir>/host_env_placehold…/lib`.
  The recipes set `-Wl,-rpath,${PREFIX}/lib` and `CMAKE_INSTALL_RPATH=
  ${PREFIX}/lib` on osx; rattler-build's relinking used to turn that into
  `@loader_path/…`. Now all four write `@loader_path/../lib` themselves
  (LLVM's own Apple default).
  **Fixed epoch per release:** the timestamp is no longer the commit time
  (every docs or workflow commit moved it, so local checks had to wait for
  a push). `scripts/build-alignment.json` `source_date_epoch` (1796688000,
  2026-12-08T00:00Z) is read by rb-stage.sh / .bat and the CI stage action
  unless SOURCE_DATE_EPOCH is set; an uncommitted tree built locally and the
  committed tree built by CI now give the same bytes.
  **Windows across hosts (a079456, kappa vs CI windows-2025):** llvm-zig
  win-64 differed in 809 of 6,644 files, all the same size. In `count.exe`
  20 bytes: the COFF `TimeDateStamp`, two debug-directory timestamps and the
  16-byte CodeView GUID. zig 0.17.1's PE linker writes different values on
  every link of the same objects (gamma test: `SOURCE_DATE_EPOCH`, `-g0`,
  `-Wl,--build-id=none` and `-Wl,/Brepro` do not help; `--no-insert-timestamp`
  and `/timestamp:` are "unsupported linker arg"); with `-s` two links are
  the same bytes. libs-zig-pixi's audit (same day, independently) found the
  cause: zig writes a .pdb next to the executable and hashes it into the
  COFF time, the CodeView GUID and the REPRO debug entry; their zig-toolchain
  build 4 adds `-s` to Windows exe and DLL links too (their decision D233). `zig-shim.zig` passes `-s` on Windows link lines (cc/c++
  without -c/-S/-E/-M/-MM/-fsyntax-only, target_platform win-*). Also
  kappa's GPU added `__cuda` / `__cuda_arch` virtual packages to the
  rendered recipe: the normalizer drops those lines.
  **macOS across hosts, second round (c5594e4, omicron vs CI run
  48073845100):** signatures and UUIDs now matched (sizes equal everywhere),
  668 of 6,642 llvm-zig files still differed:
  1. `include/clang/Config/config.h` `HOST_LINK_VERSION` "1266.8" vs
     "1167.5": clang's CMake runs the host's `ld -v` unless the cache value is
     set (it is the driver's default `-mlinker-version`). llvm-zig sets
     `-DHOST_LINK_VERSION=1167.5` on osx (the older of the two).
  2. every `.a`: the `__.SYMDEF SORTED` and member headers held the real
     mtime and the build user's uid (omicron 502, runner 501). LLVM's ar /
     ranlib are non-deterministic by default on Darwin only (Linux / Windows
     archives already matched). The `zig-ar` shim appends `D` to ar's
     operation word, `zig-ranlib` passes `-D`, on every platform (gamma test:
     two Darwin-format archives 2 s apart identical).
  **Third macOS round (c6892d4):** binaries now identical between omicron
  and CI; 659 llvm-zig files still differed, all static libraries, still
  with real mtimes and uids (502/501) in the member headers: the zig-ar `D`
  never ran. `llvm/CMakeLists.txt` includes `UseLibtool.cmake` when host and
  target are both Apple, which makes every static library with `xcrun
  libtool -static` instead of CMAKE_AR. New `zig-libtool` shim (all four
  build.sh; `-static`/`-no_warning_for_no_symbols` ignored, `-V` answered,
  then `zig ar qcsD --format=darwin`), passed as `-DCMAKE_LIBTOOL` on osx.
  gamma test: two archives 2 s apart identical, mtime 0 and uid 0.
  **Windows, second round (c6892d4, delta's win2025 VM vs CI windows-2025):**
  executables now identical except `llvm-config.exe`; 665 llvm-zig files
  still differed, mostly static libraries:
  1. every COFF object holds its own path in the CodeView `.debug$S`
     S_OBJNAME, even at `-g0`: zig compiles into
     `<SRC_DIR>/.zig-global-cache/tmp/<hash>-x.obj`, the hash following the
     host's paths. `-ffile-prefix-map` does not remap it; zig rejects
     `-gno-codeview`; `-gdwarf -g0` keeps it. `-Xclang -object-file-name=<x>`
     sets it: `zig-shim.zig` passes the `-o` basename on Windows compile
     lines (gamma test: objects from two dirs with two caches identical).
  2. `llvm-config.exe`: the BuildVariables.inc rewrite was only in build.sh;
     build.bat now runs `fix-llvm-config-paths.ps1` (same rewrite, three
     path spellings, fails if a build path is left).
  The VM chain was restarted on the working tree with both.
  **Fourth macOS round (87ac4fa):** archive headers now zero (zig-libtool
  works); 659 llvm-zig static libraries still differed by 2 bytes per
  object: the SDK version in each object's `LC_BUILD_VERSION` (26.4 on
  omicron, 15.5 on the CI runner). On Apple hosts CMake passes `-isysroot
  <host SDK>` (CMAKE_OSX_SYSROOT from xcrun) and clang records that SDK's
  version; a plain zig compile records none. `-Xclang -target-sdk-version=`
  overrides it in either argument position (omicron test). The unix shims
  add `-Xclang -target-sdk-version=${MACOSX_DEPLOYMENT_TARGET}` on osx
  compile lines. Executables already matched (the linker writes its own).
  Every recipe edit changes every package (info/recipe holds the recipe
  directory), so the cross-host proof needs all fixes in one commit.
  **linux-64 across hosts, complete (c6892d4, omega vs CI run 48168015166,
  epoch from build-alignment.json):** llvm-zig 2 `bcacbd96…`, lld-zig 2
  `57f7da59…`, flang-zig 3 `34bbb05c…` byte-identical as built.
  flang-rt-zig 3 and llvm-openmp 3 differed only in the order of the
  `finalized_cache_dependencies.*.resolved` package list (the same records;
  rattler-build's solver output order). The normalizer now sorts every
  `resolved:` list by `fn:`; re-normalized, both are identical too
  (`ba92b1f8…`, `2839e039…`). **All five linux-64 packages: same bytes from
  omega and from a GitHub runner.**
  **osx-arm64 across hosts (3660878, omicron vs CI run 48218859231):**
  llvm-zig: 6,642 of 6,643 files identical, binaries and static libraries
  included; the one difference was `info/recipe/fix-llvm-config-paths.ps1`
  with LF (omicron got a tar of the working tree) vs CRLF (CI's checkout;
  `.gitattributes` has `*.ps1 text eol=crlf`). A staging artifact, not a
  build difference: local builds must use `git archive <commit>`.
  **win-64 on delta's win2025 VM:** at CPU_COUNT=12 the guest hung during
  flang-rt-zig (clock frozen at 04:48, sshd and network silent, QEMU at
  ~600% with all 24 GB used): flang-rt compiles Fortran with flang.exe at
  -j CPU_COUNT with no memory cap, 2-4 GB per process. Stopped, reset to
  golden, rerun at CPU_COUNT=6 (packages lost). Open: give flang-rt's
  Fortran compiles a free-memory cap like flang-zig's (16 GB CI runners
  pass at 4 cores, so it bites only on wide, small-RAM hosts).
  **win-64 across hosts (3660878, delta VM at CPU_COUNT=6 vs CI run
  48218859231):** llvm-zig: every compiled file identical (6,640 of 6,645
  members); the VM rebuilt the same bytes as its first, lost run
  (`f4391f6d…`, at CPU_COUNT 12 and 6). The 5 differing files were recipe
  copies under `info/recipe/` (build.sh, recipe.yaml, variants.yaml,
  zig-ld64-dylib.sh, zig-shim.zig), larger on CI by their line counts: GitHub's
  Windows runners check out with `core.autocrlf=true`, LF -> CRLF for every
  text file without an `eol` attribute; the VM got `git archive` (LF).
  `.gitattributes` now pins `* text=auto eol=lf` (bat / ps1 stay CRLF); every
  file was already stored LF, so no content changes and the recipe
  directories, hence the packages, stay as in 3660878.
  **osx-arm64 across hosts (3660878, omicron from `git archive` vs CI run
  48218859231):** llvm-zig `a53fa7b8…`, lld-zig `595b57b3…`, flang-zig
  `9f93f430…` byte-identical as built; flang-rt-zig identical after the
  resolved-list sort (`ed498799…`). llvm-openmp differed only in
  `lib/libomp.dylib` (the one dylib linked by ld64.lld, zig-ld64-dylib.sh):
  its `LC_BUILD_VERSION` sdk (26.4 vs 15.5, from `xcrun --show-sdk-version`
  for `-platform_version`) and so its content-hash LC_UUID.
  zig-ld64-dylib.sh now passes the deployment floor as the SDK version.
  flang-rt-zig's build now caps its jobs at one per 3 GB free (build.sh /
  build.bat), after the VM hang.
  **Final round needed:** both edits change recipe directories, so the last
  proof is one commit built on all hosts (omega linux-64, omicron
  osx-arm64, delta VM win-64 vs one six-target CI run).
  **Final round d9d8b0e (CI run 48285866444):** llvm-zig byte-identical on
  all three platforms (linux-64 `35e342a2…` omega = CI, osx-arm64 `c4b03919…`
  omicron = CI, win-64 `90628f71…` delta VM = CI: Windows' first full match,
  after the `.gitattributes` fix). lld-zig differed on linux-64 and win-64,
  only in `rendered_recipe.yaml`: the build environment's libcurl resolved
  to 8.23.0 (omega, 11:26 UTC) vs 8.24.0 (CI, hours later): conda-forge
  published in between; 37 of 38 build-env packages equal, compiled files
  identical. Fix: every solve uses `--exclude-newer` = the release epoch
  (`source_date_epoch`, 2026-12-08T00:00:00Z) in rb-stage.sh / .bat and the CI
  stage action: the solver sees conda-forge as of that moment on every host
  and at any later time. Our own packages, stamped with that same epoch,
  still resolve (omega render test: llvm-zig zig_24129aa_2 from the local
  channel). One more round with this fix is the clean proof.
  Later in the same CI run: linux-64 flang-zig, flang-rt-zig, llvm-openmp
  and osx-arm64 lld-zig, flang-zig, flang-rt-zig differed only by that
  libcurl drift in `rendered_recipe.yaml`. osx-arm64 llvm-openmp's
  `libomp.dylib` still differed: SDK version now 11.0 on both, but its
  `LC_LOAD_DYLIB` recorded the host SDK's libSystem (current version 1356 on
  omicron vs 1351 on the runner), and ld64.lld's content-hash UUID followed.
  zig-ld64-dylib.sh now drops `-lSystem/-lc/-lm/-lpthread/-ldl` and links
  zig's bundled `lib/libc/darwin/libSystem.tbd` (the same on every host);
  validated by an omicron flang-rt-zig rebuild (libomp link + OpenMP tests).
  **Last round 1737f82 (CI run 48359843517, six targets green; 2026-12-10):
  14 of 15 cross-host comparisons byte-identical as built.** linux-64
  (omega = CI) and osx-arm64 (omicron = CI): all five packages (llvm-zig
  `07a58f77…` / `2c9d5c75…`, lld-zig `a84cbd47…` / `6cb4db34…`, flang-zig
  `b0cf432f…` / `0433f341…`, flang-rt-zig `8807ced7…` / `e1e86a51…`,
  llvm-openmp `47e2d174…` / `b288dd5d…`). win-64 (delta VM = CI): llvm-zig
  `79fb4681…`, lld-zig `d6f47fbc…`, flang-zig `9e759a41…`, llvm-openmp
  `a1147962…`. win-64 flang-rt-zig differed in 5 members, all MinGW CRT files
  that `extract-zig-crt.ps1` takes from zig's cache:
  1. `libgcc.a` (zig's compiler_rt.lib) and `libmsvcrt.a` (zigc.lib + UCRT
     import libraries): zig 0.17.1 compiles its Zig-language CRT parts on
     several threads, and the `__anon_<N>` symbol and section names differ
     on every run, in the same directory too (omega cross test,
     x86_64-windows-gnu: `zig cc` twice, both DIFF). `zig build-exe -j1
     -lc -fstrip` gives the same compiler_rt.lib and zigc.lib in every run
     and from any directory, with the same cache key as the recipe's
     `zig cc -s` link (`9364aa0e…` for compiler_rt). The archive member
     names also held the cache path (the build directory).
  2. `crtbegin.o` / `crtend.o` (empty objects compiled by the script): their
     CodeView held `%TEMP%\zigcrt-<guid>\empty.c`, the full cc1 command line
     with the build paths and `-source-date-epoch` = the build time.
  The C parts (crt2.o, libmingw32.a, the import libraries) already matched:
  the shim's `-s` on the harvest link strips them.
  Fix (`extract-zig-crt.ps1`): run `zig build-exe -j1` of the same program
  first and take compiler_rt.lib and zigc.lib from its link line; repack
  both with bare member names (`llvm-ar rcsD`, objects from the archive's
  cache directory); compile crtbegin.o / crtend.o with `-g0` from `$work`
  with relative names. **delta VM test (two flang-rt-zig builds, in
  D:\a\flang-pixi and D:\a\fp-second-directory):** flang-rt-zig `609e2753…`
  and llvm-openmp `fb431a76…` identical in both. The edit changes the
  flang-rt-zig recipe directory, so flang-rt-zig and llvm-openmp change on
  every target; llvm-zig, lld-zig and flang-zig do not. The push to delta's
  local channel (decision 7a) waits for a CI run with this fix.
  **bc2258d (the fix), decision 10a:** CI run 48489469134 (six targets).
  Local flang-rt-zig-only builds from `git archive bc2258d` on top of each
  host's 1737f82 llvm/lld/flang: linux-64 omega flang-rt-zig `11562955…`,
  llvm-openmp `40b4fe1b…`; osx-arm64 omicron `b6e4ebf5…`, `59730ac3…`;
  win-64 delta VM (above) `609e2753…`, `fb431a76…`.
  **rattler-build's staging cache ignores recipe scripts:** the first omega
  run restored `o/build_cache/staging_<key>` from the 1737f82 build, because
  the key did not change when `extract-zig-crt.ps1` (a file next to
  recipe.yaml) did. Here that was harmless (the script runs only on
  Windows, and a fresh build after deleting `o/build_cache` gave the same
  bytes), but a local rerun after editing build.sh / build.bat or a helper
  script must delete `<RB_OUT>/build_cache` first, or it may package stale
  objects. CI starts without a cache.
  **bc2258d result (CI run 48489469134 green, 2026-12-11): 13 of 15
  identical.** linux-64 and osx-arm64: all five packages = CI (the hashes
  above). win-64 llvm-zig, lld-zig, flang-zig = CI. win-64 flang-rt-zig and
  llvm-openmp differed:
  1. `libgcc.a` / `libmsvcrt.a`: the `-j1` build never compiled. zig's cache
     key does not include `-j`, and the CMake build before the script had
     already put a multi-threaded compiler_rt / zigc in the shared cache under
     the same key (`9364aa0e…`), so `build-exe -j1` reused it. The
     multi-threaded `__anon_<N>` values are stable per host but follow its CPU
     count: VM (12 vCPU) `603991779`, CI runner (4) `268447459`, same low bits
     (12003). omega, `taskset` 1 / 4 / 12 CPUs: `-j1` gives `__anon_5869` and
     the same bytes each time; `-j4` gives `536885899` (<= 4 CPUs) or
     `268447459` (12). The earlier omega tests used empty caches, so they
     missed it. Fix (`extract-zig-crt.ps1`, branch fix/win-crt-private-cache):
     the `-j1` build runs with `ZIG_GLOBAL_CACHE_DIR` / `ZIG_LOCAL_CACHE_DIR` =
     an empty `$work\zc`. delta VM build with the fix: libgcc.a's anon
     names are single-thread values (`__anon_10530`, ...), member
     `compiler_rt_zcu.obj`; flang-rt-zig `7d8a2e1a…`, llvm-openmp `7d1768ba…`.
  2. `info/recipe/rendered_recipe.yaml` (both packages): 4 missing
     `indexed_timestamp` lines in the VM's copy, an artifact of the VM test
     setup (the channel rebuilt from saved packages with
     `publish-crossbuilt.py`, no output-dir index). The fixed VM run indexes
     its `o\` like a chain and has them.
  Also from r-zig-pixi (2026-12-11, both zigs at 0.17.1): `--exclude-libs` is
  rejected by both zigs, and the shared-libc++ trigger in docs/16 D1 is
  outdated; see docs/16 §3e. flang-pixi's zig inventory for the cross-repo
  register (84 rows, FP-1..84):
  `/data/gamma/luciorq/workspaces/temp/flang-pixi-repro/sync/flang-pixi-inventory.md`.
  **9d39064 result (CI run 48815756463, attempt 2 after an osx-64
  llvm-zig timeout; all builds and smoke green, 2026-12-12): 0 of 15
  identical, every payload identical.** Local 9d39064 flang-rt-zig builds:
  omega `2f81079e…` / `b3f3affd…`, omicron `3d04f41e…` / `3d123f04…`.
  Member by member against omega, omicron, the delta VM and the bc2258d CI,
  every payload file and `info/paths.json` match on linux-64, osx-arm64 and
  win-64; only `info/recipe/rendered_recipe.yaml` differs (and the recipe
  copy of `extract-zig-crt.ps1`, expected). **conda-forge patched the
  repodata of build-env packages after our earlier solves:** it added
  `license_family` to libnghttp2-1.71.0 `hc5e5977_1` (linux-64) and
  `hf8569fa_1` (osx-arm64), and to vc-14.5 `h17caf24_46`,
  vs2022_win-64-19.44.35207 `h549d598_46` and vs_win-64-2022.14
  `h549d598_46` (win-64). rattler-build copies each resolved record from the
  current repodata into the `resolved:` lists; `--exclude-newer` filters by
  upload time but does not freeze patches. The changed llvm-zig hash then
  appears in every later stage's records, so all 15 differ. Nothing pushed
  (decision 10a).
  **Fix (decision 11a, agreed with r-zig-pixi and libs-zig-pixi as a shared
  M-10 row):** `canonicalize-conda.py` reduces each resolved record to name,
  version, build, build_number, subdir, fn, channel, sha256, md5, size
  (`url` is channel + subdir + fn in all records, and mirror-dependent).
  sha256 stays, so a different solver pick still differs. Tested on the 15
  rendered recipes of both runs: llvm-zig byte-equal on all three subdirs,
  later stages equal with upstream hashes masked, idempotent. Open limit
  (register): a depends patch can change the solver's pick; only a
  repodata snapshot guards that. Verification per 10a needs a full chain
  on each host, because the rule changes all 15 packages.
  **4302f08 result (decision 11a, 2026-12-12): 15 of 15 identical.** CI
  run 48957478115 (six targets, all builds and smoke green; osx-64
  llvm-zig 5 h 17 min, inside the 355-min limit) against full chains from
  `git archive 4302f08`: omega linux-64 (09:25-10:06 UTC), omicron
  osx-arm64 (mac-stage.sh), delta win2025 VM win-64 (CPU_COUNT=6,
  09:30-11:41 UTC). llvm-zig `742f20cb…` / `1ae6dfd2…` / `3190c8cf…`;
  flang-rt-zig `e639aa77…` / `451b7321…` / `f372442f…`; llvm-openmp
  `fd2bf64d…` / `a950a2e1…` / `693f8960…` (linux-64 / osx-arm64 / win-64).
  The 15 hashes are the canonicalizer vectors in zig-toolchain-core
  (`tools/canonicalize-conda/flang-vectors.tsv`). The 24 non-llvm files
  of this run go to delta's local universe channel (decision 7a).
  **Pushed 2026-12-12** (`rz-push.sh add flang`, 24 files, index 899):
  build strings linux-64 `zig_89e26e6`, linux-aarch64 `zig_9514942`,
  osx-64 `zig_b1f408d`, osx-arm64 `zig_305a1c2`, win-64 `zig_2c0d875`,
  win-arm64 `zig_6573887` (lld-zig `_2`, the others `_3`); llvm-zig not
  uploaded. r-zig-pixi tests them with a dev lock against delta (Fortran
  tests and a package build on win-64, win-arm64 and macOS) before any
  publish. f2f1e87 (the canonicalizer refuses a `--map` whose OLD is only
  separators, found by libs' Zig port) changes no package bytes.
- Earlier whole-chain runs (before 5-7): built in
  `~/flang-pixi-scratch/rc` and independently in `rc2-other-dir` on omega
  (running); then `rebuild` of each rc package, and a file-by-file compare of
  rc vs rc2.

**Not covered yet:** macOS, Windows, `-g` (flang has no
`-fdebug-prefix-map`; DWARF comp_dir is the cwd), absolute source names.

---

## 2026-12-07 — flang embeds the absolute source path in objects (reproducibility; r-zig F64 (6)); no option, workaround via a fixed logical cwd

**Asked by** r-zig-pixi's just-works lane (mvtnorm.so differed between two
`R CMD INSTALL` runs, which unpack into random temp dirs). Measured on
gamma with flang-zig 23.1.5 `_2` (linux-64), `flang -O2 -fpic -c t.f`.

- The object holds `<logical cwd>/<name as typed>` as a `_QQclX<md5>`
  constant: the source file the runtime reports for I/O errors and STOP
  (loaded before `_FortranAioBeginExternalListOutput`, `_FortranAStopStatement`).
  The md5 symbol name changes with the path.
- The driver passes the name as typed (`-###`: `"t.f"`); the frontend makes
  it absolute. Symlinks are kept (logical cwd); `$PWD` is honoured when it
  names the same directory.
- No option: `-help-hidden` / `-fc1 -help` list no prefix-map, file-reference
  or working-dir flag; `-ffile-prefix-map`, `-fdebug-prefix-map` and
  `-fmacro-prefix-map` are "unknown argument". A `# 1 "t.f"` line marker and
  stdin (`<cwd>/<stdin>`) don't help.
- **Workaround:** fix the logical cwd. Two physical dirs compiled through one
  symlink gave byte-identical objects; `PWD=/fixed` (a link to the build dir)
  embeds `/fixed/t.f`.
- An upstream gap in LLVM flang (no `-ffile-prefix-map` equivalent); not
  reported, the user decides. Not checked: `-g` builds, other platforms.
- r-zig's follow-up (F68, omega, six packages): the symlink does not carry
  through a whole `R CMD INSTALL`. R changes directory itself and make starts
  the compiler without a `PWD` naming the link, so mvtnorm.so holds the real
  path. It would take zig-fc itself setting `PWD`, and that covers Fortran
  only.

---

## 2026-12-07 — next_release PUBLISHED: lld-zig 1 / flang-zig 2 / flang-rt-zig 2 / llvm-openmp 2 (upstream zig 0.17.1) on all six subdirs

**Decision (user, 3a):** PR #1 merged; publish the local E6 files for five
subdirs (build strings identical to hosted CI's) and CI's native, tested
linux-aarch64 set (run 47714788268 artifact `channel-linux-aarch64`) in
place of E6's cross-built one.

**Ran (gamma):** upload set assembled in
`/data/gamma/luciorq/workspaces/temp/flang-pixi-e6/upload/` (24 files, no
llvm-zig; each file's `info/index.json` checked: subdir, version 23.1.5,
build numbers 1/2/2/2, `zig_` string), then
`pixi run rattler-build -v upload prefix --channel universe --skip-existing upload/*/*.conda`
(rattler-build 0.80.0, `~/.rattler` key).

**Verified:** GraphQL lists all 24 on their platforms, none hidden or
quarantined (54 variants checked); llvm-zig absent;
`check-build-alignment.py`: OK (lld _1, flang/flang-rt/llvm-openmp _2 on all
six); `prune-universe.py` dry run: **delete (0)**.

**Config:** `scripts/build-alignment.json`: `release` = lld 1 / flang 2 /
flang-rt 2 / llvm-openmp 2; `next_release` emptied; `retain` 23.1.5 gains
flang-zig 1 (the fold-fix release, consumed by r-zig-pixi build 16), so the
retained set is lld 0, flang-zig 0 and 1, flang-rt 1, llvm-openmp 1.

**Local channel (delta):** E6's four cross-built linux-aarch64 files
removed (`rz-push.sh rm`); `rz-push.sh sync`: 24 new, 20 local builds
replaced by the published files; flang has no local builds left there.

**Native validation:** `test.yml` against universe, run 47794281403:
**green on all six runners**, and its log shows every runner installed the
new set (lld `_1`, flang / flang-rt / llvm-openmp `_2`, linux-aarch64 with
the CI strings). Peers r-zig-pixi and libs-zig-pixi told; r-zig-pixi
confirmed its build 15 pins lld 0 / flang 0 / flang-rt 1 / llvm-openmp 1 at
run time (all retained) and build 16's branch pins flang-zig 1 until its
next relock.

---

## 2026-12-07 — first full hosted CI build: next_release on all six subdirs, GREEN (PR #1)

**Ran:** `gh workflow run build.yml --ref feat/upstream-zig -f targets=linux-64,linux-aarch64,osx-64,osx-arm64,win-64,win-arm64 -f publish=false`
(run 47714788268, commit 67574df, GitHub-hosted 4-core runners). First
full hosted build ever; the only earlier `build.yml` run was cancelled.

**Result:** PASS, every job: census ×6, llvm/lld/flang/flang-rt ×5
native, win-arm64 cross ×4, smoke ×6 (win-arm64 smoke on windows-11-arm).
Wall clock 10 h 11 min (23:12 → 09:23 UTC).

| stage | linux-64 | linux-aarch64 | osx-64 | osx-arm64 | win-64 | win-arm64 (cross) |
|---|---|---|---|---|---|---|
| llvm-zig | 87 | 43 | 196 | 76 | 144 | 80 |
| lld-zig | 10 | 5 | 13 | 9 | 13 | 14 |
| flang-zig | 54 | 61 | 117 | 87 | 49 | 90 |
| flang-rt-zig | 7 | 7 | 21 | 12 | 35 | 37 |

(minutes; the 355-min job cap was never close: the worst is osx-64
llvm-zig at 196 min on macos-15-intel.)

**Build strings:** identical to the local E6 builds on five subdirs. linux-aarch64
differs, as expected: CI builds it natively on ubuntu-24.04-arm (and runs its
tests), E6 cross-built it from linux-64, and the hash covers the build
platform. CI linux-aarch64: llvm-zig `zig_d27439d_1`, lld-zig `zig_9514942_1`,
flang-zig `zig_8331375_2`, flang-rt-zig / llvm-openmp `zig_9514942_2`.
The run's `channel-<subdir>` artifacts hold all 30 packages (0.8–1.5 GB each).

**Two workflow bugs fixed on the way** (both older than the PR):
- census `hardware` step called `wmic`, gone from the windows-2025 and
  windows-11-arm images (exit 127) → PowerShell `Get-CimInstance`, non-fatal
  (67574df).
- the llvm job's skip test compared the matrix with `'{"include":[]}'`, but
  `json.dumps` writes `{"include": []}`; every PR run got an llvm job with an
  empty matrix and failed → new plan output `has_native` (2848f00). PR #1's
  checks are green with it (run 47718282009).

**Open for the user:** which linux-aarch64 set to publish: CI's native,
tested one (recommended) or E6's cross-built one already in delta's local
channel. Publishing itself still waits for the user's word.

---

## 2026-12-06 — Unified plan across r-zig-pixi, libs-zig-pixi and flang-pixi (decisions for flang)

The user approved a unified plan for the three repositories on 2026-12-06
("Perfect, go for it with recommended! Make sure everyone is aligned!"),
in the r-zig just-works session, which relayed it here. Record: r-zig-pixi
`.github/devdocs/feat-just-works/PLAN.md`, section "Unified plan across
the repositories (approved 2026-12-06)", decision rows P25–P42. What binds
flang-pixi:

- **P25 (2026-12-05):** leave conda-forge in three cuts — (1) libraries,
  (2) shell tools, (3) compilers (zig from upstream, flang from here).
  flang's packages already have no conda-forge run dependency (only the
  `__glibc` / `__osx` virtual packages). Whether cut 3 also covers build
  time (cmake, ninja, python, the linux sysroot via `stdlib('c')`;
  docs/18 §6.3) is not settled.
- **P28 + P38:** development on upstream zig; conda-forge zig checked once
  per wave. **flang's next release (`next_release`: lld-zig 1, flang-zig 2,
  flang-rt-zig 2, llvm-openmp 2, llvm-zig 1) is built with upstream zig**
  (docs/19 §6, refreshed for 0.17 first). Answers RESTART item 3 / docs/10
  Next actions 3. Both zigs must keep working until cut 3.
- **P29 + P39:** rattler-build only at publish, a Zig packer in
  development — **not for flang-pixi for now** (r-zig first, libs later).
- **P40:** wave 17 ("one R, no conda-forge library") contains this
  repository's next release: built on omega (linux), omicron (macOS) and
  kappa (Windows) in windows agreed with the other sessions; each subdir
  goes to the local universe channel on delta as its recipe tests pass;
  r-zig moves its pins to flang-zig / flang-rt-zig `*_2`, llvm-openmp
  `zig_*_2`, lld-zig `*_1`.
- **P41:** decisions that bind more than one repository go to the r-zig
  just-works session, which records and relays them.
- **P42:** cut 2 (shell tools) is wave 18; nothing for flang.

Still open with the user (flang's own) — **(the first item withdrawn
2026-12-06: llvm-zig has built `X86;AArch64` on every subdir since
2026-08-27 (variants.yaml; b1's win-64 log), and the published linux-64
flang `_1` emits aarch64 objects (`flang -fc1 -triple
aarch64-unknown-linux-gnu` → ELF ARM aarch64), so there is nothing to
measure; the premise came from build.sh's `Native` fallback, which the
variant always overrides)**: the measurement of a linux-64
llvm-zig with `LLVM_TARGETS_TO_BUILD="X86;AArch64"` plus one flang-zig
(throwaway, ~2 h on omega) before the long build, for cross-building
linux-aarch64 packages from linux-64 (r-zig P14, wave 18); O2 (osx-arm64
parity vs CRAN's flang 23, after the release); O3 (replace the never-run
`build.yml` with the local channel + `test.yml`).

Order of work: docs/19 §6 refresh for zig 0.17 → the measurement menu →
`next_release`.

**Working mode (user, 2026-12-06, relayed as P43):** "Iterate locally,
propose stacked PR, do not stop waiting for if in doubt, create different
work trees or branches if needed for exploring different venues and ideas.
Take notes of every decision and why it works or not. … Do not wait on CI,
itrate locally until satisfied with the results." Local builds and recipe
tests are the loop; alternatives go to worktrees; every result is noted
here. Commits, pushes, PRs and publishes stay the user's.

**docs/19 §6a written (2026-12-06):** the upstream-zig plan for 0.17.1 —
zig source and pins, what replaces each conda activation variable, three
shim options (CMake compiler arguments / our own shims / libs'
zig-toolchain, try in that order), both zigs via a `zig_source` variant,
what is dropped and kept, risks (Windows CRT patches first), experiments
E1–E6. **E1 done:** rattler-build does not unpack a `.whl` source (nor with
`file_name: *.zip`); it unpacks the ziglang.org `.tar.xz` (top dir
stripped, `zig version` 0.17.1). The archive's `zig` is byte-identical to
r-zig's PyPI wheel; `lib/` differs by one FreeBSD header the wheel lacks.
So the recipes take the ziglang.org archives.

**E2 passed (2026-12-06, omega at nice 19, branch `feat/upstream-zig`):**
flang-rt-zig 23.1.5 linux-64 built with upstream zig 0.17.1 (ziglang.org
archive as a second `source:` entry, `zig_source: upstream` variant, sh shims
per docs/19 §6a.3 B, no conda zig in the build env, no `ZIG_LIB_DIR`
mirror). Both outputs (flang-rt-zig, llvm-openmp; `zig_89e26e6_1`,
throwaway) pass every recipe test incl. OpenMP; load-dep allowlist OK (124
ELF files, glibc + loader only, so libc++ is static without the mirror);
glibc ceiling 2.17; stdlib floor OK. Against the published
`zig_4a37d76_1`: identical file list (the only extra files are the new DLL
test sources); the compiler-rt builtins archive has the same 173 objects,
each ~100 bytes smaller (uniform: the compiler's producer string, docs/19
§6; disassembly not diffed). One non-fatal CMake warning: compiler-rt's
`<cc> --target=x86_64-linux-gnu.2.17 -print-target-triple` fails on
upstream zig ("version '.2.17' in target triple … is invalid"), so it uses
the triple as given — no layout change (the file lists match). Log:
`/data/gamma/luciorq/workspaces/temp/flang-pixi-e2-flang-rt-linux64.log.gz`.

**Windows shim (2026-12-06, branch `feat/upstream-zig`):** docs/19 §6a.3
option B as a Zig program, `zig-shim.zig` (one per recipe dir). build.bat
compiles it with the upstream zig (`zig build-exe -O ReleaseSafe`) and
copies it as `zig-{cc,c++,ar,ranlib,rc}.exe` next to `zig.exe`; the tool is
the shim's own name after `zig-`. cc/c++ get `-mcpu=baseline` and `-target
%ZIG_SHIM_TARGET%` unless given; the exit code passes through. Why a Zig
program and not (A) compiler-with-arguments: build.bat, extract-zig-crt.ps1
and CMake all take one executable path in `ZIG_CC`, and a `.cmd` is not an
executable to CMake or `cmd /c "..."` quoting. Written against zig 0.17.1's
std (`std.process.Init`, `std.process.spawn`), cross-built from gamma for
x86_64-windows-gnu and unit-tested natively on linux with a stub zig.

**Unix shim, second form (2026-12-06):** the sh shim became a bash shim
that also rewrites a conda-form macOS target (`*-apple-darwin*`, which
CMAKE_*_COMPILER_TARGET carries for compiler-rt) into `$ZIG_SHIM_TARGET`
(`aarch64-macos.<floor>-none`), the generalization of flang-rt-zig's
macOS rewrite wrapper (docs/16 D4). llvm-zig, lld-zig and flang-zig pass the
conda triple straight to the compiler on macOS, and plain zig would target
the build host's macOS (D2); the shim keeps the floor for all four. The
same block was ported to llvm-zig, lld-zig and flang-zig (build.sh,
build.bat, recipe.yaml source list and `zig_source == "conda"` deps,
variants.yaml), with build numbers at `next_release` (llvm 1, lld 1, flang
2, flang-rt 2). Unit-tested with a stub zig; not yet built.

**Launching on kappa without schtasks (2026-12-06):** `Start-Process` from
an ssh session dies when ssh exits (OpenSSH closes the session's job
object; E4's first launch stopped after one log line). WMI
`Win32_Process.Create` (parent WmiPrvSE) survives, with
`PriorityClass=16384` (BelowNormal).

**E3 try 1 (2026-12-06, omicron):** failed in 2 min fetching the LLVM
tarball from GitHub (3 retries), a transient network error; curl fetched
it at ~1.5 MB/s right after. Requeued on `~/rz/heavy.lock`.

**E3 tries 1–6: the real cause was LuLu, not the network** (found 2026-12-06
after the user pointed at it). omicron's LuLu allows network only to
binaries under `~/.pixi/*` and `~/rz/*` (per executable path; /usr/bin
tools pass), and `~/fp-e3/repo/.pixi/.../rattler-build` was outside both, so
every download and solve failed (DNS errors, resets, "Request failed")
while curl worked, and each try raised an alert on the user's screen. **User
decision:** flang's omicron work runs under `~/rz/flang-<run>/` (r-zig's
Allow rule), with the repo, its `.pixi`, the caches, TMPDIR and RB_OUT inside,
and no network retry loops there. The notes below on IPv6 and the cache seed
stay true, but are secondary.

**E3 tries 2 and 3: omicron also has no working IPv6** (`curl -6` fails, `curl
-4` works). curl falls back to IPv4; rattler-build 0.80's HTTP client does
not, so every rattler-build download on omicron fails ("Request failed
after 3 retries"; GitHub on try 2, ziglang.org on try 3), while pixi's
solves worked. Host settings left alone. Workaround: seed rattler-build's
`src_cache` from another host. The cache key depends only on URL + sha256
(kappa's LLVM key `3d45d3f9e58c754c` was a hit on omicron); copy
`<key>_<file>` plus `.metadata/<key>.json` with `lock_file` rewritten and
`extracted_path: null`. The macOS zig archive was fetched for the seed by a
throwaway recipe on gamma (key `af1aa58f647aa836`).
Caveat found on try 7: with `extracted_path: null` rattler-build copied the
zig archive into `zig-upstream/` without unpacking it, so build.sh found no
`zig-upstream/zig`. A seed needs the `<key>_extracted/` dir too; inside
`~/rz` it is not needed at all (try 8 fetched normally, via
`scripts/mac-stage.sh`).

**E4 try 1 (kappa): `libomp.rc` failed, `windres` not found.** conda's zig
activation on Windows also exports `ZIG_RC_CMAKE` (the forward-slash path
build.bat hands to `-DCMAKE_RC_COMPILER`); without it CMake falls back to
`windres`. The upstream block now sets `ZIG_RC_CMAKE` to the `zig-rc.exe`
shim in all four build.bat files. An audit of every `%ZIG_*%` /
`$env:ZIG_*` the Windows scripts read found no other activation-only
variable.

**Compatibility with r-zig-pixi and libs-zig-pixi (checked 2026-12-06,
user request):** rzig (`zigbuild/tools/rzig/compiler.zig`, `floors.zig`)
and libs' `zig-toolchain` (`toolchain/src/flags.zig`, `target.zig`) both
pass `-mcpu=baseline -fno-sanitize=undefined` and the same targets (glibc
2.17; `<arch>-windows-gnu`; macOS floor 13.0 in rzig). Our shims had no
`-fno-sanitize=undefined`, so both shims now add it first (a later
`-fsanitize=` still wins). It changes nothing in an optimized CMake build;
it guards against `__ubsan_*` references in archives r-zig and libs link.
Our macOS floor 11.0 is below rzig's 13.0, so our archives link into its
builds. The zig is the same 0.17.1 release (r-zig: PyPI wheel, same bytes,
docs/19 §6a.1). The conda path (`zig_source=conda`, the once-per-wave
check) moved from 0.17.0 to conda-forge 0.17.1, the version libs-zig-pixi
releases with, so the check and the release use one zig version. The shims
exist only at build time in `$SRC_DIR`; no package ships one, so nothing
changes for consumers.

**E4 try 2 (kappa, 2026-12-06): the build passes under upstream zig; one test
fails.** hello, modules and the three OpenMP tests compile and run. The new
Fortran DLL test fails with `lld: error: unable to find library -lgcc_s`.
This is a gap in the dllcrt2 fix (main 9182549), not an upstream-zig
effect. Fixed on `feat/upstream-zig`: extract-zig-crt.ps1 adds an empty
`libgcc_s.a`, and a recipe test checks it ships.

**E4 passed (kappa, 2026-12-06, try 3):** flang-rt-zig + llvm-openmp
23.1.5 win-64 built with upstream zig 0.17.1 (the ziglang.org zip,
`zig-shim.zig` built at build time and copied once per tool,
`ZIG_RC_CMAKE` set, empty `libgcc_s.a`), against the llvm-zig `zig_fa525d2_0`
that b1 used, repacked from kappa's rattler cache, and flang-zig `_1` from
universe. `zig_2c0d875_2` throwaway, never pushed. Every recipe test
passes: hello, modules, the three OpenMP tests, and the Fortran DLL test
(`flang -shared` + import library + `dll_main.exe` → "DLL call ok"). Stdlib
floor OK. Checks on the outputs (gamma
`/data/gamma/luciorq/workspaces/temp/flang-pixi-e4/`):
- no `__ubsan_*` reference in any file;
- the only `zig-upstream` strings are debug-info source paths in the
  harvested MinGW CRT objects, the same kind the published `_1` carries
  for conda's `Library\lib\zig` (the CRT is zig's, compiled on demand);
- no shim path anywhere outside `info/recipe`.
So D8 risk 1 (the feedstock's mingw-w64 patches, docs/19 §6a.6) did not
bite flang-rt; llvm-zig and flang-zig (C++-heavy, larger CRT surface) are
still to be built upstream on Windows.

**E3 try 8 (omicron, 2026-12-06): the build passes; the libomp tripwire
fails** with `libomp.dylib exports ___dso_handle (docs/16 §3d)`. Cause:
conda's zig honours `-fuse-ld=lld` on Mach-O (D7 patch), and our libomp
link relies on that. Upstream zig ignores the flag, and its own Mach-O
linker makes `___dso_handle` global (docs/12 §8: `N_EXT` without
`N_PEXT`). No zig flag hides it (`-unexported_symbol` is rejected,
`-exported_symbols_list` is ignored). **Decision:** emulate D7 in the shim.
A macOS dylib link that carries `-fuse-ld=lld` goes to
`zig-ld64-dylib.sh` (a recipe file, like `zig-shim.zig`), which translates
the driver line into an `ld64.lld` call (lld-zig is already in the build
env through flang-zig) and adds zig's compiler_rt, built once from the
same zig's `lib/compiler_rt.zig`: libSystem lacks `___divsc3` and
`___divdc3`, which libomp's complex atomics use. Checked by relinking E3's
own libomp objects: 1,649 exports (the conda build's count; the only two
removed are `___dso_handle` and `__mh_dylib_header`), minos 11.0, libSystem
only. Only libomp passes `-fuse-ld=lld`; every other dylib link is
unchanged.

**E3 passed (omicron, 2026-12-06, try 10, ~5 min):** flang-rt-zig +
llvm-openmp 23.1.5 osx-arm64 built with upstream zig 0.17.1 from
`~/rz/flang-e3` via `scripts/mac-stage.sh` (no LuLu alert), against
flang-zig `_1` from universe and the b1 llvm-zig `zig_318c1d0_0`.
`zig_305a1c2_2` is a throwaway and was never pushed. All recipe tests pass. Load-dep
allowlist OK (679 Mach-O files, libSystem only, minos ≤ 11.0); the runtime
tripwire passes (static-only, symbols hidden); the libomp tripwire passes (1,649
exports, no `___dso_handle`, no C++ runtime exports); stdlib floor 11.0.
Try 9 had passed too, but its libomp carried debug-map stabs naming the
build-time compiler_rt archive. `zig-ld64-dylib.sh` now builds compiler_rt
with `-fstrip`, and try 10 has none. The remaining work-dir strings are
`__FILE__` paths from runtime assertions, which every build has (the
published ones name their own work dir). No `__ubsan_*` anywhere. The
macOS triple rewrite of flang-rt-zig's build.sh still runs; the shim's own
darwin rewrite makes it redundant, but it is left in place until the
release builds pass (docs/19 §6a.5).

**Shim design sent to the sister sessions (2026-12-06, user request):** to the
just-works lane for the P41 relay (recorded there as F49), to r-zig-pixi-ed
and to libs-zig-pixi.
r-zig confirmed that none of its build 16 trees (wave A PR #62, waves B, C
and T9, uncommitted work included) reads our `zig-toolchain.txt`, so its
format may change. They noted: the `zig_source` variant, the macOS floor
11.0, the unchanged release numbers, that a clean-env `flang -shared` works
only from flang-rt-zig 2, and the `___dso_handle` export on upstream-zig
dylibs, which they check for R's dylibs in wave C.

**E6, win-64 llvm-zig with upstream zig: passed (kappa, 2026-12-06, 3 h 15
min at BelowNormal, CPU_COUNT=8).** `llvm-zig-23.1.5-zig_3562d37_1` (1.19 GB,
X86;AArch64, local only, never pushed; `next_release` llvm-zig 1).
- Load-dep allowlist OK: 144 PE files import only OS DLLs and UCRT
  api-sets, so no libwinpthread, VCRUNTIME or libc++ DLL.
- All recipe tests pass; stdlib floor OK.

The feedstock's mingw-w64 CRT patches (docs/16 D8, docs/19 §6a.6 risk 1)
were not needed for LLVM's C++ either. Disk: C: fell to 4.6 GB free while
rattler-build packaged the ~5 GB install next to the CMake build tree,
below the 15 GB r-zig asked to keep. Fixed by hand (deleted my build tree
and unpacked source; back to 31.6 GB), and llvm-zig's build.bat now drops
`build\` right after `cmake --install` (nothing later reads it).

**E6 full chains started (2026-12-06, on r-zig-pixi's go for all three
hosts):**
- **kappa:** win-64 lld-zig → flang-zig → flang-rt-zig on the llvm-zig 1
  above (`C:\Users\admin\fp4`, WMI, idle priority, `rz-b15-heavy.lock`;
  the watcher alerts below 16 GB free). win-arm64 cross follows.
- **omega:** `~/flang-pixi-scratch/e6`, nice 19, CPU_COUNT=32 (r-zig pins
  its wave C to cores 80-103), private caches. Order: llvm, lld, flang,
  flang-rt for linux-64, then the same for the linux-aarch64 cross.
- **omicron:** `~/rz/flang-e6` through `scripts/mac-stage.sh`. Each stage
  takes `~/rz/heavy.lock` and releases it, so r-zig's wave C and its
  bind-check shard can run between stages. Order: osx-arm64 ×4, then
  osx-64 ×4 under Rosetta. E3's source and package caches were moved in,
  and `~/rz/flang-e3` is gone; its logs are in gamma
  `temp/flang-pixi-e3-omicron-logs`.

**E6 omega try 1 failed (llvm-zig linux-64, 10 min in):** upstream zig
rejects `--exclude-libs` ("unsupported linker arg"). MLIR adds it on Linux
to `libmlir_apfloat_wrappers`, `mlir_async_runtime`, MLIR-C and
mlir-runner. conda's zig dropped it silently: llvm-zig 0's
`libmlir_apfloat_wrappers.so` exports 2,336 symbols (2,276 LLVM), and
`libmlir_async_runtime.so` exports 2,379 (2,315 LLVM). **Decision:** the
unix shims (all four recipes) drop it in the three spellings CMake emits:
`-Wl,--exclude-libs,X`, `-Wl,-exclude-libs,X` and `-Xlinker
--exclude-libs -Xlinker X`. That matches the published behaviour; hiding
these symbols would be a separate change. Tested on a fake zig, then
omega restarted. Only Linux is affected, so the macOS and Windows chains
already running keep going. r-zig was told, for its shims.

**omicron, llvm-zig osx-arm64 passed** (`zig_8dd7457_1`, 26 min, all
tests, stdlib floor 11.0). The chain re-took `~/rz/heavy.lock` in the same
second it released it, so r-zig never got a turn.
**Decision:** `mac-stage.sh` now sleeps 360 s (`FLANG_PIXI_LOCK_GAP`; r-zig asked for 6 min because its agents poll every 5 min)
before queuing. Lesson from updating it on omicron: never overwrite a
script a running bash is executing. bash reads it by offset, so install
the new version under a new name and `mv` it into place; the running
copy keeps the old inode.

**kappa: flang-zig win-64 passed** (`zig_23b936f_2`; lld-zig
`zig_2c0d875_1` before it). C: dipped to 7 GB free during flang-zig's
packaging and tests, again with the CMake build tree still in place.
Afterwards it was back at 24.6 GB. **Decision:** flang-zig's build.bat
drops `build\` after install, like llvm-zig's. A stale E4 test dir and a
duplicate llvm-zig output were deleted. Before the win-arm64 chain, the
11 GB package cache (`fp4\rcache`) is cleared as well.

**E6 results: all six subdirs built with upstream zig 0.17.1 (native
subdirs pass every recipe test; every subdir has stdlib floor OK):**

| subdir | llvm-zig 1 | lld-zig 1 | flang-zig 2 | flang-rt-zig 2 / llvm-openmp 2 |
|---|---|---|---|---|
| linux-64 (omega, 13:01–14:27Z) | `zig_24129aa_1` | `zig_89e26e6_1` | `zig_7bf36c0_2` | `zig_89e26e6_2` (floor 2.17) |
| win-64 (kappa) | `zig_3562d37_1` | `zig_2c0d875_1` | `zig_23b936f_2` | `zig_2c0d875_2` |
| osx-arm64 (omicron) | `zig_8dd7457_1` | `zig_305a1c2_1` | `zig_b90f9a9_2` | `zig_305a1c2_2` (libomp 1,649 exports, no `___dso_handle`; floor 11.0) |
| linux-aarch64 (omega, cross, tests skipped, 14:27–15:56Z) | `zig_133fd16_1` | `zig_0088a70_1` | `zig_8e28fb7_2` | `zig_0088a70_2` (floor 2.17) |
| osx-64 (omicron, Rosetta, native tests) | `zig_f3ff05c_1` | `zig_b1f408d_1` | `zig_d2df891_2` | `zig_b1f408d_2` (libomp tripwire OK, 1,768 exports; floor 11.0) |
| win-arm64 (kappa, cross, tests skipped) | `zig_3821654_1` | `zig_6573887_1` | `zig_9b7c308_2` | `zig_6573887_2` (load-dep allowlist OK) |

win-64 chain ended `E6C-RESULT=0`, with C: at 20.6 GB free. The
win-arm64 cross chain then started at 33.9 GB free, after the cache
cleanup. omega's chain ended `E6L-RESULT=0`. Its packages and logs are in
gamma `temp/flang-pixi-e6/`, and `~/flang-pixi-scratch` on omega is
removed. omicron's chain ended `E6M-RESULT=0` (17:17Z). Its packages
and log are in the same place, and `~/rz/flang-e6` is deleted.

**E6 done (2026-12-06 12:29 kappa time, `E6A-RESULT=0`).** All 30
packages are in gamma `temp/flang-pixi-e6/channel/<subdir>`; the kappa
copies were checked by SHA-256 before `fp4` was deleted. The kappa lock
is removed and C: has 43 GB free. No scratch is left on omega, omicron or
kappa.

The 24 non-llvm-zig files (lld-zig 1, flang-zig 2, flang-rt-zig 2,
llvm-openmp 2 × 6 subdirs) were pushed to delta's local universe channel
with `rz-push.sh add flang` (index: 765 files). r-zig-pixi and
libs-zig-pixi have the build strings. llvm-zig is not pushed (rule).
Nothing is published. Hosted CI is the gate, and publishing waits for the
user.

**SEC-1 check (r-zig's question, its record feat-just-works F60):** can
any of our packages put an empty element into LD_LIBRARY_PATH, DYLD_*,
PATH or an rpath when a variable is unset? **No.** Audited on the E6
linux-64 and osx-arm64 packages, all five per subdir:
- **Activation scripts:** none exist; no `etc/conda/activate.d` in any
  package.
- **ELF run paths:** 136 entries, every element `$ORIGIN`-relative or
  absolute, none empty.
- **Mach-O LC_RPATH:** 134 entries, all `@loader_path/`,
  `@loader_path/../lib` or `@loader_path/../../lib`.
- **flang `.cfg` files:** only `<CFGDIR>`-based `-L`/`-rpath` lines, no
  environment variables.
- **Shims:** build-time only, never shipped.
- **LLVM's `intercept-build`:** sets LD_PRELOAD and DYLD_INSERT_LIBRARIES
  to one absolute path without concatenating. This is upstream code.
- **Windows:** no rpath, and nothing ships that edits PATH.

Not affected, so no message was sent (r-zig asked for one only if
affected).

## 2026-12-04 — flang-zig 23.1.5 build 1 (macOS fold fix) on all six subdirs — PUBLISHED

**User decisions (2026-12-04), on the open items of the 2026-12-03 entry:**

- **1a:** flang-zig is rebuilt at **build 1 on all six subdirs** and
  published as a release of its own (`release` flang-zig 1 in
  `scripts/build-alignment.json`; `next_release` flang-zig 2). lld-zig 0,
  flang-rt-zig 1, llvm-openmp 1 and llvm-zig 0 are not rebuilt, so
  flang-zig's `lld_build` stays 0. Only the osx-* binaries change in
  content (`-fvisibility=hidden`); linux and win change by the build
  number and the new `fold.f90` recipe test.
- **2a:** osx-64 is built as part of this release (llvm-zig + flang-zig
  under Rosetta on omicron); r-zig-pixi's build 16 follows the publish.
- **3b:** no upstream zig report (rule 10 stands; r-zig-pixi's draft stays
  unposted).
- **4a:** the 23.1.1 lld 6 / flang 7 / flang-rt 11 `retain` entry is
  dropped (no published consumer pins it); the next `prune-universe.py
  --apply` deletes those 18 files. r-zig-toolchain's 5/6/10 stays.
- **5a:** the working tree goes to the user as one commit.

**Also:** `tests/fold.f90` (folded PARAMETERs from atan, acos, log, exp and
real powers, real(4) and real(8), compared at run time with the program's
own libm), so `ci-smoke.sh` checks folding on the six native runners of
`test.yml`. Passes locally on linux-64 with build 0.

**Builds (2026-12-04):** omega linux-64 + linux-aarch64 (a gamma start
was stopped: Linux builds go to omega first); omicron
`~/flang-pixi-scratch/b1`: osx-arm64 flang-zig on the prototype's llvm-zig
`zig_318c1d0_0`, osx-64 llvm-zig (58 min) + flang-zig (40 min) under
Rosetta; kappa `C:\Users\admin\fp-b1` with the project env's
rattler-build 0.80.0 (`.pixi\bin` has 0.77.0): llvm-zig + flang-zig win-64
then win-arm64 (llvm-zig rebuilt: kappa kept none; about 80 min per stage).
flang-zig's tests need lld-zig `_0`, so each build adds
`-c https://prefix.dev/universe` (`rb-stage.bat` now passes extra
arguments like `rb-stage.sh`). Every scratch tree and the kappa lock were
removed afterwards.

**Results — flang-zig build 1 (all build strings keep their hash; only
the build number changed):**

| subdir | build string | build-time checks |
|---|---|---|
| linux-64 | `zig_8dcaa78_1` | recipe tests incl. `fold.f90` pass, stdlib floor OK |
| linux-aarch64 | `zig_22c055e_1` | cross: tests skipped, stdlib floor OK |
| osx-arm64 | `zig_679338f_1` | tests pass; flang-23 35,330 weak binds, 0 lost addends (bbc, tco, fir-opt, fir-lsp-server, f18-parse-demo also 0) |
| osx-64 | `zig_6d949fe_1` | tests pass; flang-23 49,824 weak binds, 0 lost addends |
| win-64 | `zig_3effd8f_1` | tests pass; load-dep allowlist OK (151 PE files); stdlib floor OK |
| win-arm64 | `zig_52d3e10_1` | cross: tests skipped; allowlist OK (144 PE files); floor OK |

On omicron the fold probes (`fold.f`, `param.f90`, atan/acos/Bessel/
cexp/erf/gamma/pow) all fold with build 1 and fail with build 0; `ldexp.f90`
fails identically with both (3 errors; unaffected by the fix, not
investigated).

**CI and publish.** Staging pre-release `staging-23.1.5-b1-20261204` (the
six new flang-zig files + the 18 unchanged lld `_0` / flang-rt `_1` /
llvm-openmp `_1` files): `test.yml` runs 47319348325 (linux-64,
linux-aarch64, osx-arm64, osx-64) and 47355954571 (win-64, win-arm64)
green, `fold ok, pi = 3.141592653589793`, SMOKE PASS and OPENMP PASS on
every runner. The `promote=true` run 47364332322 passed all six tests but
**its promote job failed before uploading**: the job has no checkout, so
`gh release download` stopped at "not a git repository" (it had never run
before; fixed with `GH_REPO: ${{ github.repository }}`). The six flang-zig
files were then uploaded from gamma (`pixi run rattler-build -v upload
prefix --channel universe --skip-existing`, the `~/.rattler` key) and
verified via GraphQL (not hidden, not quarantined). `prune-universe.py
--apply`: keep 6 / retained 42 / **deleted 18** (the 23.1.1 lld 6 / flang 7
/ flang-rt 11 set). `check-build-alignment.py`: OK, `release` 0/1/1/1.
`test.yml` against universe: run 47381573839 green on all six runners
(fold ok, SMOKE PASS, OPENMP PASS). The staging pre-release was
deleted. r-zig-pixi was sent the six build strings for its build 16.

**Downstream confirmation (r-zig-pixi build 16 wave A, 2026-12-05).** R
built with flang-zig `*_1` on osx-arm64 and osx-64: 0 "cannot be folded on
host" warnings (build 0: 314 per build), 0 `-Wfolding-failure`, 0
constant-value errors; one `-Wfolding-exception` "underflow on division"
in LAPACK's `dlamch.f` remains (an intended underflow, not a host-runtime
lookup). Its foldconst / foldconst77 checks build on both macOS arches and
linux-64. The r-zig lock moved only the six flang-zig records. win-64
(kappa): R build, verify, smoke and strict foldconst/foldconst77 ok, 0
fold failures. **`flang -shared` on Windows (found by r-zig-pixi, cause measured on kappa
2026-12-05):** a bare `flang -shared fold.f90 -o fold.dll` fails with
`ld.lld: error: could not open 'dllcrt2.o'`, with every build since the
first Windows release (R packages link through the toolchain's `gcc.exe`
driver and are unaffected). Cause: flang-rt-zig's `extract-zig-crt.ps1`
harvests zig's MinGW CRT from the verbose link of an **.exe**, so
`Library\x86_64-w64-mingw32\lib` gets `crt2.o` but never `dllcrt2.o`, which
the MinGW driver puts first on a `-shared` link (`-e DllMainCRTStartup`).
Hand fix verified (kappa, flang-zig `_1` + flang-rt-zig `_1` from
universe): `dllcrt2.obj` from a `zig cc --target=x86_64-windows-gnu -shared
-v` link, copied in as `dllcrt2.o` → `flang -shared` links, and a Fortran
exe linked against the DLL's import library calls into it correctly. The
`-lgcc_s` on the same link line needs no stub (lld links without it).
**[Wrong, corrected 2026-12-06 by E4:** that kappa env still had a `libgcc_s.a`
on the search path; in a clean env the `-shared` link fails with `unable
to find library -lgcc_s`. flang-rt-zig 2 ships an empty `libgcc_s.a` (the
helpers come from `libgcc.a`, zig's compiler_rt, next on the line).**]**
Exe links unchanged. Fix belongs in flang-rt-zig's next build (harvest
`dllcrt2.obj` from a second, `-shared` zig link; same for win-arm64). Done in the recipe
2026-12-05 (Next actions 4a).

## 2026-12-03 — macOS flang-zig 23.1.5 cannot fold libm intrinsics (OPEN BUG); 23.1.5 retain entry

**Found by r-zig-pixi's build-15 survey, confirmed on omicron.** Both macOS
flang-zig 23.1.5 builds (osx-arm64 `zig_679338f_0`, osx-64 `zig_6d949fe_0`)
fold no libm intrinsic. With non-constant use it is only a
`-Wfolding-failure` warning ("log(real(kind=4)) cannot be folded on host",
314 per R build, 0 on linux/windows), evaluated at run time. **With a
constant expression it is a hard error:**
`double precision, parameter :: pi = 4d0*atan(1d0)` →
`error: Value of named constant 'pi' (4._8*atan(1._8)) cannot be computed
as a constant value` (also `log(2.0)`, `exp(1d0)`; real(4) and real(8);
`flang -fsyntax-only`, exit 1, both subdirs). The linux-64 flang-zig folds
the same code with a macOS `--target` (r-zig-pixi repro), so the defect is
in the macOS-built binary, not the target. Source read
(`flang/lib/Evaluate/intrinsics-library.cpp`): the `Libm` table has no
Apple gate (only float Bessel extensions are excluded), so the failing
lookup is `GetHostRuntimeWrapper` → `SearchHostRuntime`; cause not yet
isolated. **This corrects the 2026-09 note below that called these
warnings noise.** Fix = a macOS rebuild (next release or a declared
hotfix), plus a PARAMETER-folding check in the flang-zig recipe test.

**Root cause (2026-12-03, measured): zig's Mach-O linker drops the addend
of a data pointer whose target is a weak (coalesced) symbol.** Probes on
osx-arm64: every host-runtime fold fails (real, complex, Bessel, gamma,
erfc_scaled, real**real, real(10)); `sqrt` (folded natively) works — so
the whole table lookup is empty, not one function. flang's tables are
`StaticMultimapView{begin_, end_ = &table[0] + N}` over `static constexpr`
members of class templates (weak symbols on Mach-O); with the addend
lost, `end_ == begin_` and every `equal_range` is empty, no crash.
Reproducer `tests/macho-weak-addend/weak_addend.cpp` (zig 0.17.1,
`zig c++ -O2 -target aarch64-macos.11.0-none` / `x86_64-macos.11.0-none`):
`&X::arr[1] - &X::arr[0]` and `+4` print **0** for inline-static and
template-static members, correct for plain globals and file-static
arrays; linux target correct; **the same zig-compiled object linked by
Apple `ld` (`xcrun clang++ r.o`) is correct** → linker bug, not codegen.
Scope: any C++ (or C) linked by zig for macOS that stores `&weak_sym + k`
in data — all of our macOS binaries (flang, lld, llvm tools) and anything
consumers link with zig on macOS. Probably present since our first macOS
builds (the 2026-10-01 "noise" warnings were on zig 0.16). Fix options in
the next-actions item.

**Upstream status and mechanism (2026-12-03, measured):** not conda-forge
specific — official ziglang.org 0.17.0, 0.17.1 and master
0.18.0-dev.1385+f20d3fbca (2026-12-02) all fail the reproducer on arm64
and x86_64; Apple ld on the same object is right. Mechanism: the linker
rebases each slot to the correct `S+A`, then writes the **weak-bind
table without `BIND_OPCODE_SET_ADDEND_SLEB`** (raw opcodes: set symbol,
type pointer, `DO_BIND` ×3), so dyld overwrites the slots with `S+0` at
load; Apple ld emits `<weak-def-coalesce>/sym + 0x10`. Matches
`src/link/MachO/dyld_info/bind.zig` (addend only written on a symbol
change). No Codeberg/GitHub issue or fix found; zig's new MachO2 linker
(`-fnew-linker`, experimental; not a `zig c++` option) has its own bind
addend issue #37299; zig has no LLD fallback for Mach-O (#37522).
**Workaround measured:** `-fvisibility=hidden` → no exported weak defs →
`weak_bind_size 0`, reproducer correct (`-fvisibility-inlines-hidden`
alone does not help). New `scripts/check-macho-weak-addend.py`: per
non-GOT weak bind, compares the stored (rebased) value with the bound
symbol's export address. Published osx-arm64 `flang-23`: 37,168 data
weak binds, **91 lose an offset** (86 `TypeVectorStorage<…>::values+40/80`,
5 `HostRuntimeLibrary<…>::table+N`) — all in the folding tables; `bbc`
the same 91; osx-64 `flang-23` **133**; osx-arm64 `lld` 0 (892 weak
binds), `libomp.dylib` 0. Checker false positives found and removed: 1,000
flang slots store the address of the weak function's `__stubs` entry
(same function after the bind — benign, skipped), and 30 RTTI name
pointers carry bit 63 (libc++'s non-unique type_info flag on Apple arm64,
bind addend -2^63, correct — the checker now compares all 64 bits).
r-zig-pixi's source reading (evidence in
`/data/gamma/luciorq/workspaces/temp/r-zig-pixi/b15/macho-addend/upstream/`):
bind entries sort by (segment, symbol, offset) and `SET_ADDEND_SLEB` is
written only on a symbol change (`bind.zig` Bind :177/:204, WeakBind
:432/:448); dyld keeps the addend as running state, so later slots of one
symbol get the first slot's addend; the per-segment addend reset with a
single `DONE` can leak a stale addend across segments. **Regular binds to
imported symbols have the same defect** (data pointers `&imported + k`
with several k). Pattern present since 0.11/0.12; zig's own libc++ is
built `-fvisibility=hidden` (not affected). conda-forge's zig (not
upstream) carries patches that route `-fuse-ld=lld` to ld64.lld for
Mach-O.

**Fix chosen by the user (2026-12-03): hidden visibility, one zig linker.**
flang-zig `build.sh` adds `-fvisibility=hidden` on osx-*, runs
`check-macho-weak-addend.py` (copy in the recipe dir) as a tripwire over
every Mach-O executable, and the recipe test compiles `fold.f90`
(PARAMETERs from atan/acos/log/exp/atan2/complex exp and real powers,
real(4)/real(8)) with `-fsyntax-only` on all six subdirs. Prototype:
osx-arm64 on omicron (scratch `~/flang-pixi-scratch/fold-fix`, removed).

**Prototype result (osx-arm64, 2026-12-03, CPU_COUNT=3): fixed.**
llvm-zig 23.1.5 (unchanged recipe, `zig_318c1d0_0`) 61 min, flang-zig
~28 min. Tripwire on the recipe's own binaries: `flang-23` 35,330 weak
binds, **0 corrupted** (published: 91); `bbc`, `tco`, `fir-opt`,
`fir-lsp-server`, `f18-parse-demo` 0. Recipe test `fold.f90` passes.
New vs published package on omicron: every probe (atan/acos/log/exp/
atan2/complex exp/bessel/gamma/erfc_scaled/real**real, the r-zig-pixi
probes) passes vs fails (`sqrt` passes on both; `real(10)` is not a
target type on arm64 — probe N/A); r-zig-pixi's `fcheck.py` over the 8
affected CRAN packages: **80/80 files clean, 0 fold warnings** (published:
28 files fail, 9 fold errors + module cascades, 573 fold warnings).
Two tripwire bugs fixed during the prototype: it first scanned llvm-zig's
host tools in `$PREFIX/bin` (llvm-readobj: 3 lost offsets in
`MSP430AttributeParser::DisplayRoutines`, not linked into flang;
llvm-zig is build-only) — a timestamp filter failed (host files are newer
than the build start), so the checker now takes `--new-in-prefix PREFIX`
(files no `conda-meta` record owns). llvm-zig's other 130 tools: 0
corrupted (clang 51,944 weak binds). Saved:
`/data/gamma/luciorq/workspaces/temp/flang-pixi-fold-fix/` (prototype
flang-zig — **build number 0, same file name as the broken published
one, never upload it** — reusable osx-arm64 llvm-zig, evidence, README).
Remaining: the build number (hotfix vs next release), osx-64, and
r-zig-pixi's build 16.

**Impact (r-zig-pixi, measured 2026-12-03; evidence in
`/data/gamma/luciorq/workspaces/temp/r-zig-pixi/b15/flang-fold/`):** all
414 CRAN + Bioconductor 3.23 packages with Fortran, `-fsyntax-only` on
osx-arm64 vs linux-64 control: **8 CRAN packages fail on macOS only**
(15 constant sites: QTLRel, dglars, LMest, BTSR, Delaporte, HMMextra0s,
fmri, tweedie; functions atan/datan, acos, log, real**real), 21 more
reached as dependents (tweedie → cplm, mvabund, ChainLadder, …; four
Bioconductor packages via cplm/Maaslin2). osx-64 identical. 257 packages
show 26,263 run-time-only warnings. win-64, win-arm64 and linux-aarch64
not yet probed (probe file in `b15/flang-fold/confirm/scripts/probe`).
Suggested regression test: PARAMETERs from atan, acos, log, exp and a
real power, real(4) and real(8), `-fsyntax-only` on every subdir.

**retain:** `scripts/build-alignment.json` gains `"23.1.5"`: lld 0 / flang
0 / flang-rt 1 / llvm-openmp 1 (r-zig-compilers 4.6.2 `_11`.. pin them);
without it the next release's prune deletes them. r-zig-pixi reports
nothing pins 23.1.1 6/7/11 any more (0 of 336 pin rows) — dropping that
entry is the user's call.

## 2026-11-12 — 23.1.5 published; flang-rt-zig / llvm-openmp build 1 pins `llvm-openmp ==23.1.5 zig_*`

**Publish (user, 2026-11-12):** the 24-file build-0 consumer set uploaded
from gamma / omicron / kappa after the preflight (all three tokens valid
after the user's re-login). `check-build-alignment.py` → OK at 0/0/0/0;
prune dry run keep 24 / retained 36 / delete 0.

**test.yml run 43323850725: FAILED on all six runners**, smoke green, the
OpenMP step's new guard red: `llvm-openmp 23.1.5 h7148c6a_0` (conda-forge)
was installed next to `flang-rt-zig zig_*_0`, although ci-omp.sh prepends
universe.

**Cause: universe declares conda-forge as its base channel on prefix.dev.**
Its repodata and shard index carry `"channel_relations": {"base":
"../conda-forge"}`. Solves on gamma (pixi 0.84.2, `flang-rt-zig ==23.1.5`
with the `>=23.1.5` floor):

| channels | priority | llvm-openmp |
|---|---|---|
| universe, conda-forge | strict (default) | conda-forge |
| universe only | strict | conda-forge (through the base relation) |
| universe, conda-forge | disabled | ours |
| local file:// copy, conda-forge | strict | ours |

So the channel order was never going to decide on prefix.dev (docs/18 §5.4
had assumed it would).

**Fix (user, 2026-11-12): pin the build string.** flang-rt-zig's run
requirement is now `llvm-openmp ==${{ version }} zig_*`; flang-rt-zig and
llvm-openmp go to build 1 (`release` 0/0/1/1; lld-zig and flang-zig stay
0). Build 1 was uploaded and pruned (alignment OK 0/0/1/1; keep 24 /
retained 36 / delete 12 → 0).

**test.yml run 43337035109: FAILED on all six — flang-rt-zig 23.1.5 was
unsolvable** (`llvm-openmp 23.1.5 is excluded because due to strict
channel priority … 'https://prefix.dev/universe/'`). The pre-upload solves
that said "ours in every order" were wrong: they listed `llvm-openmp
{build = "zig*"}` as a direct requirement, and strict priority does not
filter direct requirements, only dependencies. prefix.dev ranks a base
channel above the channel (`base -> current -> overrides`,
prefix.dev/docs/prefix/channels/concepts), so conda-forge owned the name.

**Fix 2 (user, 2026-11-12): base relation removed** from universe's
settings (overrides left empty). The shard index dropped
`channel_relations` at once (`created_at` 2026-11-13T00:39Z); the plain
`repodata.json` still carried it at that time. Live solves, `flang-rt-zig
==23.1.5` alone (+ conda-forge fftw on the four unix subdirs):

| channels | strict (default) | disabled |
|---|---|---|
| universe, conda-forge | ours `_1`, all six; fftw shares it | ours |
| conda-forge, universe | unsolvable | ours |
| universe only | ours (win); unix fails only for fftw (not on universe) | same |

Consequence: consumers list **universe before conda-forge**; r-zig-pixi
reorders its channels when it switches to 23.1.5.

**Build 1 results** (flang-rt staging rebuilt on gamma / omicron, restored
from the staging cache on kappa; all tripwires OK):

| subdir | host | string | libomp exports / imports | tests |
|---|---|---|---|---|
| linux-64 | gamma | zig_4a37d76_1 | 1180 | native, pass |
| linux-aarch64 | gamma (cross) | zig_ea2e60d_1 | 1070 | skipped (cross) |
| osx-arm64 | omicron | zig_ec1468c_1 | 1649 | native, pass |
| osx-64 | omicron (Rosetta) | zig_db81c21_1 | 1768 | native, pass |
| win-64 | kappa | zig_136e600_1 | OS DLLs + UCRT only | native, pass |
| win-arm64 | kappa (cross) | zig_1e4a608_1 | OS DLLs + UCRT only | skipped (cross) |

## 2026-11-11 — LLVM 23.1.5 and the channel's own libomp (llvm-openmp, zig_* builds): third aligned release, all at build 0 — IN PROGRESS

**Why.** r-zig-pixi's windows-11-arm leg (its PR #48) crashed in data.table's
grouped sum and `forderv` with an access violation (`ldr w0,[x11]`, x11=0)
called from `libomp!__kmp_invoke_microtask+0xcc`. conda-forge's win-arm64
`llvm-openmp` 23.1.5 (`hef4af3d_0`, MSVC toolchain) compiles libomp's C
fallback of `__kmp_invoke_microtask` (`z_Windows_NT-586_util.cpp`, `#if
KMP_ARCH_AARCH64 && KMP_COMPILER_MSVC`), whose argc > 6 path stores the extra
arguments into an `alloca` buffer the optimiser drops: the disassembly loads
x2–x7 and calls `blr x8`, so microtask arguments 7 and up are garbage. Any
parallel region sharing more than six variables breaks; win-64 (MASM) is
unaffected. The user chose (r-zig-pixi menu, 2026-11-11) the channel-owned
libomp of docs/18 §5 as an output of this project, and a version bump of the
whole project.

**Prototype (gamma, zig 0.17.0, LLVM 23.1.1 `openmp/` via `runtimes/`):**
- LLVM 23 removed the standalone libomp build (`cmake openmp/` errors "The
  legacy standalone build mode has been removed"): libomp builds only through
  `runtimes/ -DLLVM_ENABLE_RUNTIMES=openmp`, i.e. naturally inside
  flang-rt-zig's existing runtimes build.
- aarch64-windows-gnu: CMake picks `z_Linux_asm.S` for Windows ARM64 unless
  MSVC; the assembled `__kmp_invoke_microtask` copies arguments 7+ to the
  stack (`ldr x12,[x10,#8]!; str x12,[x11],#8` loop) before `blr x8`.
- Exports vs conda-forge 23.1.5: **win-64 787 = 787, win-arm64 675 = 675,
  same names.** linux-64 1,202 vs 1,385 and linux-aarch64 1,092 vs 1,173:
  the difference is exactly the quad-precision atomics
  (`__kmpc_atomic_*cmplx16*`, `*_fp`), enabled by `kmp_os.h` only for GCC
  and Intel compilers (`KMP_HAVE_QUAD`; conda-forge builds Linux libomp
  with GCC 15) and called only by Intel compilers. Symbol-version nodes
  match exactly (OMP_1.0 … OMP_6.0, GOMP_1.0 … GOMP_5.0.1, VERSION).
- Load-time dependencies: Linux `libc/libpthread/libdl/librt` (+ loader),
  GLIBC ceiling 2.17, no C++ exports; Windows `KERNEL32` + UCRT api-sets
  (conda-forge's also needs `VCRUNTIME140` and `PSAPI`).
- x64 Windows needs a MASM for `z_Windows_NT-586_asm.asm`: llvm-zig's
  `llvm-ml64` (`-DCMAKE_ASM_MASM_COMPILER`). macOS cannot be cross-built
  from Linux (zig ships no `sys/syscall.h` for macOS): built natively on
  omicron.
- openmp's runtimes build compiles `omp_lib.mod` / `omp_lib_kinds.mod` /
  `omp_lib.h` with the Fortran compiler into the same resource module dir as
  flang-rt's intrinsic modules (`openmp/module`, `flang_module_target`), with
  libomp's real version values: the hand compile of `omp_lib.F90.var` goes.

**Changed:**
- All four recipes: LLVM **23.1.5** (`sha256 70642a7e…ba538`, tag tarball),
  build numbers back to **0** (third aligned release; docs/13).
- `packages/flang-rt-zig/recipe/recipe.yaml`: multi-output — one `staging`
  build (`flang-rt-zig-build`), outputs **`llvm-openmp`** (libomp; first
  built as `llvm-openmp-zig`, renamed the same day, see "Package name"
  below;
  headers, Windows import libraries under the MinGW and conda-forge's MSVC
  names; `run_constraints: intel-openmp <0.0a0`; run export
  `llvm-openmp >=23.1.5`) and **`flang-rt-zig`** (everything else; run:
  `llvm-openmp >=23.1.5` — a floor, not an exact pin: with conda-forge
  listed first, strict priority hides our same-named build and an exact pin
  would make flang-rt-zig uninstallable; with universe first the solver
  takes ours).
  New test `omp_many_args.f90` (a parallel region sharing ten variables;
  also in `tests/openmp/` for `ci-omp.sh`).
- `build.sh` / `build.bat`: `openmp` in `LLVM_ENABLE_RUNTIMES`;
  `LIBOMP_CXXFLAGS=-fvisibility=default` (flang-rt's global
  `-fvisibility=hidden` would empty libomp's export table on macOS and make
  the Linux version script export nothing); `OPENMP_INSTALL_LIBDIR=lib`;
  OMPT tools / OMPD / libomptarget / hwloc off; `LIBOMP_INSTALL_ALIASES=OFF`
  plus a hand-made `lib/libiomp5.so` (upstream's aliases include a
  `libgomp.so` that would shadow GCC's); Windows `llvm-ml64`, conda-forge's
  `.lib` names, the import library also in the MinGW CRT dir for the flang
  driver; dropped: the `omp_lib` hand compile, `pe-exports.py` + dlltool shim,
  the `llvm-openmp` host dependency. Tripwires: libomp version nodes / API
  exports / no C++ exports (unix), install name `@rpath/libomp.dylib`
  (macOS), import allowlist via `check-imports.ps1` + API exports (Windows),
  GLIBC ceiling also on `libomp.so`.
- `scripts/build-alignment.json`: version 23.1.5, release 0 for lld-zig /
  flang-zig / flang-rt-zig / llvm-openmp; **`retain` keyed by version**
  (`{"23.1.1": {lld-zig: [5, 6], flang-zig: [6, 7], flang-rt-zig: [10, 11]}}`)
  — `prune-universe.py` deleted every file of another version before, which
  would have removed the 23.1.1 builds r-zig-toolchain and r-zig-pixi's lock
  pin. `prune-universe.py` reads the version from that file by default.
- `check-build-alignment.py`, `prune-universe.py`, `stage-release.sh`,
  `test.yml`, `build.yml`: llvm-openmp in the consumer set; `rb-stage.sh`
  / `.bat` run `check-stdlib-floor.py` on both outputs; `ci-omp.sh` fails
  when conda-forge's `llvm-openmp` is in the environment.
- Everything else bumped (user, 2026-11-11: "bump all packages", "CI
  actions", "pixi version in CI"): `pixi update` of the whole lock with
  `rattler-build >=0.80` (0.76.1 → 0.80.0; also cmake 4.4.5, python
  3.15.2; the zig-probe env's zig_impl 0.17.0 build 0 → 6). All four
  recipes render on all six targets with 0.80.0. Every host builds through
  `pixi run` so the published packages come from the locked rattler-build
  (gamma's llvm-zig, build-only and never published, was already running on
  0.76.1). CI: `prefix-dev/setup-pixi` v0.11.0 → v0.11.3 with
  `pixi-version: v0.84.2` (the pixi that wrote the lock; CI took "latest"
  before), `actions/checkout` v7.0.1, `download-artifact` v8.0.2,
  `upload-artifact` v7.0.2. zig itself is unchanged: conda-forge's newest
  is 0.17.0.
- omicron: the first scratch llvm-zig builds failed resolving or
  downloading (`host` resolved conda.anaconda.org, curl and rattler-build
  could not). Cause: omicron's application firewall, LuLu 4.3.1, which
  keys rules by program path, so a new environment's rattler-build is a
  new, unapproved program. The user updated LuLu (4.5.7) and added rules
  for `~/.pixi`; omicron builds again (global rattler-build pinned to the
  lock's 0.80.0).

- **Leaked C++ runtime run exports (found by the builds, fixed):**
  conda-forge's zig compiler packages 0.17.0 **build 6** (the October wave
  used build 0) run-export their C++ runtime: `libcxx >=22` (osx),
  `libstdcxx >=15` + `libgcc >=15` (linux), `libstdcxx >=16.2` +
  `libgcc >=16.2` (win, strong). The first 23.1.5 llvm-zig / lld-zig
  linux-64 packages declared `libstdcxx` and `libgcc` (23.1.1 build 6:
  `__glibc` only), and on omicron conda-forge's shared libc++ landed in
  the host prefix and tripped the load-dep tripwire
  (`$PREFIX/lib/libc++.1.0.dylib loads /usr/lib/libc++abi.dylib`). All
  four recipes now list `libcxx`, `libstdcxx`, `libgcc` under
  `ignore_run_exports: by_name` (binaries link zig's static libc++; the
  tripwire proves they need neither), and `check-stdlib-floor.py` fails any
  package that depends on a C++/GCC/MSVC runtime. Every host restarted from
  llvm-zig.

- **Package name (user decision 2026-11-11, option A of three): `llvm-openmp`,**
  conda-forge's name, with `zig_*` build strings, not `llvm-openmp-zig`.
  Under a different name with `llvm-openmp <0.0a0` (as first built) every
  environment that also wants a conda-forge package depending on
  `llvm-openmp` by name is unsolvable — in r-zig-pixi's lock: fftw,
  muparser and `libopenblas openmp_*` on macOS, mkl on win-64 (the
  `stress` environment); without the constraint both packages install the
  same files. Under the same name, a channel listed before conda-forge
  (strict priority, pixi's default) supplies the `llvm-openmp` every
  package gets. Consequences accepted: (1) channel order is part of the fix
  — with conda-forge first, its libomp wins silently; (2) the channel must
  follow conda-forge's libomp majors (packages built against
  `llvm-openmp` 24 will require `>=24`); (3) environments that add
  universe get our libomp for all packages (ABI-compatible; omits
  libompd/libarcher, the GCC-only quad atomics on Linux, and the Windows
  `lib/clang/{18,19,20}/include/omp.h` copies); (4) an exception to docs/11
  item 4's "no conda-forge names" rule, for the runtime only. Recipe:
  the output is `llvm-openmp`, `run_exports: strong: llvm-openmp
  >=23.1.5` like conda-forge's (its Linux `_openmp_mutex * *_llvm` export
  is not copied), `intel-openmp <0.0a0` + `openmp ==23.1.5|23.1.5.*` kept.
  `ci-omp.sh` now fails unless the installed `llvm-openmp` is a `zig_*`
  build. flang-rt-zig linux-64 rebuilt after the rename.

**Builds (scratch copies, never the hosts' own checkouts):** gamma
`RB_OUT=/data/gamma/luciorq/workspaces/temp/r-zig-pixi/fp-rb` (linux-64,
linux-aarch64 cross); kappa `C:\Users\admin\rz-fp-2315\` (win-64, win-arm64
cross); omicron `~/rz-fp-2315/` (osx-arm64, osx-64 under Rosetta). Results
below as they land.

**linux-64 (gamma, 2026-11-11 18:27–20:04, rattler-build 0.80.0):**
llvm-zig, lld-zig, flang-zig and flang-rt-zig `_0` built. flang-rt-zig's
first multi-output build stopped at `PKG_VERSION: unbound variable`:
rattler-build gives a staging output no `PKG_*` variables (docs/16 §3c
already noted it from the consumer side), so the recipe passes the LLVM
major as `FLANG_RT_MAJOR` in the staging script's `env:`. Then:

| check | result |
|---|---|
| runtimes configure with `openmp` | OK; only `OPENMP_ENABLE_TESTING` reported unused |
| `omp_lib.mod` / `omp_lib_kinds.mod` / `omp_lib.h` from openmp/module | present under `finclude/flang/x86_64-conda-linux-gnu` |
| glibc ceiling, `libomp.so` | 2.17 |
| load-dep allowlist | 131 ELF files, glibc + loader only |
| libomp tripwire | 1,180 exported functions, version nodes and API present, 0 C++ exports |
| flang-rt-zig tests | hello, modules, omp_directives, omp_lib_use, **omp_many_args (4 threads)** pass |
| `check-stdlib-floor.py` | flang-rt-zig `[llvm-openmp-zig ==23.1.5 zig_4a37d76_0, __glibc >=2.17]`; llvm-openmp-zig `[__glibc >=2.17]` |
| llvm-openmp-zig contents | `lib/libomp.so`, `lib/libiomp5.so → libomp.so`, `include/{omp,ompx,omp-tools,ompt}.h` (6 files) |
| flang-rt-zig contents | 64 files: 23.1.1 build 11's 63 + `omp_many_args.f90` |

**After the rename (`llvm-openmp`, zig_* builds) — all four unix subdirs:**

| subdir (host) | libomp exports (conda-forge 23.1.5) | tests | `check-stdlib-floor.py` |
|---|---|---|---|
| linux-64 (gamma) | 1,180 functions, version nodes OK | pass, omp_many_args 4 threads | flang-rt-zig `[llvm-openmp >=23.1.5, __glibc >=2.17]`; llvm-openmp `[__glibc >=2.17]` |
| linux-aarch64 (gamma, cross) | 1,070 functions, version nodes OK | skipped (cross; GHA arm runner in test.yml) | same |
| osx-arm64 (omicron) | 1,649 (1,648), no `___dso_handle` | pass, omp_many_args 4 threads | flang-rt-zig `[llvm-openmp >=23.1.5, __osx >=11.0]`; llvm-openmp `[__osx >=11.0]` |
| osx-64 (omicron, Rosetta) | 1,768 (1,767) | pass, omp_many_args 4 threads | same |

macOS libomp: zig's own Mach-O linker exports `___dso_handle` from every
dylib (measured on omicron); `-fuse-ld=lld -L$SDK/usr/lib` keeps it private
(`ld64.lld` alone finds no libSystem), minos 11.0, libSystem only; the
tripwire and the Apple-ld `flang -fopenmp` tests confirm it.

**Solve test for the name (local channel first, then conda-forge):**
linux-64 / linux-aarch64 with flang-zig + flang-rt-zig + `_openmp_mutex
*_llvm`, and osx-arm64 / osx-64 adding conda-forge's fftw, muparser and
`libopenblas openmp_*`: all solve, every `llvm-openmp` is ours
(`zig_*`). Installed on omicron, conda-forge's `libfftw3_omp.dylib` loads
`@rpath/libomp.dylib`, i.e. our build. Under the old name with
`llvm-openmp <0.0a0` the macOS set was unsolvable.

## 2026-10-10/11 — zig 0.17 wave built: second aligned release lld-zig 6 / flang-zig 7 / flang-rt-zig 11 on all six subdirs (conda-forge zig 0.17.0); upload pending the user's go

**Decision (user, 2026-10-10):** compiler source = conda-forge `zig_impl_*`
0.17.0 for this wave, with the build scripts keeping every patch and
workaround that EITHER source (conda-forge or upstream zig) needs; the
upstream switch is the release after (lld 7 / flang 8 / flang-rt 12 /
llvm-zig 6). Step 1 of the plan (what landed, feedstock diff, probes on
the real package on three hosts) is docs/17 §9.

**Recipe changes for the wave:** `number:` 5/6/7/11; `variants.yaml`
`zig_compiler_version` 0.17.0 ×4 (feedstock build unpinned); the cross
build deps `zig_win-64 0.17.*` / `zig_linux-64 0.17.0.*`; flang-zig
`lld_build` 6 (run dep `lld-zig ==23.1.1 *_6`); `pixi.toml` zig-probe pins
0.17.*; `build-alignment.json` release 6/7/11, next_release 7/8/12/6,
`retain` 5/6/10 unchanged; **explicit `-mcpu=baseline` in CFLAGS/CXXFLAGS of
all eight build scripts** (identical code to what the conda wrapper injects
— docs/19 §6 — and required once the wrapper is gone); nothing else
removed. Preflight (publish-preflight skill): credentials valid on all
three hosts, lock `0dcbdf68` in sync everywhere, rattler-build 0.76.1;
kappa had 28 GB free → cleared its 34 GB package cache + cached envs → 49.8
GB; gamma 7.7 TB, omicron 263 GB.

**Builds (every stage passed glibc-ceiling / allowlist / Mach-O-minos /
hidden-runtime / floor tripwires and its recipe test; zig_impl 0.17.0
build 1 was resolved on linux-64/osx-* — the feedstock's build 1 landed
while the chains started — and build 0 on win-64):**

| subdir | host | llvm-zig 5 | lld-zig 6 | flang-zig 7 | flang-rt-zig 11 | post-build checks (docs/19 §2a with the conda zig 0.17.0 binary) |
|---|---|---|---|---|---|---|
| linux-64 | gamma | `zig_9b492b6_5` 38 min | `zig_88cbac0_6` 3 min | `zig_8dcaa78_7` 58 min | `zig_4a37d76_11` 3 min | carve → `env -i` compile → zig 0.17 link → hello/modules/omp_lib_use run; `.hidden`; allowlist; GLIBC ceiling 2.17 |
| linux-aarch64 | gamma cross | `zig_7c19dfe_5` 33 min | `zig_ea2e60d_6` 3 min | `zig_22c055e_7` 58 min | `zig_ea2e60d_11` 3 min | static (floors, allowlist, `.hidden`); native run on the arm runner after upload |
| osx-arm64 | omicron | `zig_318c1d0_5` 23 min | `zig_58db1ef_6` 2 min | `zig_679338f_7` 28 min | `zig_ec1468c_11` 3 min | carve/compile/link/run OK, libSystem only, minos 11.0, "private external" probe |
| osx-64 | omicron Rosetta | `zig_eb3c104_5` 39 min | `zig_ca035d8_6` 4 min | `zig_6d949fe_7` 41 min | `zig_db81c21_11` 7 min | same under Rosetta incl. OpenMP against the x86_64 libomp |
| win-64 | kappa | `zig_fa525d2_5` 89 min | `zig_10a5536_6` ~5 min | `zig_3effd8f_7` ~95 min | `zig_136e600_11` ~5 min | carve/compile (PATH = carved bin)/zig link/run OK; one runtime archive; DLL exports 24 = own, 0 runtime (llvm-readobj) |
| win-arm64 (with shims) | kappa cross | `zig_c0395dd_5` 87 min | `zig_279c4b1_6` 9 min | `zig_52d3e10_7` 84 min | `zig_1e4a608_11` 6 min | static: floors, allowlist, one archive, machine arm64 — **green on 0.17 with the 0.16 shims still in** |
| win-arm64 (shims removed) | kappa cross | `zig_c0395dd_5` 85 min | `zig_279c4b1_6` ~10 min | `zig_52d3e10_7` ~80 min | `zig_1e4a608_11` ~10 min | 01:16–04:18; logs show no shim code ran; the packages ship no `wcstold_compat`/`libcompat_arm64.a`, `flang.cfg` = `-fuse-ld=lld` + the intrinsic-modules line only; allowlist 137/142/144 PE files; floors OK; `flang.exe` machine arm64 — **zig 0.17 needs neither shim** |

**Shim removal (2026-10-11, after the with-shims pass):** the aarch64
`wcstold` shim and the `__C_specific_handler` import redirect
(`csh_arm64.def` → `libcompat_arm64.a`, `flang.cfg -lcompat_arm64`) were
removed from the four `build.bat` and `extract-zig-crt.ps1`; llvm-zig's
cross leg keeps `MLIR_ENABLE_EXECUTION_ENGINE=OFF` (flang never uses it).
docs/11 item 6 updated. Verified before removal: 0.17 links `wcstold`
from the UCRT convert api set and `__C_specific_handler` from the private
api set even with `-lkernel32` ahead (docs/17 §9).

**Fourth operational finding (2026-10-11):** the no-shim rebuild produced
files with the SAME names as the with-shim ones (shims are build-script
content, not variant inputs) and `publish-crossbuilt.py` only copied
*missing* names, so the channel silently kept the with-shim packages
until the post-build check caught `-lcompat_arm64` in `flang.cfg`. The
script now replaces a same-name file whose sha256 differs and recomputes
its repodata entry ("replaced"); re-run on kappa, verified from gamma on
the fetched files. The win-64 packages were built before the shim removal;
their content is unaffected (the shim code only ran on the cross leg) but
their embedded `info/recipe/build.bat` is the pre-removal text.

**Published by the user 2026-10-11:** the 18 files uploaded per host,
`prune-universe.py --apply` (keep 18 / **retained 18** — the 0.16 set
r-zig-toolchain pins — / delete 0), `check-build-alignment.py` → "build
alignment OK" at release 6/7/11, `test.yml` run **38144463412** green on
all six native runners (the cross-built linux-aarch64 and win-arm64 sets,
the latter without the shims, ran their smoke/OpenMP/ABI steps there).
This is the published state; next release = lld 7 / flang 8 / flang-rt 12
(llvm-zig 6), planned as the upstream-zig switch.

## 2026-10-07 — first aligned release built: lld-zig 5 / flang-zig 6 / flang-rt-zig 10 on all six subdirs (zig 0.16.0, LLVM 23.1.1); upload pending the user's go

**Decision (user, 2026-10-06 evening):** r-zig-pixi needs a final zig 0.16
release before any 0.17 work; do a FULL release under the docs/13
one-number-per-release rule. Numbers: llvm-zig 4 (build-only), lld-zig 5,
flang-zig 6, flang-rt-zig 10. No zig run constraint (cannot act on
published builds; run metadata stays minimal — r-zig-pixi pins by build
number).

**What the release carries** (all prepared earlier this session): the
load-dependency allowlist tripwires live in all four build scripts
(docs/18 §6.6); hand-declared `__glibc >=2.17,<3.0.a0` / `__osx >=11.0`
in `run:` of all four recipes (closes the missing floor on linux-aarch64);
`check-stdlib-floor.py` now fails on a MISSING floor; flang-zig ships
`bin/flang-compile.cfg` (+ recipe test); flang-rt-zig: hidden-visibility
CFLAGS/CXXFLAGS on Windows too, `llvm-openmp >=23` in run everywhere, the
four duplicate Windows runtime archives dropped; zig pinned 0.16.0,
feedstock build unpinned (all unix packages record `zig_impl_* 0.16.0
build 20` in `zig-toolchain.txt`; Windows resolved build 20 as well).
`scripts/build-alignment.json`: `release` = 5/6/10, `legacy` deleted,
`next_release` = 6/7/11/5.

**Two tripwire corrections found by the release build itself** (both
genuine allowlist gaps, fixed before any package was accepted):
1. llvm-zig's MLIR runner libraries load each other
   (`@rpath/libmlir_float16_utils.23.1.dylib`, `libmlir_*.so`, `.dll`):
   shared libraries under `$PREFIX/lib` (DLLs in their own dir) may now
   depend on SIBLINGS shipped beside them; executables stay libc-only.
   First osx-arm64 llvm-zig attempt failed at 19:39 on it; all three
   chains were restarted at 19:41–19:43.
2. Windows: LLVM's debuginfod client (`llvm-symbolizer`, `llvm-objdump`,
   `llvm-cov`, `llvm-profdata`, `llvm-addr2line`, `llvm-otool`,
   `llvm-debuginfod*`) imports `CRYPT32.dll` and `WINHTTP.dll` (OS DLLs);
   added to the Windows allowlist (llvm-zig only, never published). The
   first win-64 llvm-zig attempt (1 h 40 min) failed on it at 21:2x;
   kappa restarted at 21:32.

**Builds and checks per subdir** (times are the stage durations; every
stage passed its glibc-ceiling / allowlist / Mach-O-minos / hidden-runtime
/ stdlib-floor tripwires and its recipe test):

| subdir | host | llvm-zig 4 | lld-zig 5 | flang-zig 6 | flang-rt-zig 10 | post-build checks (docs/19 §2a procedure) |
|---|---|---|---|---|---|---|
| linux-64 | gamma native | `zig_c9d7567_4` 38 min | `zig_495485e_5` 3 min | `zig_b4d422a_6` 59 min | `zig_3054d59_10` 3 min | carve → `env -i` compile → zig link → hello/modules/omp_lib_use run (threads=2); runtime probe `.hidden`; allowlist OK; floors OK |
| linux-aarch64 | gamma cross | `zig_7c19dfe_4` 33 min | `zig_ea2e60d_5` 3 min | `zig_22c055e_6` 59 min | `zig_ea2e60d_10` 3 min | static checks only (floor `__glibc >=2.17` now present, allowlist OK, `.hidden`); native run on the ubuntu-24.04-arm runner after upload |
| osx-arm64 | omicron native | `zig_550b590_4` 23 min | `zig_1c2e337_5` 2 min | `zig_3010818_6` 28 min | `zig_a7874a2_10` 3 min | carve → compile → zig link → run OK (libSystem only, minos 11.0); probe "private external"; allowlist OK |
| osx-64 | omicron Rosetta | `zig_a1902e1_4` 44 min | `zig_42a4ac4_5` 4 min | `zig_0257dba_6` 41 min | `zig_e4a4366_10` 7 min | same, x86_64 under Rosetta incl. OpenMP against the x86_64 libomp (threads=2) |
| win-64 | kappa native | `zig_d301e87_4` ~1 h 45 | `zig_21cbb96_5` ~5 min | `zig_0ff6bf8_6` 1 h 35 | `zig_03d85fb_10` ~5 min | carve → compile (PATH = carved bin) → zig link → run OK; one runtime archive shipped; allowlist OK; **Fortran DLL exports 24 = the package's own symbols with the new runtime, identical to build 4** (llvm-readobj A/B); the new archive carries `-exclude-symbols:` directives for its hidden symbols |
| win-arm64 | kappa cross | `zig_c0395dd_4` 81 min | `zig_279c4b1_5` 10 min | `zig_52d3e10_6` 83 min | `zig_1e4a608_10` 12 min | static checks (floors, allowlist on 142–144 PE files at build time and on the extracted packages on gamma, one runtime archive, machine 0xaa64); native run on the windows-11-arm runner after upload |

**Third incident, operational:** the first win-arm64 llvm-zig attempt
(01:02–02:24) built and passed every tripwire, then failed writing the
3.8 GB archive — kappa's disk was full (`os error 112`): the 20 GB work
tree of the earlier failed attempt had stayed in `rb-out\bld` (rb-stage
only cleared it after success) on top of 42 GB of rattler package cache.
Freed 30 GB (stale work tree, old `armout`, cached test envs, the package
cache's extracted copies of old llvm-zig/flang-zig builds, superseded
channel files via `prune-channel.py`), made `rb-stage.sh`/`.bat` clear a
leftover work tree *before* each build, and re-ran the win-arm64 chain only
(02:30–05:37). Chain total on kappa: 10 h wall clock for eight stages.

(The win-64 build strings are unchanged from the previous release because
their variant hash inputs did not change on Windows; the build NUMBER is
what identifies the release.)

**All six subdirs built and checked by 05:40 EDT. Published by the user
the same morning:** the 18 files uploaded per host (docs/14 commands),
`prune-universe.py --apply` (universe = exactly the 18 release files, delete
0 afterwards), `check-build-alignment.py` → "build alignment OK" at release
build 5/6/10 with no legacy map, and `test.yml` run **37610086141**
(2026-10-07 10:53 UTC) **green on all six native runners** — the
linux-aarch64 and win-arm64 packages, cross-built and only statically
checked here, ran their smoke/OpenMP/ABI steps there. This is the
published state; the next release is lld 6 / flang 7 / flang-rt 11.
**Consumer follow-up (same day):** r-zig-pixi re-locked onto 5/6/10 and
passes on every OS; a published r-zig-toolchain will pin the exact builds
(`*_5`/`*_6`/`*_10`; build-number ranges are rejected by pixi/rattler-build
and `[build_number=…]` brackets by libmamba). Three things followed: a
`retain` list in `scripts/build-alignment.json` that `prune-universe.py`
honours (pinned release builds survive the next release); the
`zig_<hash>_<N>` build-string suffix recorded as a contract; and flang-zig's
run dep on lld-zig pinned by build string from build 7 on
(`lld_build` context in its recipe) so a 0.17 lld-zig cannot pair with a
0.16 flang-zig. Also re-ran r-zig-pixi's `atexit` auto-export repro:
reproduces on upstream 0.16.0 and 0.17.0, not filed (docs/12 #7).

## 2026-10-06 (later) — standalone Fortran toolchain proposal from r-zig-pixi: measured on three platforms, docs/19

**Context (user):** r-zig-pixi proposed a conda-free archive carved from
flang-zig + flang-rt-zig (flang compiles, zig links the static runtime).

**Ran:** carved the minimal set from the published files on gamma
(linux-64), omicron (osx-arm64, osx-64 Rosetta) and kappa (win-64) and
tested it with `env -i` / `PATH` = its `bin` only: `hello`, `modules`
(derived types), `use omp_lib`, OpenMP directives all compile on all
three; zig links the static archive and runs everywhere with no lld-zig,
no sysroot, no SDK path, no Windows CRT snapshot (OpenMP against
conda-forge's libomp: threads=2). The flang *driver* link needs more:
Linux `ld.lld` + the 265 MB conda sysroot (without it GLIBC_2.34 on a 2.39
host) + flang-rt's compiler-rt crt objects + `--rtlib=compiler-rt` + the
shipped `lib/libflang_rt.runtime.a` symlink; macOS `SDKROOT` (then Apple
`ld` or `ld64.lld` both work); Windows `ld.lld` + the 14 MB MinGW CRT
snapshot. cfg: Linux and Windows compile with **no cfg at all** (flang-rt
ships the intrinsic-module dir under the driver's default triple name:
`x86_64-conda-linux-gnu`, `x86_64-w64-windows-gnu`); macOS needs the one
`-fintrinsic-modules-path` line (driver triple carries the host OS
version); the flag from zig-fc removes the cfg everywhere. Sizes (zstd
-19): linux-64 43.9 MB, linux-aarch64 41.3, osx-arm64 30.5, osx-64 35.0,
win-64 40.1, win-arm64 35.7 (raw 144–210 MB, the driver binary is
136–196 MB of it). Windows: a zig-linked Fortran DLL exports 24 symbols,
all its own (lld's MinGW auto-export skips archive members) — flang-rt
10's hidden-visibility flags are parity, not a fix; `libomp.dll.a` /
`libatomic.a` exist only for the driver's `-latomic -lomp`. Upstream zig
0.16.0 vs conda's: identical machine code (same explicit flags), bytes
differ in the clang version string only, linked programs differ in
NEEDED (upstream `libc` only vs conda's eight split libs); switching =
own shims (`-mcpu=baseline` is mandatory: plain zig emits native-CPU code
without it), no mirror, no conda-forge wait for 0.17 — a principle
decision, unchanged. OpenMP: `omp_lib.mod` declares 6.0-era entry points
→ recommend `llvm-openmp >=23` on all subdirs in flang-rt 10.
**Recommendation: documented file set + `scripts/carve-fortran-standalone.py`**
(written, tested on all six subdirs; linux-64 tree also relocated from
the tar.zst), no second published artifact (surface, storage, drift vs
build numbers); if a download is wanted later, GitHub release assets
generated from the published `.conda` with build numbers in the name.

**Changed:** docs/19 (new) + `docs/19-file-lists/` (18 full file lists
from `paths.json`), `scripts/carve-fortran-standalone.py` (new),
`packages/flang-zig/recipe/flang-compile.cfg.in` (new) rendered by
build.sh/build.bat into `bin/flang-compile.cfg` + recipe test (ships with
build 6; no rebuild), README index, RESTART_PROMPT.md, r-zig-pixi handoff
§8, this entry.

## 2026-10-06 — vision recorded (docs/18); libomp and dependency trims re-examined with real data; one-build-number-per-release rule; allowlist tripwire patched; lock refreshed

**Context (user):** record the long-term goal — a conda channel of portable
R + statically linked R packages on a libc-only run-time contract (CRAN's
macOS/Windows model on Linux too, zig + flang-pixi as the toolchain) — and
revisit two decisions in its light without acting on them.

**Ran:**
- Fetched the 12 macOS/Windows consumer files from universe and used the 6
  Linux ones in `./channel` (same names), extracted all 18, dumped every
  load-time dependency (`readelf -d`, `llvm-objdump --macho`,
  `pe-resolve-imports.py`); on kappa installed the published win-64 set
  from universe with `pixi exec` and resolved every import per symbol:
  **all 12 executables resolve**. Result (docs/18 §6.1): Linux = glibc's
  eight 2.17-era libraries + loader; macOS = `libSystem.B` only, `minos
  11.0`; Windows = `KERNEL32 ntdll ADVAPI32 SHELL32 ole32 (VERSION)` +
  12 `api-ms-win-crt-*` api-sets; flang-rt ships no shared object anywhere.
  **Finding:** the three linux-aarch64 packages declare no `__glibc` floor
  (cross build lost the run export; `check-stdlib-floor.py` only rejects a
  floor that is too high).
- llvm-zig's `LLVMConfig.cmake` (from the linux-64 package; rb-stage wipes
  the CMake cache): ZLIB 0, ZSTD OFF, LIBXML2 OFF, LIBEDIT 0, FFI OFF,
  HTTPLIB OFF; TERMINFO is gone from LLVM ≥ 19. Nothing to trim.
- conda-forge `llvm-openmp 23.1.2` on all six subdirs (docs/18 §5.1):
  libc-only on Linux (GLIBC 2.17, SONAME `libomp.so`, OMP_*/GOMP_* version
  nodes, 1,385/1,173 exports) and macOS (`@rpath/libomp.dylib`, libSystem,
  11.0, 1,648/1,767); MSVC-built on Windows (`VCRUNTIME140`, `PSAPI`,
  depends `vc14_runtime` + `ucrt`; 788/676 exports; `libiomp5md` alias).
  r-zig-pixi's lock (read-only): `llvm-openmp` is pulled by flang-rt-zig,
  its own `23.*` pin, and on macOS by the `openmp_*` openblas builds +
  `_openmp_mutex *_kmp_llvm` (by name); Linux/win-64 envs also carry
  `libgomp` via `libgcc`. Eight checks listed before a drop-in decision.
  **Decision 4 unchanged.**
- `stdlib('c')` and `compiler('zig')` evaluated (docs/18 §6.3–§6.4):
  hand-declared virtual floors recommended for the 0.17 wave (fixes the
  aarch64 gap; sysroot changes nothing per docs/16 D6); keep
  `compiler('zig')` (no measured binary difference; the wrapper's
  `-mcpu=baseline` is wanted). `python` is build-only.
- Wrote the allowlist tripwire (docs/18 §6.6): four `build.sh` (Linux
  NEEDED ⊆ glibc + loader; macOS LC_LOAD_* ⊆ libSystem), four `build.bat`
  + `check-imports.ps1` (OS DLLs + UCRT api-sets via `llvm-objdump
  --private-headers`; flang-rt asserts no PE image instead). Verified the
  predicates with `scripts/check-load-deps.sh` over the 18 extracted
  packages (52 images, 0 violations) and a negative control (conda-forge
  win libomp fails on `VCRUNTIME140`). **No rebuild** — effective with the
  0.17 wave.
- Build numbers: documented the per-subdir spread and its cause in docs/13
  (spec-string hash → rebuilds collide without a bump; partial rebuilds to
  save 1–3.5 h/subdir and storage), the new rule (one number per package per
  release; hotfixes declared), next numbers lld 5 / flang 6 / flang-rt 10 /
  llvm 4 in the recipe comments, docs/14 in one-number-per-package format,
  `scripts/check-build-alignment.py` + `build-alignment.json` (universe
  today: "build alignment OK" against the declared legacy spread).
- `pixi update` (all environments): rattler-build **unchanged at 0.76.1**
  (so no dry stage needed), python 3.14.6 → 3.14.8 (+ `libpython`), cmake
  4.4.2 → 4.4.4, zig_impl/zig_* 0.16.0 build 9 → **20** in `zig-probe`,
  libcxx 22.1.8 → 23.1.2 in the macOS default env, patchelf 0.17 → 0.19,
  libgcc/libstdcxx 16.1 → 16.2. **No `zig_impl_*` 0.17.0 on the main label**
  (0.16.0 build 20, 2026-10-03, is the newest; 0.17.0 exists only under
  `label/zig_dev`) — the 0.17 wave stays blocked.

**Changed:** docs/18 (new), docs/13, docs/14, docs/11 (items 7–8), README
index, RESTART_PROMPT.md, this entry; `packages/*/recipe/build.sh`,
`build.bat`, `check-imports.ps1` (new ×4), `recipe.yaml` (comments only);
`scripts/check-build-alignment.py`, `build-alignment.json`,
`check-load-deps.sh` (new); `pixi.lock`; r-zig-pixi handoff §7. Later the
same day: GitHub Actions bumped to current releases (checkout v4→v7,
upload-artifact v4→v7, download-artifact v4→v8, setup-pixi v0.10.2→v0.11.0)
in `build.yml`, `test.yml`, `actions/stage/action.yml`; release notes read —
no input we use changed (downloads by name, no `auth-*`, no
`pull_request_target`); actionlint clean; proof is the next `test.yml` run
after the push.
**Runner images: keep as they are (user, 2026-10-06)** — explicit pins
(`ubuntu-24.04[-arm]`, `macos-15[-intel]`, `windows-2025`, `windows-11-arm`),
never `-latest` (`ubuntu-latest` → 26.04 in Nov 2026, `macos-latest` is
already 26); the oldest GA image is the better floor test, omicron covers
macOS 26. Revisit on a `macos-15-intel` deprecation notice (→
`macos-26-intel`), or add a `macos-26` row to `test.yml` if newest-SDK
coverage is wanted.

## 2026-10-03 — zig 0.17.0 released on ziglang.org; docs/17 cross-checked, verdict unchanged

**Ran:** read the release notes; probed the official `x86_64-linux` tarball
(2.17 target → GLIBC_2.2.5; static libc++; aarch64 `wcstold` and
`__C_specific_handler` fixed upstream, not just on conda-forge's track;
lld-link still the COFF linker; `ZIG_LIB_DIR` in `zig env`); checked that
`zig cc -O2` still vectorizes loops (the notes' disabled loop-vectorization
workaround is the Zig compiler's own pipeline). Notes confirm LLVM 22.1.8,
glibc 2.44, Darwin 15.0+ as the std floor (hence the 15.0 default), the
configurer/maker split with `poisonCache`/`dependOn*` as the remedy
r-zig-pixi needs. **Still waiting for conda-forge's main-label package**
before any pin change (docs/17 §7).

**Changed:** docs/17 §7, this entry.

## 2026-10-02 — zig 0.17.0 tagged: impact assessed (docs/17), nothing changed yet

**Ran:** a six-reader workflow over the 0.16.0→0.17.0 source diff and the
feedstock's `dev` branch, two refuters per impact (cut short by usage
credits after the flang-pixi items and r-zig RZ-01…06), plus probes of the
conda-forge `zig_dev` 0.17 snapshot on gamma (linux + cross-Windows) and
omicron. **Verdict: look now, change nothing** — no main-label 0.17 exists
(snapshots only, version string identical). Facts: LLVM/clang/lld 22, libc++
22.1.8, mingw-w64 15 (+`-D__CRT__NO_INLINE`), glibc abilists 2.44, macOS
default floor 15.0 (shim matters more), shared-libc++ patch still on the
feedstock track and the ZIG_LIB_DIR mirror still beats it (measured), the
2.17 target form unchanged (measured), aarch64 `wcstold` and
`__C_specific_handler` fixed on the dev track (measured → two shims retire in
the 0.17 wave), native win-arm64 zig exists on the dev track, `zig cc` still
links COFF with lld-link. r-zig-pixi: build.zig breaks on 0.17
(`install_prefix` and `pathFromRoot` removed) and must poison or declare its
configure inputs (cached configurer).

**Changed:** docs/17 (new), docs/README index, this entry; next: the
mirror sanity-check hardening and the "13.0" comment fixes (docs/17 §6.1).

## 2026-10-01 (later) — consumer follow-up: `native.<min>` verified, `___dso_handle` trap, runtime symbol re-export; static-only + hidden flang-rt is now the plan

**Context:** r-zig-pixi closed its macOS deployment-target investigation
(docs/16 §3d) and asked whether flang-pixi wants to hide the ~1,100 runtime
symbols every statically linked Fortran `.so` re-exports.

**Ran (omicron, flang-zig `_5`, flang-rt `_8`; gamma, linux-64 `_2`/`_4`):**
- Re-export counts: Linux `.so` 1,238 exports (1,142 runtime), macOS dylib
  828 (808).
- Hiding at link time: Linux version script via zig+lld → 25 exports left
  (`--exclude-libs` rejected by zig); macOS: zig's Mach-O linker accepts
  but ignores `-exported_symbols_list`, rejects `-unexported_symbols_list`
  and `-hidden-l`. Apple's ld honours `-hidden-lflang_rt.runtime` only via
  `-l`, which picks the dylib.
- **`flang -shared obj <dir>/libflang_rt.runtime.a` through Apple's ld
  fails** (`fixup error (kind=arm64_adrp_lo12) at
  __GLOBAL__sub_I_external_unit.cpp … target '___dso_handle'`) with `_4`
  and `_8` alike: zig-built dylibs export `___dso_handle` (Apple-built ones
  do not), the driver adds `-lflang_rt.runtime` and the resource dir, and
  ld binds the archive's static initializer to the dylib's export. Links
  fine with the dylib off the search path, with `-fuse-ld=lld`, and under
  zig's linker. R's `SHLIB_FCLD=$(FC)` on macOS is exactly this path.
- flang-rt has no visibility option (hidden only for CUDA offload objects).

**Decision (user, 2026-10-01 evening): go.** flang-rt build 9 =
`FLANG_RT_ENABLE_SHARED=OFF` and `-fvisibility=hidden
-fvisibility-inlines-hidden` in CFLAGS/CXXFLAGS (compiler-rt builtins in the
same runtimes build already hide theirs), no `lib/` symlink for a shared
runtime, two new tripwires at the end of build.sh (no
`libflang_rt.runtime*.so|dylib` under `$PREFIX/lib`; the archive's
`_FortranAioBeginExternalListOutput` is `.hidden` / "private external").
Windows was already static-only and keeps its builds (`_4` win-64, `_7`
win-arm64). **Built and uploaded in 12 minutes**: gamma linux-64 (4 min,
123 ELF files tripwire-clean) + linux-aarch64 cross (3 min, 586 steps);
omicron osx-arm64 (4 min) + osx-64 under Rosetta (8 min), all with
`stdlib floor OK` and `runtime tripwire OK`. On universe: linux-64
`zig_501841f_9`, linux-aarch64 `zig_852aba2_9`, osx-arm64 `zig_eb63498_9`,
osx-64 `zig_79df4ff_9`.
**Consumer verification from universe:** linux-64 — zero shared runtime
files, a Fortran `.so` linked by zig exports 2 symbols (was 1,238; 0 runtime
symbols), the flang driver's `-lflang_rt.runtime` resolves to the archive,
`flang h.f90` runs with NEEDED libm/libc only, GLIBC_2.16. osx-arm64 — zero
shared runtime files; zig link (archive path or `-l`) exports 4 symbols;
**the flang driver through Apple's `ld` now links both the archive path and
`-lflang_rt.runtime` forms** (was the `___dso_handle` fixup error), results
depend on `libSystem` only; archive members are "private external".
**`test.yml` run 36946778124: all six targets green** (the four unix
runners solved flang-rt `_9`; smoke + OpenMP everywhere, ABI probe on
unix). universe pruned to the 18 live files (flang-rt `_4`/`_5`/`_8`
removed).

**Changed:** docs/11 items 9–10, docs/16 §3d, this entry; r-zig-pixi
handoff §6.

## 2026-10-01 — consumer reconciliation: flang's macOS floor and the runtime archive (measurements, no builds)

**Context:** r-zig-pixi adopted static libc++ everywhere on 2026-09-30 and
reported back on the handoff's §6 with corrections and three questions.
Answered after measuring on omicron (flang-zig `_5`, flang-rt `_8`, zig
`_19`); the reconciled text is in r-zig-pixi's `FLANG_PIXI_HANDOFF.md` §6
and docs/16 §3c, consumer rules in docs/11 items 9–10.

**Ran / found:**
- `flang -c` on macOS stamps `LC_BUILD_VERSION minos` with the host SDK's
  version (26.0 on omicron). `MACOSX_DEPLOYMENT_TARGET=13.0`,
  `-mmacos-version-min=13.0`, `--target=arm64-apple-macos13.0` → 13.0. The
  flag beats the env var (flag 11.0 + env 13.0 → 11.0, silently); the last
  flag wins. So a `flang.cfg` default would override consumers' env — not
  adopted; consumers put the flag in FFLAGS instead.
- zig's Mach-O linker stamps the link target's floor over newer objects
  with no warning (26.0 object into `-target aarch64-macos.13.0` → 13.0);
  Apple's `ld` warns ("built for newer 'macOS' version") and stamps 13.0.
- flang's own macOS link runs Apple's `ld`, needs `SDKROOT` ("library
  'System' not found" without it), links `@rpath/libflang_rt.runtime.dylib`
  with an absolute rpath to the env's `lib`; `-fuse-ld=lld` works but still
  needs the SDK's `libSystem.tbd`.
- `-L<resource dir> -lflang_rt.runtime` via zig picks the dylib on macOS.
  Our Linux packages also ship the `.so` beside the `.a` in the resource
  dir (`FLANG_RT_ENABLE_SHARED=ON`). Proposal, pending the user's call: a
  static-only runtime on all six subdirs (flang-rt build 9; the flang
  driver then links the archive by itself; one less relocation trap; the
  hermeticity goal has no use for the shared runtime). Consumer rule either
  way: link the archive path.
- Windows correction from the consumer: the real
  `x86_64-w64-mingw32-zig.exe` defaults to the gnu ABI; MSVC-default and
  flag-dropping are the `zig_win-64` wrapper's only. docs/16 D3 reworded.
- Build numbers per subdir are what universe holds since the 2026-09-30
  prune (18 files; docs/14): the static-libc++ rebuild changed numbers on
  the two macOS subdirs only, Linux/Windows were static already.

**Changed:** docs/06, 11, 16, this entry; r-zig-pixi handoff §6 (owned
here). No packages touched.

## 2026-09-30 (later) — static libc++ on every subdir: ZIG_LIB_DIR mirror, macOS floor fix, two tripwires; both macOS chains rebuilding

**Decision (user):** yes to making flang-zig use zig's bundled libc++
instead of conda's shared one (docs/16 §3b).

**Ran:** validation only before the rebuild — the mirror block inside a
gamma env that *has* `libcxx` (wrapper C++ hello: static, GLIBC_2.17, no
`libc++.so.1`); the same on omicron (exe + dylib link only libSystem,
exceptions work, minos 11.0); the rendered flang-rt macOS shim rewrites
both `--target=arm64-apple-darwin20.0.0` and `-target …` to
`aarch64-macos.11.0-none` (only that form carries the floor through the
wrapper: `-mmacosx-version-min`, `-mmacos-version-min`,
`MACOSX_DEPLOYMENT_TARGET`, `arm64-apple-macos11.0`, `-platform_version`
all measured ineffective or rejected); the Linux tripwire passes the
published `flang-23` and fails a shared-libc++ binary; the Mach-O tripwire
fails the current osx-arm64 flang-rt `_4` ("built for macOS 13.0 > declared
floor 11.0") and passes a static test prefix.

**Changed:** four `build.sh` (mirror block after the ZIG_CC check; macOS
rpath comments; flang-rt shim; tripwires at the end; llvm-zig build-info
says static), four `recipe.yaml` (no `libcxx` anywhere; llvm 3, lld 4,
flang 5, flang-rt 8), docs/11/13/14/16. Chain driver
`~/chain-osx-static.sh` on omicron (status
`/tmp/flang-pixi-logs/chain-osx-static.status`): osx-arm64 native then
osx-64 under Rosetta, prune, upload of the consumer set. Started 08:35
EDT.
**osx-arm64 result (10:55 EDT):** llvm 25 min, lld 4, flang 28, flang-rt
3 (two stage restarts in between: omicron's GitHub link fell to 4 KB/s and
ssh dropped for ~50 min; fixed by keeping rattler-build's `src_cache`
across stages in rb-stage.sh/.bat and seeding it from a gamma fetch —
key `2b82154e31a6401`, see memory/kappa-transfer-constraints). Every
stage passed the Mach-O tripwire (677/678/679/711 files); the flang-rt
shim logged `arm64-apple-darwin20.0.0 -> aarch64-macos.11.0-none`.
Inspected: `flang-23`, `ld.lld`, `libflang_rt.runtime.dylib` depend only
on `/usr/lib/libSystem.B.dylib`, every member of the runtime archive is
minos 11.0, packages declare `__osx >=11.0` only (no libcxx). Uploaded:
lld `zig_a177b76_4`, flang `zig_e52f94e_5`, flang-rt `zig_eb63498_8`.
**GHA run 36732819993 (macos-15): smoke + OpenMP + ABI probe PASS**
against those builds — first all-static macOS toolchain of the project.
osx-64 chain (Rosetta) started 10:55.
**osx-64 result (12:26 EDT):** llvm 39 min, lld 4, flang 41, flang-rt 7
under Rosetta, all tripwires green, shim `x86_64-apple-darwin13.4.0 ->
x86_64-macos.11.0-none`; `flang-23`/`ld.lld`/runtime dylib depend only on
libSystem, archive members minos 11.0, depends `__osx >=11.0` only.
Uploaded lld `zig_5732dad_4`, flang `zig_705a114_5`, flang-rt
`zig_79df4ff_8`. **GHA osx-64 run 36744295319 (macos-15-intel): smoke +
OpenMP + ABI probe PASS.** Both macOS subdirs now ship static libc++ at
the 11.0 floor with no libcxx dependency; Linux/Windows unchanged (they
already were) but now guarded by the same tripwires on their next build.
Pushed as 91064c8 (user); **full six-target `test.yml` run 36799131977 on
that commit: all six green** (smoke + OpenMP everywhere, ABI probe on the
four unix runners) with the static-libc++ macOS packages on universe.
**universe pruned (user supplied a key with the delete scope):** 14 dead
files removed via `batchDeletePackageVariants` (osx-arm64/osx-64 dynamic-
libc++ sets, every pre-fix win-arm64 build); the channel now holds exactly
the 18 live consumer files (docs/14). `scripts/prune-universe.py` encodes
the rule (newest build per subdir) with a dry run by default.

## 2026-09-30 — zig-feedstock deviations reviewed (build 19); two flang-pixi findings, no builds run

**Ran:** compile probes of conda-forge `zig 0.16.0` build 19 on gamma
(with/without `libcxx`, with sysroot 2.17/2.28), omicron and kappa, plus a
read of the feedstock's `recipe.yaml` / `NOTES.md` / `PATCH_MANIFEST.yaml`
/ wrapper sources at `d24562f`. Written up as
[16](16-zig-feedstock-deviations-2026-09.md).

**Result:** the feedstock's `Lld.zig-prefer-shared-libcxx` patch makes
every native `zig c++` link prefer a conda `libc++` when one is in the env
(no opt-out; `-static-libstdc++` ignored, `-stdlib=` stripped by the
wrapper). Linux: our binaries are static only because `libcxx` is absent
from the Linux host envs — adding one dependency would flip them to
`NEEDED libc++.so.1` without rpath, unnoticed by current checks. macOS:
`zig_impl_osx-*` run-depends on `libcxx`, so our published `flang-23`/
`ld.lld` already link `@rpath/libc++.1.dylib` (rpath `@loader_path/../lib`,
run dep `libcxx >=21` — consistent, but not the static picture ADR-1
assumed). **Bug:** `libflang_rt.runtime.{a,dylib}` on osx-arm64 (`_4`) and
osx-64 (`_5`) are built for **minos 13.0** while declaring `__osx >=11.0`
(flang/lld are 11.0): flang-rt's build.sh passes
`CMAKE_*_COMPILER_TARGET=${CONDA_TOOLCHAIN_HOST}` on macOS and the wrapper
drops the version when translating a conda triple, so zig's default 13.0
wins over `MACOSX_DEPLOYMENT_TARGET`. Windows unaffected (we always pass
`--target=*-windows-gnu`; the wrapper's MSVC default fails with
`WindowsSdkNotFound` on SDK-less machines). A conda sysroot in the env
changes nothing (zig's own 2.17 headers/stubs are used) — docs/13 holds.

**Changed:** docs/16 (new), docs/README, docs/13 pointer, this entry;
r-zig-pixi handoff addendum. Not yet changed: flang-rt-zig build.sh macOS
target, the Mach-O minos and `NEEDED libc++` tripwires, the osx flang-rt
rebuilds (docs/16 §4, item 1).

## 2026-09-19 (later) — osx-arm64 consumes flang-zig: r-zig-pixi builds R with it at -O2, lapack.R + contract suite PASS; the -O1 cap is gone

**Ran:** on omicron (macOS 26.4.1, arm64, native), r-zig-pixi working
tree with `[target.osx-arm64.dependencies]` swapped `gfortran` →
`flang-zig` + `flang-rt-zig` (23.1.1 from `universe`), vendored config
regenerated from a real configure with flang, then `pixi run build`,
`smoke`, `contract`, `check`, `verify-package`.

**Result:** PASS across the board. `check`'s lapack.R passes with R's
LAPACK compiled by flang-zig at **-O2** — the test that caught gfortran's
zgesdd miscompile on this platform — and the contract suite (minqa's
package Fortran through `$(FLIBS)` = `-L<conda>/lib/clang/23/lib/darwin
-lflang_rt.runtime -lm`) passes. The standalone bundle relocates.

**Diagnosis:** the four interface contracts hold on osx-arm64 with one
shape difference worth knowing: the resource-dir subdir is `darwin`, not
a triple, so consumers must glob `lib/clang/*/lib/*/`. r-zig-pixi links
`libflang_rt.runtime.a` statically and adds zig's libc++ to the modules
that carry it (Q5: no second dynamic C++ runtime enters the process).
flang's `-Wfolding-failure` warnings on `exp(real(kind=8))` in three R
sources are noise.

**Changed:** r-zig-pixi only (build.zig FortranCompiler dispatch,
pixi.toml/recipe swap, vendored osx-arm64 configs; record in its
`.github/devdocs/consolidation/PHASE2_FORTRAN.md`).

**Resolves / opens:** docs/11's osx-arm64 goal is met on the R side;
next-action 2 continues with osx-64 (Rosetta on omicron), then win-64.
Table row updated.

---

## 2026-09-19 — r-zig-pixi's full package-compilation contract passes on R built with flang-zig 23.1.1 (linux-64); r-zig-pixi PR #6 merged (5-platform hosted CI)

**Ran:** in r-zig-pixi's `flang-zig-validation` worktree on gamma
(linux-64, native): `pixi run build` then `pixi run contract` with the
linux-64 Fortran deps swapped `flang`/`flang-rt_linux-64` →
`flang-zig`/`flang-rt-zig` 23.1.1 from
`file:///home/luciorq/projects/flang-pixi/channel` (channel prepended in
pixi.toml). No other change on the R side.

**Result:** PASS. `dist/R-4.6.1-slim-zig` built end-to-end and
`build/testlib-slim/` held all five contract packages — Rcpp (runtime C++
compile via Makeconf), data.table (OpenMP), minqa (Rcpp-dependent +
package Fortran through `$(FLIBS)`), pak (recursive R invocation, quoted
-D flags), ps. Same bar conda-forge flang passes; zero R-side code
changes — a dependency swap only. (Recorded after the fact from the
artifacts present in the worktree; the worktree and branch were retired
the same day, its three-file diff kept at
`/data/gamma/luciorq/workspaces/temp/r-zig-validation-uncommitted.patch`.)

**Diagnosis:** the four interface contracts in
[11-r-zig-integration.md](11-r-zig-integration.md) (binary named
`flang`, runtime in the clang resource dir, explicit FLIBS, no name
collisions) hold for the heaviest real consumer available. Incidental and
unrelated to flang: a fresh solve pulled pango 1.58 + split libharfbuzz
14.3, which break R 4.6.1's cairo compile — r-zig-pixi now pins pango
1.56.* / harfbuzz 14.2.*; any other R-building repo should before its
next lockfile refresh.

**Also this day (r-zig-pixi PR #6, merged):** linux-aarch64 and osx-64
became first-class hosted-CI legs alongside linux-64/osx-arm64/win-64, so
every platform in the Fortran-convergence plan (docs/11 + r-zig-pixi's
`.github/devdocs/consolidation/PLAN.md`) now has a CI harness. Three
findings there matter to this project too: (1) conda's cross *sysroot*
lib dirs (which ship a glibc) leak from gfortran's FLIBS into
R_LD_LIBRARY_PATH on gfortran platforms — foreign libc at exec; (2)
gfortran + a glibc ≥ 2.30 sysroot auto-pre-includes
`finclude/math-vector-fortran.h` and -O2 loop vectorisation then emits
libmvec `_ZGVnN2v_log` calls that a 2.17-floor link can never resolve
(`-fno-tree-loop-vectorize` is the targeted fix; flang has no such
pre-include); (3) zig's Mach-O linker on x86_64 emits zero headerpad, so
every `install_name_tool` edit fails unless the link passes
`-headerpad_max_install_names`.

**Changed:** nothing in this repo. r-zig-pixi: `main` (PR #6), pango/
harfbuzz pin, consolidation docs.

**Resolves / opens:** closes next-action 7 (glibc-ceiling upstreamed);
next-action 2 (consume flang-zig off linux-64) is now unblocked on the CI
side and is r-zig-pixi PLAN.md Phase 2, osx-arm64 first.

---

## 2026-09-17 — landscape review; no builds run; docs refreshed

**Decisions taken later the same day (user):**
- `llvm-zig` is never published (confirmed).
- The **22.1.8 chain is NOT published** — prefix.dev storage. **LLVM 23.x is
  the first published generation.** All four recipes bumped to 23.1.1
  (tarball sha256 851b3d70…, same as conda-forge flang-feedstock 23.1.1),
  build numbers reset to 0. Checked against the 23.1.1 tree: the MinGW
  RTBuilder.h `_MSC_VER` guard is unchanged (patch still needed), the osx
  `-exported_symbols_list` and `-sectcreate` seds still match; the
  `NOT APPLE AND ARG_SONAME` sed no longer matches (harmless no-op, static
  build). linux-64 stage 1 at 23.1.1 started on gamma
  (log: /data/gamma/luciorq/workspaces/temp/logs/llvm-zig-23.1.1-linux-64.log).
- The repository is public on GitHub → **hybrid CI decided** (assessment
  in docs/08): GHA is the production path for linux-aarch64 (native on
  `ubuntu-24.04-arm`), win-arm64 validation (`windows-11-arm`), publishing
  and PR gates; gamma/omicron/kappa stay primary for linux-64, osx-*,
  win-64 until a measured GHA stage 1 fits the 6 h cap. osx-arm64 runners
  (3 cores, 7 GB) are a poor fit for the highest-value target.

**Done later the same day:**
- **First 23.1.1 regression found and fixed: intrinsic `.mod` files moved.**
  osx-arm64 smoke at 23.1.1 build 0: `hello.f90` PASS, `modules.f90` (derived
  types) FAIL — `error: runtime derived type info descriptor was not
  generated and skipExternalRttiDefinition and ignoreMissingTypeDescriptors
  options are not set`, then `Abort trap: 6`. Cause: in LLVM 23 the
  intrinsic modules (`__fortran_type_info.mod` & co) are no longer
  installed by flang into `include/flang/` (22.1.8 flang-zig: 15 .mod
  files; 23.1.1: 0) but by **flang-rt** into
  `lib/clang/23/finclude/flang/<LLVM_DEFAULT_TARGET_TRIPLE>/`, where the
  runtimes CMake picks the *build host* triple (`arm-apple-darwin25.4.0`
  on omicron). The driver's default lookup (`ToolChain::
  getDefaultIntrinsicModuleDir` → `getTargetSubDirPath`, clang 23) accepts
  only a directory named exactly after its own triple
  (`arm64-apple-macosx26.0.0` on macOS — includes the OS version, so no
  fixed name can match; Linux native happens to match
  `x86_64-unknown-linux-gnu`). Verified on omicron: passing
  `-fintrinsic-modules-path <that dir>` makes `modules.f90` compile.
  Fix (flang-zig + flang-rt-zig → build 1): flang-rt-zig renames the
  finclude dir to `${CONDA_TOOLCHAIN_HOST}` (+ a link under the exact
  Linux driver triple), flang.cfg gains
  `-fintrinsic-modules-path <CFGDIR>/../lib/clang/23/finclude/flang/<conda triple>`
  on all platforms, and flang-rt-zig's recipe test now compiles+runs
  `modules.f90` (derived types) so this class can't ship again.
  linux-64 build 0 smoke **also failed** the same way even though flang-rt
  had installed `finclude/flang/x86_64-unknown-linux-gnu/`: our driver's
  own triple is `x86_64-conda-linux-gnu` (`flang -v` → `-triple
  x86_64-conda-linux-gnu`), so the exact-match lookup misses there too.
  With the rename to the conda triple the default lookup now matches on
  Linux as well; the cfg line is the belt over those braces. Rebuilds at
  build 1 queued behind the running chains on gamma (`chain-linux-64-fix.sh`)
  and omicron (`chain-osx-fix.sh`); the aarch64 cross chain, the osx-64
  chain and kappa's win-64 chain pick the fixed scripts up at their flang
  stage automatically.
- **osx-arm64 23.1.1 build 1: smoke PASS** (hello + modules, 18:10 EDT) —
  the intrinsic-module fix verified on the platform that found the bug.
- kappa win-64 flang 23.1.1 attempt 1: compiled fine (87 min) but died at
  the last line — the new `-fintrinsic-modules-path <CFGDIR>/...` in
  build.bat's powershell one-liner was parsed by cmd as an I/O redirection
  (`0<CFGDIR 1>/../lib/clang`): cmd toggles quote state on every `"`,
  escaped or not, so the inner `\"` put `<CFGDIR>` outside quotes.
  Rewritten with PowerShell single-quoted strings + `[char]10` (no inner
  double quotes). Relaunched 20:49 EDT.
- **win-64 23.1.1 complete: smoke PASS** (hello + modules via a throwaway
  pixi env on kappa, 22:30 EDT; flang-zig build 1 with the fixed cfg,
  flang-rt-zig build 1 whose recipe test also ran modules.f90). The
  win-arm64 cross chain (rb-arm.bat via per-package SYSTEM tasks
  `rbarm-<pkg>`, driven from gamma by `kappa-arm-driver.sh`) started right
  after.
- **Local channels pruned** (new `scripts/prune-channel.py`: keep the newest
  build per package, re-index via publish-crossbuilt.py): every 22.1.8
  package and the 23.1.1 build-0 flang/flang-rt deleted on gamma
  (linux-64, linux-aarch64), omicron (osx-arm64, osx-64) and kappa
  (win-64); win-arm64 waits for its 23 chain. gamma's `aarch64out` and
  omicron's `flang-pixi-osx64out` removed. Channel sizes now ~0.7–0.95 GB
  per subdir. The 22.1.8 generation no longer exists anywhere.
- **win-arm64 23.1.1 cross chain complete on kappa** (2026-09-18 01:57 EDT;
  llvm 89 min, lld 12, flang 89, flang-rt 14; packages in
  `channel/win-arm64`, 22.x pruned). Inspection of the packages then showed
  the Windows-side finclude rename had **never run**: cmd's `for /d` only
  accepts a wildcard in the last path component, so
  `"…\clang\*\finclude\flang\*"` matched nothing (and the follow-up
  existence check matched nothing either, so nothing failed). win-64 works
  anyway because its dir is named `x86_64-w64-windows-gnu` == the driver's
  own triple (default lookup). win-arm64 is broken twice over: both
  `lib\x86_64-w64-windows-gnu\libflang_rt.runtime.a` and the finclude dir
  carry the BUILD host's triple (the same class as the linux-aarch64 rename
  in build.sh — never ported to build.bat, and never caught because
  win-arm64 has never been executed). build.bat now uses nested loops,
  renames both to `<arch>-w64-windows-gnu`, copies the modules to the
  `<arch>-w64-mingw32` name flang.cfg references, and fails loudly if either
  is missing. flang-rt-zig → **build 2** (Windows-only change; unix build 1
  stays correct). Rebuild driver: `kappa-rt-driver.sh`
  (`chain-winrt2.status`).
- **Published to prefix.dev `universe`** (consumer set only): linux-64,
  linux-aarch64 (gamma), osx-arm64, osx-64 (omicron) — all three packages
  each, verified in the channel repodata. kappa's own upload silently sent
  only win-64 flang-rt (two runs, rc 0, empty log — unexplained); the
  Windows lld/flang packages were re-uploaded from gamma — which also
  printed nothing. Resolution via the prefix.dev GraphQL API
  (`packages(filters:{name:{eq:…}}){variants(includeHidden:true)}`): **all
  18 variants exist on the server** (6 subdirs × lld/flang/flang-rt, none
  hidden, yanked or quarantined; the win ones from kappa's *first* upload
  at 06:05–06:07 UTC). Only the win-64/win-arm64 `repodata.json` lags
  behind (async re-index; win-arm64 still 404 as a subdir). Nothing to fix;
  re-check later. **02:40 EDT: win-64 and win-arm64 repodata now serve all
  three packages** — universe carries the full 23.1.1 consumer set on all
  six subdirs. The flang-rt build-2 Windows packages are still to come.
- **Windows flang-rt build 2 done and verified** (2026-09-18 02:46 EDT):
  win-64 `zig_03d85fb_2` (recipe test hello+modules PASS) and win-arm64
  `zig_1e4a608_2` (cross). Package inspection: modules under both
  `finclude/flang/<arch>-w64-windows-gnu` and `<arch>-w64-mingw32`, runtime
  under `lib/<arch>-w64-windows-gnu` — for aarch64 too, which the build-1
  package got wrong. win-64 smoke re-run: PASS. Both uploaded to universe
  from gamma; local win channels pruned to build 2. **The 23.1.1 consumer
  set on prefix.dev `universe` is now final for all six subdirs**
  (linux/osx flang-rt at build 1, Windows at build 2, flang build 1, lld
  build 0 everywhere).
- **2026-09-18 11:00 — the pixi build path ignored our variants (it only
  reads manifest tables, never `recipe/variants.yaml`); build path switched
  to standalone rattler-build; linux-64 + osx-arm64 consumer sets
  rebuilding.** Found while wiring the GHA test workflow: installing
  `flang-zig==23.1.1` from universe on linux-64 with `sysroot_linux-64=2.17`
  cannot solve — the package depends on `sysroot_linux-64 >=2.28` and
  `__glibc >=2.28,<3.0.a0`, i.e. **it would refuse to install on the
  glibc-2.17 servers this project exists for**, although its binaries are
  floored at 2.17 (tripwire). Every package built through `pixi publish`
  is affected (osx-arm64: `__osx >=13.0` instead of 11.0); everything built
  with standalone rattler-build is correct.
  **Re-examined the same day (five measured builds of lld-zig, table in
  docs/06):** pixi derives `c_stdlib`/`c_stdlib_version` from the
  platform's `__glibc`/`__osx` virtual packages (pixi defaults 2.28 /
  13.0; `pixi_core/workspace/stdlib_variants.rs`) and inserts them unless
  the manifest's `[workspace.build-variants]` already set the key
  (`variant_configuration.entry(key).or_insert_with`); `--variant-config`
  files rank below that (measured: no effect on hash or metadata);
  manifest tables — incl. per-platform `[workspace.target.linux.
  build-variants]` — reproduce the standalone hash `zig_db819e7` and
  `__glibc >=2.17` exactly; declaring `glibc = "2.17"` on `platforms`
  also derives 2.17 but makes the host solve fail (the 2.17 virtual
  platform rejects deps with higher floors, e.g. the pixi-built llvm-zig).
  So the pixi route *could* be made correct with manifest tables, at the
  cost of maintaining every variant twice (TOML for native pixi builds,
  YAML for cross/CI standalone builds). **Decision (layout c):** standalone
  rattler-build everywhere — `pixi run build-*` = `scripts/rb-stage.sh`
  (`rb-stage.bat` on Windows), `recipe/variants.yaml` the single source,
  per-package `pixi.toml` manifests deleted, and a new tripwire
  `scripts/check-stdlib-floor.py` (rb-stage + the CI stage action) that
  fails any package whose `__glibc`/`__osx`/`sysroot_*` floor exceeds the
  recipe's `c_stdlib_version` (verified: passes the standalone lld-zig,
  fails the pixi-built one). Build numbers bumped (lld 1, flang 2,
  flang-rt 3) so solvers prefer the corrected files; the wrong linux-64 /
  osx-arm64 files on universe (`lld-zig zig_3ab91ef_0`, `flang-zig
  zig_2190fa2_1`, `flang-rt-zig zig_1e79d9a_1`; `zig_a8c41ae_0`,
  `zig_071b5f1_1`, `zig_a618626_1`) must be deleted by the user (key lacks
  `channel:delete-package`). Chains: `chain-linux-64-rb.sh` (gamma),
  `chain-osx-arm64-rb.sh` (omicron). win-64 was pixi-built too but has no
  affected run dependency (win variants carry no stdlib floor); rebuild it
  on the next natural occasion.
  **osx-arm64 rebuilt and published 11:38 EDT**: lld `zig_a177b76_1`,
  flang `zig_e52f94e_2`, flang-rt `zig_eb63498_3`, all `__osx >=11.0`,
  smoke PASS; verified on universe next to the old 13.0 files.
  **linux-64 rebuilt and published 12:07 EDT**: lld `zig_db819e7_1`,
  flang `zig_16e4e22_2`, flang-rt `zig_501841f_3`, all `__glibc >=2.17`
  (flang: `sysroot_linux-64 >=2.17`), smoke PASS; verified on universe next
  to the old 2.28 files. Universe now carries a correct 23.1.1 consumer set
  on all six subdirs; the six superseded files remain until deleted.
- **2026-09-19 — first native CI run of the published packages** (test.yml
  run 35443411628, all six runner labels; `PREFIX_API_KEY` stored as repo
  secret): **linux-64, osx-arm64, win-64 green** (smoke incl. derived types,
  OpenMP incl. `use omp_lib`, ABI probe on unix). **linux-aarch64 and
  osx-64 failed** on derived types: their flang-rt build 4 still had the
  build host's finclude directory name and no omp_lib — build.sh keyed the
  rename on `CONDA_TOOLCHAIN_HOST`, which is only set on the native branch,
  so the guard was silently false on the cross build and on the Rosetta
  build that rattler-build classified as cross (rb-stage.sh had not passed
  `--build-platform osx-64`). Fixed: triple derived from `target_platform`
  unconditionally, missing finclude now fatal, rb-stage.sh always passes
  `--build-platform`; **flang-rt build 5 rebuilt for those two subdirs
  only** (linux-aarch64 `zig_852aba2_5` verified + uploaded 08:46 EDT;
  osx-64 in progress). **win-arm64 — first execution ever — installs, but
  `flang --version` exits 1 with no output** (an executable load failure on
  Windows, not a compile error). Added a Windows-only diagnostics step to
  test.yml (`scripts/ci-diag-win.ps1`: exit code, PE machine, DLL imports)
  to classify it on the next run; needs a push.
  **linux-aarch64 validated on real hardware (run 35443871436, 08:5x EDT):
  smoke PASS, OpenMP PASS (`threads=3 max=3` through omp_lib), ABI probe
  PASS (zig cc ↔ flang, aarch64).** The "built but unvalidated" caveat that
  platform carried since 2026-09-04 is closed.
  **osx-64 validated on a real Intel Mac (run 35444075028, 09:0x EDT)** with
  flang-rt `zig_79df4ff_5`: smoke, OpenMP and ABI probe all PASS — the
  first non-Rosetta proof for that subdir. Five of six subdirs are now
  proven on native hardware; win-arm64 remains.
  win-arm64 static analysis (packages pulled from universe, PE headers
  parsed on gamma): `flang.exe` (155 MB), `flang-23.exe`, `ld.lld.exe` are
  genuine arm64 images (machine 0xAA64, console subsystem) importing only
  KERNEL32/ADVAPI32/SHELL32/VERSION/ole32/ntdll and the UCRT
  `api-ms-win-crt-*` set — so the runner failure is neither a wrong-arch
  image nor a missing DLL; it is a silent exit 1 at start-up, to be
  classified by the (quoting-fixed) diagnostics step on the next run.
  **Classified (run 35445667575, 09:2x EDT): `flang.exe` exits
  0xC0000139 STATUS_ENTRYPOINT_NOT_FOUND.** Import diff against the working
  x64 image: the only arm64-specific UCRT import is `__intrinsic_setjmpex`
  (`api-ms-win-crt-private-l1-1-0.dll`), which arm64 ucrtbase does not
  export — or so the diff suggested; every lld binary imports it too.
  **First (wrong) fix**: mingw-w64's aarch64 `setjmp.S` as a shim in
  `libcompat_arm64.a` on every link; the whole win-arm64 chain was rebuilt
  on kappa (llvm 1, lld 2, flang 3, flang-rt 6; 09:32–13:01 EDT, driver
  `kappa-winarm-driver.sh`), every binary verified free of setjmp imports,
  the consumer set uploaded — and **run 35456836031 (13:03 EDT) still
  exits 0xC0000139**. Lesson: an import diff against x64 only finds
  imports that *differ*; the missing entry point was one both builds
  share.
  **Real root cause (authoritative, 13:05–13:20 EDT).** Checked every
  flang.exe import against Microsoft's own arm64 import libraries
  (`Microsoft.Windows.SDK.CPP.arm64` 10.0.26100 NuGet: `ucrt.lib`,
  `kernel32.Lib`, `ntdll.lib`) and against the export table of the real
  arm64 `ucrtbase.dll` (SDK redist) and `vcruntime140.dll` (conda-forge
  `vc14_runtime` win-arm64): exactly one import is unsatisfiable —
  **`__C_specific_handler` from `KERNEL32.dll`**, the SEH personality
  routine every LLVM binary references. x64 kernel32 exports it (forwarder
  to ntdll); arm64 kernel32 and ntdll do not; on arm64 it is exported by
  the UCRT (`api-ms-win-crt-private-l1-1-0` → ucrtbase) and by
  vcruntime140. zig 0.16's bundled mingw-w64 `libarm64/libkernel32.a`
  still lists it (upstream mingw-w64 master limits that entry to
  `F_X64`/`F_ARM32`). `__intrinsic_setjmpex`, `longjmp`, `memchr`,
  `strchr`, `strrchr`, `strstr` and every other CRT import *are* exported
  by arm64 ucrtbase — the setjmp shim was never needed. Why plain zig
  works but our builds did not: `zig cc -target aarch64-windows-gnu`
  resolves the symbol from the private api set (verified on gamma), but
  CMake appends `-lkernel32 -luser32 …` to every MinGW link line ahead of
  zig's implicit CRT libraries, and lld keeps the first definition it
  sees; `zig cc t.c -lkernel32` reproduces the KERNEL32 import exactly.
  **Fix**: a one-symbol import library for
  `api-ms-win-crt-private-l1-1-0.dll` (`zig dlltool -m arm64` from a
  three-line `.def`), merged into `libcompat_arm64.a` with the wcstold shim
  via an llvm-ar MRI script, on every link of the four cross builds; on
  gamma the archive wins in every command-line position (before the
  objects, after them, even after `-lkernel32`). flang-rt-zig ships the
  same archive as `Library\aarch64-w64-mingw32\lib\libcompat_arm64.a` and
  flang.cfg adds `-lcompat_arm64` on win-arm64, so CMake projects linked
  by our flang are covered too; `setjmp_arm64.S` and `-lsetjmp_arm64` are
  gone. Rebuilding the chain again (llvm 2, lld 3, flang 4, flang-rt 7;
  driver `kappa-winarm-driver2.sh`, started 13:20 EDT). Tooling added:
  `scripts/pe-resolve-imports.py` (every import resolved with
  GetProcAddress on the machine it runs on) now backs the Windows
  diagnostics step, so a future 0xC0000139 names its symbol on the first
  run. **Consequence for r-zig-pixi**: narrower than first stated — only
  code that references `__C_specific_handler` (SEH `__try`/`__except`,
  LLVM-style crash recovery; not plain setjmp/longjmp, not R itself) and
  only when a build system places `-lkernel32` ahead of the CRT (CMake
  does) is affected; the same archive fixes it. Draft 6 in docs/12
  rewritten accordingly.
  **Result (17:05 EDT): chain 2 done in 3 h 44 min (llvm 91 min, lld 15,
  flang 100, flang-rt 15); every binary in llvm/lld/flang now imports
  `__C_specific_handler` from `api-ms-win-crt-private-l1-1-0.dll`;
  lld `_3` / flang `_4` / flang-rt `_7` uploaded and indexed on universe
  within a minute. GHA run 35469368755 (windows-11-arm, 17:07 EDT):
  `flang version 23.1.1` prints, hello + modules OK → SMOKE PASS;
  `omp_directives` and `omp_lib_use` (threads=3 max=3) OK → OPENMP PASS.
  win-arm64 is executed for the first time and all six subdirs are now
  proven on native hardware.** Dead win-arm64 files on universe (all
  0xC0000139): lld `_0` `_2`, flang `_1` `_3`, flang-rt `_1` `_2` `_4`
  `_6` — user deletes (key lacks the scope); docs/14 lists them.
  Pushed as 14f5171 (user); **full six-target `test.yml` run 35470912534
  against universe on that commit: all six green** (smoke + OpenMP
  everywhere, ABI probe on the four unix runners) — the first all-green
  matrix of the project.
- **OpenMP assessment (2026-09-18, question from the user).** Measured with
  our flang 23.1.1 + conda-forge `llvm-openmp` 23.1.1 (exists on all six
  subdirs; ships `omp.h` + `libomp.{so,dylib,dll}` + `libomp.lib`, but **no
  Fortran `omp_lib` module**): linux-64 and osx-arm64 — `flang -fopenmp`
  with `!$omp` directives compiles, links `-lomp` and runs multi-threaded
  against the conda-forge runtime out of the box; `use omp_lib` fails
  (`No explicit type declared for 'omp_get_max_threads'`). win-64 — the
  MinGW driver emits `-latomic -lomp`; neither resolves (no `libatomic`,
  and the MSVC import lib is named `libomp.lib` while `-lomp` searches
  `omp.lib`/`libomp.dll.a`); with an empty `libatomic.a` and an `omp.lib`
  copy it links and runs (rc 0), importing the same `libomp.dll` zig cc's C
  code uses. r-zig-pixi already depends on `llvm-openmp` for C/C++ and sets
  `SHLIB_OPENMP_FFLAGS` empty on linux. LLVM 23 keeps the module source in
  `openmp/module/omp_lib.F90.var` (bind(c) interfaces, five version
  placeholders). Conclusion in the reply of the same time: no libomp build
  needed; ship `omp_lib.mod` (+ Windows `libomp.dll.a` / `libatomic.a`)
  from flang-rt-zig if Fortran OpenMP is wanted.
- **User decision (same day): every platform must support OpenMP in flang,
  win-arm64 included; goal restated — r-zig-pixi 100 % zig cc / zig c++ /
  flang on all platforms, Windows arm64 support soon.** Implemented as
  flang-rt-zig **build 4**: `omp_lib.mod` + `omp_lib_kinds.mod` + `omp_lib.h`
  built from `openmp/module/omp_lib.F90.var` with our flang (LLVM's five
  placeholders: 5.0 / 201611 / KMP_VERSION_BUILD from kmp_version.cpp /
  No_Timestamp) and installed next to the intrinsic modules on all
  platforms; on Windows additionally `libomp.dll.a` (MinGW import library
  generated from the export table of conda-forge's `libomp.dll` — new
  `pe-exports.py` + `zig dlltool`, arm64 machine for win-arm64) and an empty
  `libatomic.a` in the extracted-CRT lib dir; `llvm-openmp` is now a run
  dependency on every platform (host dep on Windows). New
  `tests/openmp/{omp_directives,omp_lib_use}.f90`, `scripts/ci-omp.sh`, an
  OpenMP step in `test.yml` for every target (the win-arm64 runner is where
  arm64 OpenMP gets its first real execution), and both programs in the
  flang-rt-zig recipe test. Rebuilding flang-rt-zig on all six subdirs.
  First build-4 attempt failed on every host at the module compile:
  `Cannot parse module file for module 'iso_c_binding'` — at flang-rt
  build time the build-env flang's cfg points at $BUILD_PREFIX, where no
  flang-rt (hence no intrinsic modules) is installed. Fixed by compiling
  `omp_lib.F90` with `-fintrinsic-modules-path` = the intrinsic-module
  directory that this very build just installed into $PREFIX (build.sh
  and build.bat). Relaunched 18:10–18:12 EDT.
  Results: **linux-64 `zig_501841f_4`, linux-aarch64 `zig_852aba2_4`
  (18:17 EDT), osx-arm64 `zig_eb63498_4`, osx-64 `zig_79df4ff_4` (18:20
  EDT) built, pruned, uploaded**; recipe tests ran both OpenMP programs
  (`threads=2 max=2` via `use omp_lib`); `scripts/ci-omp.sh channel` PASS
  on linux-64 and osx-arm64. Windows pending (kappa).
  Windows needed two more recipe fixes on the way: (a) build.bat's
  per-target normalisation looped over `Library\lib\clang\*`, which now
  also contains llvm-openmp's `clang\{18,19,20}\include\omp.h` dirs (host
  dep) → guard on `finclude\flang` existing; (b) the recipe's Windows
  existence test `if not exist %LIBRARY_LIB%\flang_rt.runtime.static.lib`
  could never hold (the runtime is under `lib\clang\23\lib\<triple>\`,
  MinGW-named) yet had passed silently under every `pixi publish`; replaced
  by `where /r` checks for the runtime, `omp_lib.mod` and `libomp.dll.a`.
  The dlltool/libatomic steps themselves worked first time (`libomp.dll.a`
  191 KB, `libatomic.a` 8 B).
  **win-64 `zig_03d85fb_4` built and tested 19:01 EDT**: recipe test ran
  both OpenMP programs against conda-forge's `libomp.dll` through our
  `libomp.dll.a` (`iterations=1000 sum=500500`, `threads=2 max=2`) —
  Fortran OpenMP on MinGW Windows works. win-arm64 cross build running.
  **win-arm64 `zig_1e4a608_4` cross-built 19:1x EDT; both Windows packages
  uploaded 19:18.** From-channel OpenMP smoke on kappa: PASS (`threads=3
  max=3`). **flang-rt-zig build 4 is now on universe for all six subdirs**,
  each depending on `llvm-openmp`. Fortran OpenMP in flang: proven by
  execution on linux-64, osx-arm64, osx-64 (recipe test under Rosetta) and
  win-64; linux-aarch64 and win-arm64 carry the same files and await the
  `test.yml` matrix.
- **GHA test workflow written** (`.github/workflows/test.yml`, docs/08
  "Testing built packages"): tests packages built on gamma/omicron/kappa on
  all six native runner labels from either a channel URL (default
  universe) or a GitHub pre-release staged by `scripts/stage-release.sh`;
  smoke + ABI probe; optional promotion of a green release to universe
  with server-side verification. `scripts/ci-smoke.sh` and the new
  `scripts/ci-abi.sh` were validated on gamma against universe
  (smoke PASS, ABI PASS at 23.1.1).
  `scripts/stage-release.sh 23.1.1 --dry-run` collected all 18 consumer-set
  files from gamma/omicron/kappa in ~2 min (nothing uploaded).
- linux-aarch64 23.1.1 cross chain complete on gamma (llvm 34 min, lld,
  flang build 1, flang-rt build 1 in `channel/linux-aarch64`; unvalidated).
- osx-64 flang-rt (Rosetta, standalone rattler-build) failed only in the
  **package test**: `ld: library 'System' not found` — no SDKROOT in the
  test env. The recipe test now resolves SDKROOT via `xcrun` on Darwin
  (same as scripts/smoke-test.sh); rebuilt (`zig_79df4ff_1`) and
  **osx-64 smoke PASS under Rosetta** (hello + modules, genuine x86_64
  Mach-O, 19:05 EDT). osx-arm64 and osx-64 23.1.1 are both complete.
- kappa: a PowerShell chain died on pixi's stderr (NativeCommandError under
  `2>&1`) and a `.bat` sent with LF endings mis-parsed; the working driver
  is `C:\Users\admin\kappa-chain.bat` (CRLF) which fires the SYSTEM tasks
  flanglld/flangflang/flangrt and polls their logs, then smokes hello +
  modules into `smoke-win.log`; status in `chain-win64.status`.
- **linux-64 23.1.1 build 1: smoke PASS** (hello + modules, 19:54 EDT);
  tripwire `glibc ceiling OK ... (2.17 <= floor 2.17)` on flang-new and
  libflang_rt.runtime.so; finclude renamed `x86_64-unknown-linux-gnu ->
  x86_64-conda-linux-gnu` as designed. Packages: flang-zig `zig_2190fa2_1`,
  flang-rt-zig `zig_1e79d9a_1`, lld-zig `zig_3ab91ef_0`, llvm-zig
  `zig_f1366af_0`.
  ABI probe (zig cc ↔ flang 23.1.1, linux-64): rc 0 — see
  `abi-probe-23.1.1-linux-64.log` in the gamma logs dir.
- **r-zig-pixi validation against 23.1.1 (linux-64): `pixi run build` OK,
  `pixi run check` PASS incl. `lapack.R` ("running code ... OK, comparing
  'lapack.Rout' ... OK", 20:03 EDT)** — the validation worktree's lock moved
  flang-zig/flang-rt-zig/lld-zig 22.1.8 → 23.1.1 (`zig_2190fa2_1` /
  `zig_1e79d9a_1` / `zig_3ab91ef_0`). **But that run was not a valid
  proof**: `strings libRlapack.so` still showed only `flang version
  22.1.8` — zig's build cache reused the old Fortran objects because
  `flang` is invoked as an untracked system command (r-zig-pixi
  improvement: fold the compiler's version/path into the Run-step cache
  key). Re-run with `build/zig-cache` removed (`rzig-validate-23-full.sh`,
  logs `rzig-23-{build,check}-full.log`); result below.
  **Full rebuild result: build OK, `check` PASS incl. `lapack.R`
  (20:2x EDT), libRlapack.so now embeds only `flang version 23.1.1`.**
  The definition-of-done bar (docs/01) holds on linux-64 for the 23.1.1
  generation.
- Recipes: cross conditionals switched to `build_platform != target_platform`
  (native tblgen dep) and `... and build_platform == "linux-64"` (zig_linux-64),
  so a *native* linux-aarch64 build renders `zig_linux-aarch64` and no
  llvm-zig build dep; cross renders unchanged. Verified with
  `rattler-build --render-only` for native-aarch64 / cross / linux-64.
- New workflow `.github/workflows/build.yml` + composite action
  `.github/actions/stage` + `scripts/ci-smoke.sh` (docs/08). Lints clean
  (actionlint). NOT yet run — needs a push and the `PREFIX_API_KEY` secret.
  Workspace `rattler-build` requirement raised to `>=0.76` (lock updated
  0.72.2 → 0.76.1; CI drives standalone rattler-build through `pixi run`).
- **linux-64 llvm-zig 23.1.1 built on gamma in 36 min**
  (`zig_f1366af_0`, 840 MB). lld → flang → flang-rt → smoke queued via
  `/data/gamma/luciorq/workspaces/temp/logs/chain-linux-64.sh`
  (status file `chain-linux-64.status`, per-stage logs alongside).
- omicron: 151 GB of 22.x work trees removed (`packages/*/.pixi/bld`),
  254 GB free; recipes/docs synced (rsync); osx-arm64 llvm-zig 23.1.1
  started (first attempt died downloading the tarball, "error decoding
  response body"; retried). Log: `/tmp/flang-pixi-logs/llvm-zig-23.1.1-osx-arm64.log`.
- kappa: **network is normal again** (github ~5–10 MB/s, gamma→kappa 6.5
  MB/s — the Sept-3 throttling was transient); pixi replaced with the
  official 0.81.0 binary (conda-forge build cannot self-update; backup
  `pixi-0.79.0-backup.exe`); 33 GB of stale trees + armout 22.1.8 src cache
  being removed by `C:\Users\admin\kappa-clean-build.ps1`, which then fires
  the `flangbuild` SYSTEM task (= `pixi run build-llvm`, log
  `build-llvm-win.log`). Recipes synced via tar-over-ssh.
- prefix.dev API key stored on all three hosts (`~/.rattler/credentials.json`
  / `C:\Users\admin\.rattler\credentials.json`). Tools: pixi 0.81.0 +
  rattler-build 0.76.1 everywhere.
- Still to clean once the 23 chains smoke-pass: the 22.x packages in every
  local `channel/` (gamma 5.5 GB, omicron 2.2 GB, kappa 4.1 GB) and
  gamma's `aarch64out` (2.1 GB). Kept for now — they are the only working
  toolchain until 23 is validated.

Review-only session (see [15](15-landscape-review-2026-09.md) for the full
write-up and sources). Nothing was built, published or changed on
omicron/kappa (ssh agent not loaded; both unreachable this session).

Measured externally:
- conda-forge `flang` 23.1.1: linux-64, win-64, **win-arm64** (new, PR #139
  merged 2026-08-29, MSVC ABI). Still `skip: true # [osx]`, still no
  linux-aarch64. `llvmdev`/`clangdev`/`mlir` 23.1.1 on every subdir.
- **CRAN offers an experimental LLVM flang 23.1.0 for the arm64 sonoma
  R-devel** and expects R 4.7.0's sonoma build to use it. R 4.6 still
  gfortran 14.2. This validates the osx-arm64 priority and gives that
  platform a reference build for the first time.
- LLVM 23.1.1 released 2026-09-08; we are on 22.1.8.
- zig 0.16.0 remains the only release; conda-forge 0.17.0 packages are
  `zig_dev`-label only. Pin stays.
- zig-feedstock 0.16.0 **build 17** (2026-09-15) rewrote the wrappers in
  C. Re-verified from source: `-stdlib=` still stripped (ADR-1 holds);
  explicit `-target` still wins over the injected default; linux default
  glibc is now explicitly 2.17; `zig_win-64` still defaults to
  `x86_64-windows-msvc`; native `zig_win-arm64` closed as not planned
  (issue #179). MinGW CRT generation was reworked — next Windows rebuild
  must refresh flang-rt-zig's CRT snapshot in the same wave.
- `zig-compiler` metapackage exists; ocaml-feedstock PR #103 (draft) adds
  zig as a Windows compiler axis; no pinning entry, no CFEP.
- gfortran 16.2.0 on conda-forge for osx-arm64 (untested vs the zgesdd
  miscompile).
- prefix.dev `universe`: only `r-zig-slim` (linux-64/osx-arm64/win-64);
  no flang-zig anywhere; no win-arm64 subdir yet.

Measured locally:
- `~/.rattler/credentials.json` on gamma rewritten 2026-09-17 08:23 with a
  `pfx-…` key; GraphQL `viewer` authenticates as luciorq. Publishing
  should be unblocked on gamma; not attempted this session.
- r-zig-pixi main moved to a pure `zig build` pipeline (b8132f7,
  2026-09-05, + linux-aarch64/osx-64 support); flang is dispatched only on
  linux-x86_64 in `build.zig`. Consumer-side work is now the critical path.
- gamma root disk 138 GB free; pixi 0.81.0, rattler-build 0.76.1.

Docs: README and docs/README status banners still claimed nothing had been
compiled — replaced. docs/README index now lists 12–15. Recipe header
comments "NOT YET COMPILED" removed.

## 2026-09-05 — publishing to prefix.dev staged and attempted; BLOCKED on a real API key; session wrapped

User decisions: publish to the existing **`universe`** channel; **consumer
set only** (lld-zig + flang-zig + flang-rt-zig, all six platforms;
llvm-zig deliberately withheld — build-time-only, ~10 GB across subdirs).
Full runbook with the exact per-host file lists is
[14-publishing-runbook.md](14-publishing-runbook.md).

Upload attempts were launched from all three hosts and all failed on
auth: the `*.prefix.dev` entry in `~/.rattler/credentials.json`
(gamma/omicron) is a **BearerToken** — download-scoped, HTTP 401 against
the upload API — and kappa has no prefix.dev credential at all. Uploads
need a `pfx_…` API key with write scope on `universe`
(`PREFIX_API_KEY` env or `rattler-build auth login prefix.dev
--api-key …`); r-zig-pixi's own `prefix-delete-package.sh` header
documents the same token-class distinction. **Next session: obtain the
key from the user, store on all three hosts, rerun the three prepared
upload commands, verify with `prefix-list-packages.sh`.**

Also from this closing stretch, recorded here so nothing lives only in
session state:
- r-zig-pixi's `flang-zig-validation` worktree carries two UNCOMMITTED
  changes: the lock update to the 2.17 toolchain generation, and a new
  glibc-ceiling check appended to `scripts/verify-bundle.sh` (scans every
  ELF in the bundle, fails above floor 2.17; tested against the real
  dist: worst = libR.so at exactly 2.17). Worth cherry-picking into
  r-zig-pixi proper.
- kappa keeps a pixi 0.77.1 fallback at
  `C:\Users\admin\.pixi\bin\pixi-0.77.1-backup.exe` from the 0.79 update.
- The `uploadwin` scheduled task + `C:\Users\admin\upload-win.bat` on
  kappa are the ready-to-rerun Windows upload pair.

## 2026-09-04 (even later) — two new platforms in one day: osx-64 (native under Rosetta, SMOKE PASS) and linux-aarch64 (cross, 2.17-floored); tools updated fleet-wide

**osx-64 — done and validated, the cheap way.** No cross machinery at all:
omicron (Apple Silicon) runs the whole x86_64 toolchain under Rosetta 2, so
the chain was built *natively* with standalone `rattler-build
--build-platform osx-64` (llvm `zig_e4e1b1f_7`, lld `zig_79df4ff_6`, flang
`zig_28cffc0_5`, flang-rt `zig_79df4ff_5`, all in `channel/osx-64`). Rosetta
build speed was ≈ native (llvm in ~70 min). Smoke: a throwaway pixi project
with `platforms = ["osx-64"]` — pixi itself prints "falling back to osx-64
(emulated with Rosetta)" and installs — then `flang hello.f90` produced a
genuine `Mach-O 64-bit executable x86_64` that ran correctly. **PASS.**

One real bug found: **zig's `ar`/`ranlib` subcommands are broken under
Rosetta** — every archive create fails with `unable to open '<out>': No
such file or directory` (reproduced with fresh objects, in /tmp, with
absolute paths; `zig cc` itself works). Maddeningly, the llvm stage had
archived fine that same morning with the same zig build (`h1104ac7_15`) —
unexplained, possibly load/state-dependent. Self-contained workaround, no
upstream needed: lld/flang/flang-rt `build.sh` now prefer
`llvm-ar`/`llvm-ranlib` from the prefix (BUILD_PREFIX first for cross,
ZIG_AR fallback) — our own llvm-ar works fine under Rosetta. The llvm
stage keeps ZIG_AR (no llvm-ar exists yet at stage 1; empirically it
worked).

**linux-aarch64 — built, 2.17-floored, cross from gamma.** Same standalone
rattler-build pattern as win-arm64: recipes got `zig_linux-64` +
native-llvm-tools conditionals for `target_platform == "linux-aarch64"`;
the glibc-floor block automatically targets `aarch64-linux-gnu.2.17`; the
cold-cache warmup covered the new target (configure passed first try).
All four packages in `channel/linux-aarch64` (llvm `zig_aaeeeb3_7`, lld
`zig_11eb1b2_6`, flang `zig_634dca5_5`, flang-rt `zig_11eb1b2_5`), every
tripwire line `<= floor 2.17`, binaries verified genuinely aarch64 (ELF
e_machine). **UNVALIDATED** — no arm64 hardware, no qemu binfmt on gamma.
One layout bug found+fixed: on cross, flang-rt names its clang resource
subdir after the BUILD machine's triple (`x86_64-unknown-linux-gnu/`
holding aarch64 binaries); the driver resolves by TARGET triple. build.sh
now renames it (`aarch64-unknown-linux-gnu`); flang-rt rebuilt+republished.
`scripts/publish-crossbuilt.py` is the reusable pixi-publish bypass
(copy + repodata regen from true index.json).

**Ops:** gamma's root disk hit 100% (silently killed the first aarch64
llvm mid-strip AND broke the session's temp dir) — standalone
rattler-build's `--output-dir` was on the root disk unlike pixi's
/data-symlinked build dirs. `aarch64out` now symlinks to
`/data/gamma/.../aarch64out`; rule: **any rattler-build output dir on gamma
must live on /data**. Tools updated per user request: pixi 0.79.0 +
rattler-build 0.75.0 (conda-forge latest) on gamma/omicron/kappa — kappa's
pixi via the conda-forge `pixi` package copied over the binary (github
throttled; old binary kept as `pixi-0.77.1-backup.exe`).

## 2026-09-04 (later) — r-zig-pixi validated against the 2.17 generation: R builds, lapack.R passes, R binaries measure ≤ 2.17 end-to-end

The real bar, re-run against the new toolchain. In the `flang-zig-validation`
worktree, lock updated to flang-zig `zig_a030ffe_5` / flang-rt-zig
`zig_1e79d9a_5` / lld-zig `zig_1e79d9a_6` (targeted `pixi update`, avoiding
the known pango/harfbuzz re-solve breakage):

- `pixi run build`: **"zig-built R OK: R version 4.6.1"**.
- `pixi run check`: **PASS**, including `lapack.R` ("running code ... OK,
  comparing 'lapack.Rout' ... OK") — the test that catches the Fortran
  miscompile class this whole project exists to avoid.
- **Old-server proof, measured on the shipped artifacts**
  (`dist/R-4.6.1-slim-zig`): `bin/exec/R` → GLIBC_2.2.5, `libR.so` →
  GLIBC_2.17, `libRlapack.so` (all-Fortran, our flang) → GLIBC_2.2.5,
  `libRblas.so` → no versioned refs at all. **Everything ≤ 2.17.**

Caveat worth acting on in r-zig-pixi: R itself is compiled by r-zig's *own*
zig invocation, and today's ≤2.17 result partly rides on zig-feedstock
build 15's implicit 2.17 default — the same default that flipped once
already (docs/13). Recommendation for r-zig-pixi proper: adopt the same
explicit `--target=x86_64-linux-gnu.2.17` floor and a post-build
`GLIBC_*` ceiling check on `libR.so`/`bin/exec/R`, so its old-server
guarantee doesn't depend on feedstock luck.

## 2026-09-04 — 2.17-floor chain shipped: llvm _7, lld _6, flang _5, flang-rt _5; smoke PASS; one new build-infra bug found and fixed

The 2.17 rebuild surfaced a latent race that any future floor/target change
would have hit: the **first-ever zig compile for a new `-target`** (which
cold-builds zig's libc++ and glibc stubs) corrupted CMake's generated
`CMakeCXXCompiler.cmake` when it happened inside CMake's compiler-feature
detection — interleaved libc++ header fragments in the feature list,
"Invalid character escape" at configure. Hit twice (llvm attempt 1, lld
attempt 2 — each build env has its own cold cache), clean on every retry
with a warm cache. Fix: all four `build.sh` now do a throwaway
compile+link at `${ZIG_LINUX_ABI_TARGET}` *before* cmake runs, taking the
cold path out of band. Proven: flang/flang-rt configured first-try after
the fix.

Final linux-64 generation, all tripwire-verified at exactly the floor
(`glibc ceiling OK: ... (2.17 <= floor 2.17)` for llvm-tblgen, clang-22,
lld, flang-new, flang-22, and — via the fixed resource-dir glob —
libflang_rt.runtime.so), smoke PASS:
`llvm-zig zig_f1366af_7`, `lld-zig zig_1e79d9a_6`, `flang-zig zig_a030ffe_5`,
`flang-rt-zig zig_1e79d9a_5`. **r-zig-pixi should build against this
generation** — earlier linux packages in the channel carry implicit
2.26–2.31-era requirements and are not old-server-safe.

## 2026-09-03 (even later) — glibc floor set to 2.17: old-server support is a stated goal

User decision: **glibc 2.17 (CentOS 7 era) is the target floor — supporting
old Linux servers running old OSes is one of the project's most important
goals.** The resilience machinery from the previous entry made this a
one-knob change: `c_stdlib_version` 2.28 → 2.17 (variants.yaml ×4, sets
sysroot headers + the flang-zig sysroot run-dep) and `ZIG_GLIBC_FLOOR`
2.28 → 2.17 (build.sh ×4, sets the zig `-target` and the ceiling tripwire's
budget). Build bumps: llvm 7, lld 6, flang 5, flang-rt 5; linux chain
rebuilt + smoke under the 2.17 floor, tripwire now enforcing ≤ 2.17 on every
shipped binary. Confidence basis: feedstock build 15's implicit default was
already ~2.17 and the whole chain built and smoked under it earlier today.
Also fixed: the flang-rt tripwire was checking a symlink and missing the
real `libflang_rt.runtime.so` in the clang resource dir (glob now covers
both; the miss was found because the expected "ceiling OK" line was absent
from the log — the audit worked).

## 2026-09-03 (later) — resilience hardening against zig-feedstock updates; full story in docs/13

Follow-up to the logf128 incident below, turning the point fix into a
defense-in-depth. New document: [13-zig-feedstock-coupling.md](13-zig-feedstock-coupling.md)
— read it before touching the zig dependency or wrapper-related logic.

Measured the actual change: build 13's generated glibc stubs reach
**GLIBC_2.31**, build 15's reach **GLIBC_2.17** — and neither matched our
declared `c_stdlib_version 2.28` (the conda sysroot is `-isysroot`/headers
only; the link-time symbol surface comes from zig's stubs, whose version is
chosen by the `-target` triple).

Implemented, all four packages:
1. **Explicit glibc floor**: `--target=<arch>-linux-gnu.2.28` via
   `CMAKE_{C,CXX,ASM}_COMPILER_TARGET` on linux (verified the build-15
   wrapper honors it; test binary ceiling comes out exactly GLIBC_2.28).
   What we declare is now what we build, independent of feedstock defaults.
2. **Ceiling tripwire**: post-build `check_glibc_ceiling` via
   `llvm-objdump -T` fails the build if any shipped binary requires glibc
   above the floor.
3. **zig pinned to exact version 0.16.0** (variants.yaml; feedstock build
   number deliberately NOT pinned — rationale in docs/13).
4. **Audit files**: every package now ships
   `share/<pkg>/zig-toolchain.txt` recording the exact zig conda package
   and ABI target used.
Build bumps: llvm 6, lld 5, flang 4, flang-rt 4; linux chain rebuilt under
the explicit floor (llvm → lld → flang → flang-rt → smoke). Recipes synced
to the other build hosts; osx/win pick the changes up on their next natural
rebuild (their C-library coupling differs — see the platform table in
docs/13).

## 2026-09-03 — zig-feedstock glibc-baseline flip broke every new linux link (logf128); found, fixed, chain rebuilt; win-arm64 chain refreshed; minor items closed

**The incident.** The routine lld-zig build-4 rebuild on linux failed at the
final link: `ld.lld: error: undefined symbol: logf128` (referenced from
`libLLVMAnalysis.a(ConstantFolding.cpp.o)`). Same recipe had linked fine on
Aug 28. Root cause is upstream, not us: **conda-forge zig-feedstock moved
from build 13 to build 15 between our builds and changed the glibc version
its stub libraries target.** Build 13's generated stub `libm.so.6` exports
`logf128` (glibc ≥ 2.26 surface); build 15's does not. Our published
llvm-zig build-4 archives were *configured* under build 13, where CMake's
`check_symbol_exists(logf128 …)` succeeded, so `HAS_LOGF128` baked undefined
`logf128` references into the static archives — unresolvable by any link
performed under build 15. Minimal repro (two-line `lf.c` calling
`logf128`): links under the preserved build-13 env, fails under 15;
stub-level proof: `nm` on the zig-generated `libm.so.6` in each env's cache
shows 3 vs 0 `logf128` symbols.

**The fix.** `-DLLVM_HAS_LOGF128=OFF` in llvm-zig's build scripts (both
platforms). Auto-detection here is a reproducibility hazard — the result
depends on which zig-feedstock build happens to be current — and OFF also
drops a hidden glibc ≥ 2.26 runtime requirement from anything linking the
archives. llvm-zig bumped to build 5 (`zig_5b94427_5`, verified 0 `logf128`
refs in the packaged archives), then the linux chain rebuilt on top:
lld `_4`, flang `_3`, flang-rt `_3` — smoke test **PASS**. osx/win are
unaffected (no glibc). Filed as draft 5 in [12](12-upstream-reports.md).

**win-arm64 chain refreshed** (cross from win-64, standalone rattler-build):
lld `_4`, flang `_3`, flang-rt `_3` rebuilt and placed in
`channel\win-arm64` with repodata regenerated from each package's true
`info/index.json` — which also killed the stale injected `vc`/`vc14_runtime`
depends on the llvm-zig entry (now `depends: []`; recipes additionally carry
`ignore_run_exports` for `vc`/`vc14_runtime` so future builds stay clean).
Still **built, UNVALIDATED** — no arm64 hardware.

**Minor-items outcomes — two honest no-ops:**
- **Windows lld alias dedup is a packaging no-op.** `mklink /h` hardlinks
  survive the build but tar flattens them back into independent files:
  win-64 lld `_4` is 101.8 MB ≈ `_3`, and installs still materialize 5
  copies. zstd's long-range matching was already absorbing the duplication
  in the compressed archive. The unix symlink dedup *does* work (63 MiB
  linux / 49 MiB osx packages, symlinks preserved).
- **Cross-strip is a size no-op** (`-g0` builds left nothing to strip) but
  stays: it replaces the foreign-arch host `llvm-strip.exe` (which can't run
  on the x64 builder and used to poison ERRORLEVEL) with the native one from
  `BUILD_PREFIX`.

**Ops lessons (kappa):**
- Seeding a rattler src cache needs all three pieces: the tarball, its
  `.metadata/<hash>.json`, *and* the `<hash>_extracted` dir — tarball+json
  alone yields `CMake Error: source directory %SRC_DIR%/lld does not exist`.
  Everything needed lives in `armout\src_cache`; robocopy locally (1.9 GB in
  3 min) instead of transferring: the gamma→kappa ssh link measures
  ~50–110 KB/s and github from kappa is throttled to ~1 KB/s even with
  `--resolve` IP pinning.
- scp/sftp to kappa can stall silently: zombie `sftp-server.exe` processes
  hold Windows file locks on partial uploads and every retry blocks opening
  the same file. Fix: `taskkill /f /im sftp-server.exe`, delete partials.

[12](12-upstream-reports.md) now holds five ready-to-file upstream drafts:
pixi cross-publish panic, zig-feedstock win-arm64 binary crash, zig aarch64
`wcstold` gap, flang RTBuilder MinGW guard, zig-feedstock glibc baseline.

## 2026-08-25 (later) — lld-zig implemented (one packaging trap); osx-arm64 stage 1 in progress: four more zig-on-macOS bugs found and fixed

### lld-zig package: implemented, one new trap found

New `packages/lld-zig`: standalone `-S lld` build against llvm-zig, with
llvm-zig as a **build** dep (host stays empty → no same-path clobbering with
llvm-zig's own bundled lld; trade-off: no cross-compilation for this recipe,
acceptable since only win-arm64 would care and it is last in priority).

**Trap: the first build published a package with ZERO content files** (15.9
KiB, metadata only) — and its test still passed. Root cause: llvm-zig's
STRONG `run_exports` means that even as a *build* dep it injects itself into
the HOST env (that is what strong exports do). lld's `cmake --install` then
overwrote llvm-zig-owned paths (`bin/lld`, `liblld*.a`, `include/lld`),
rattler-build attributed every file to the host package and packaged
nothing; the test passed because the same export had put llvm-zig's own
`bin/lld` into the test env. **Fix:** `ignore_run_exports: from_package:
[llvm-zig]` in lld-zig's recipe. The empty `.conda` + its repodata entry
were purged from the channel before republishing (same-hash "already
exists" trap would otherwise have kept the empty one). Second build:
31 content files, 289.64 MiB installed, 97 MB compressed. (Follow-up,
not blocking: ~230 MiB of that is `liblld*.a` + headers nobody consumes
at runtime — bin/ alone would do.)

flang-zig's recipe now has `run: lld-zig ==version` (was `llvm-zig ==`) +
`ignore_run_exports` on llvm-zig; flang-rt-zig's run deps emptied the same
way. Both rebuilds get NEW build hashes (host/run-dep changes) — the one
time the "already exists" trap does not fire.

### osx-arm64 stage 1 (omicron): four zig-on-macOS bugs, all found by building

All four fixed in `llvm-zig/recipe/build.sh`'s osx block; validated by
resume-in-place on the surviving work dir (the established pattern):

1. **`-Wl,-exported_symbols_list,<file>` breaks zig's driver** — the parse
   failure disables zig's own libSystem/-syslibroot injection and the link
   dies with "library not found for -lSystem" + undefined `_malloc`/`_atoi`.
   Minimal-repro bisect confirmed the flag, alone, flips a working
   `-dynamiclib` link to broken. Only three targets use export files (libLTO,
   libRemarks, libclang), all via one AddLLVM.cmake line. **Fix:** sed to the
   `=` spelling, which zig parses cleanly — measured consequence: the export
   list is then silently NOT applied (verified with `nm`: the dylib
   over-exports). Benign here: nothing consumes these dylibs from our
   packages (ADR-2, static linking).
2. **zig hard-rejects ld64's `-sectcreate`** ("unsupported linker arg"),
   used by clang/tools/driver to embed an Info.plist metadata section in
   `bin/clang`. Cosmetic; **fix:** sed the flag out of
   `clang/tools/driver/CMakeLists.txt` — careful, in LLVM 22 the flag is a
   `target_link_libraries(... PRIVATE "...")` item whose line carries the
   closing paren, and an EMPTY-STRING item is invalid CMake — the
   replacement must leave a bare `)`.
3. **macOS's default `ulimit -n` 256 vs ~2000-object dylib links** —
   `libclang-cpp.dylib` fails with zig's `ProcessFdQuotaExceeded`.
   **Fix:** `ulimit -n 65536` in the osx block.
4. **dsymutil requires Apple's CoreFoundation framework headers**, and
   zig's clang adds no SDK framework search paths. dsymutil is irrelevant
   to flang; **fix:** `LLVM_TOOL_DSYMUTIL_BUILD=OFF` (same
   disable-the-irrelevant-tool pattern as llvm-exegesis on Linux).

Meta-observation: bugs 1, 2 and 4 are all one family — zig's driver is not
a complete ld64 driver; Apple-specific link features (symbol-export files,
section creation, frameworks) are where it diverges from real clang. Expect
stage 2/3 on macOS to hit the same family (flang.cfg content, compiler-rt's
CRT being ELF-only).

### 2026-08-29 — win-arm64 DELIVERED: all four packages cross-built and published

`channel/win-arm64/` now holds the complete chain, cross-built from kappa:
llvm-zig (3.70 GiB, unstripped), lld-zig, flang-zig (1.26 GiB) and
flang-rt-zig (97.6 MiB incl. the extracted **aarch64** MinGW CRT with the
wcstold shim baked in). This is, to our knowledge, the first MinGW-ABI
arm64-Windows flang anywhere. **Built but UNVALIDATED** — no arm64 Windows
hardware available; validation procedure when one exists: pixi env from
this channel with flang-zig + flang-rt-zig, compile and run
`tests/hello.f90` and `tests/modules.f90`.

Getting there required abandoning `pixi publish` for cross targets and a
run of seven distinct discoveries:

a. **`pixi publish` panics on any cross-target publish**
   (`pinned_source.rs:553: expected valid URL`, deterministic on 0.76 and
   0.77, all flag combinations) — worth filing upstream. Bypass: drive
   **standalone rattler-build** directly (`rb-arm.bat` wrapper; conda-forge
   rattler-build 0.74 via pixi global), which also indexes its output dir,
   making manual channel publishing a plain file copy.
b. **conda-forge `zig_win-arm64`'s zig binary dies with "Illegal
   instruction" on the x64 build host** — report to zig-feedstock. Since
   zig is natively a cross-compiler, the recipes now use `zig_win-64` for
   the win-arm64 target with `--target=aarch64-windows-gnu`.
c. **zig's aarch64-windows-gnu CRT lacks `wcstold`** (the x64 flavor has
   it), sinking every executable link via LLVM's Support code. On
   arm64-Windows `long double` *is* `double`, so a forwarding shim to
   `wcstod` is exactly correct — compiled per-build and injected via
   `CMAKE_EXE/SHARED_LINKER_FLAGS` in all cross branches, AND baked into
   the extracted end-user `libmsvcrt.a`. Report to zig.
d. MLIR's ExecutionEngine runner DLLs (`libmlir_float16_utils.dll` et al.)
   need more CRT than the arm flavor offers and flang never uses them —
   `-DMLIR_ENABLE_EXECUTION_ENGINE=OFF` on the cross leg.
e. **Foreign-arch `llvm-strip` poisons the script's exit code**: the
   per-file `2>nul` tolerance hides output but the final ERRORLEVEL fails
   the whole script *after* a successful build — `ver >nul` reset at
   script end. ARM binaries ship unstripped for now (cross-strip via the
   native BUILD_PREFIX llvm-strip is a queued improvement).
f. **pixi-build reports `build_platform == target_platform` even for
   cross builds** — both in script env vars and recipe selectors — so
   `build_platform != target_platform` conditions silently never fire.
   Recipes and scripts now condition on the concrete target
   (`target_platform == "win-arm64"`). Also: cmd delayed expansion is
   unreliable in packaged build scripts — all cross blocks are goto-style
   straight-line code.
g. Operational: `schtasks /tr` has a 261-char limit (wrapper .bat);
   kappa's disk filled mid-build (447 MB free!) from accumulated work
   trees — periodic purges keeping one src_cache seed are now part of the
   playbook.

### 2026-08-28 — Option A: llvm-zig sheds lld, lld-zig goes host-dep + slim; the four-round stale-state saga

User decisions: implement Option A (make lld-zig cross-buildable so win-arm64
— a stated project goal, R on win-arm64 — becomes possible) plus the lld-zig
size slimming. Final state:

- **llvm-zig build 4**: lld project dropped entirely (`LLVM_ENABLE_PROJECTS
  = clang;mlir`); 3.18 GiB linux / 2.47 GiB osx installed, no lld anywhere.
- **lld-zig build 3**: llvm-zig moved build→host (host deps resolve for the
  TARGET platform — the thing that makes cross builds produce a target-arch
  linker), a cross branch (native tblgen from build deps), and a
  binary-only payload with the driver aliases deduplicated to symlinks:
  **63 MiB linux / 49 MiB osx** (was 378 MiB as accidental full copies; the
  earlier 289 MiB shipped liblld*.a + headers nobody links at runtime).
  Windows keeps separate PE copies (~300 MiB) — no safe dedup there yet.
- Runtime closures: **783 MB osx-arm64, 1.3 GiB linux-64** (was 1.5 GiB).
- flang-zig/flang-rt-zig at build 2, rebuilt against the lld-less llvm.
- Unix smokes PASS on the new generation.

**The saga worth remembering — it took FOUR llvm rebuilds to actually drop
lld, because reused build dirs preserve three layers of stale state:**

1. *CMake cache*: passing a new `-DLLVM_ENABLE_PROJECTS` does not reset the
   cached per-tool enables; lld kept configuring. (Fix attempt: explicit
   `-DLLVM_TOOL_LLD_BUILD=OFF`.)
2. *Build tree*: even with the flag, stale generated state can resurrect
   components. (Fix attempt: `rm -rf build` pre-configure — free, since
   pixi's source re-copy forces full recompiles anyway.)
3. **Host prefix — the insidious one**: `$PREFIX` persists across runs in
   the same build dir, so files installed by PREVIOUS generations remain
   and get PACKAGED even when the current build never produces them.
   bin/lld survived the projects change, the tool flag, AND the build-tree
   deletion this way — ninja built 6,673 targets without lld while the
   package still listed a 63 MiB bin/lld. The tell: package listings that
   contain files the build log never mentions building. (Fix: explicitly
   purge the dropped component's files from `$PREFIX` pre-configure.)

All three defenses now live in llvm-zig's build scripts. General lesson
for this backend: **a reused build dir is never clean — treat CMake cache,
build tree, and host prefix as all potentially poisoned** when a component
is removed from a recipe.

kappa win-64 chain and the first win-arm64 cross chain in flight — results
in the next entry.

### 2026-08-27 — Windows LINKS AND RUNS (zig-CRT extraction); backends flipped to X86;AArch64; build-number bump ends the "already exists" era

**Windows smoke passes.** The MinGW-CRT frontier is closed, per the user's
decision to stay self-contained (no `gcc_impl_win-64` dependency):

- `packages/flang-rt-zig/recipe/extract-zig-crt.ps1` runs one verbose
  `zig cc --target=x86_64-windows-gnu` link and harvests every CRT artifact
  zig materializes into its cache (parsed off the printed `lld-link` line),
  into `Library\x86_64-w64-mingw32\lib` with the GNU names flang's driver
  emits: `crt2.obj→crt2.o`, `libmingw32.lib→libmingw32.a`,
  `compiler_rt.lib→libgcc.a` (zig's libgcc replacement), zigc + the UCRT
  `api-ms-win-crt-*` import libs merged into `libmsvcrt.a` (llvm-ar MRI
  ADDLIB), system import libs as `lib<name>.a`, empty archives for
  `libgcc_eh/libmoldname/libmingwex` (SEH needs no gcc_eh; modern mingw-w64
  merged the other two), empty objects for `crtbegin.o/crtend.o` (zig links
  without them; validated).
- `flang-zig`'s build.bat now writes `Library\bin\flang.cfg` with
  `-fuse-ld=lld` (the driver otherwise invokes bare `ld`); `ld.lld.exe`
  comes from lld-zig, already flang's run dep.
- flang-rt's Windows multi-flavor `libflang_rt.runtime.static.a` is aliased
  to the plain `libflang_rt.runtime.a` the driver links.

All three pieces were validated **by hand first** in a clean solver env
(`hello.f90` AND `modules.f90` compile, link, run — correct output), then
baked into the recipes. PowerShell extraction gotchas, for the record:
`$ErrorActionPreference=Stop` turns native stderr into fatal errors;
Set-Content sneaks BOMs that break llvm-ar's MRI parser (use
`[IO.File]::WriteAllLines` with BOM-free UTF8 + cmd stdin redirect); and
`Out-String` wraps long native output at console width, destroying
parseable link lines (capture to a file via cmd redirect instead).

**Backends flipped** (user request): `llvm_targets_to_build` is now
`"X86;AArch64"` on every platform — each flang can emit code for both
arches, unlocking the cross paths (win-arm64 mandatory-cross first;
linux-aarch64 / osx-64 hardware-optional). Gamma's llvm went from 6659 to
6805 ninja targets; rebuild chains ran on all three machines.

**The "already exists" class is now solved properly**: rattler's
build-string hash inputs are variant values + dependency *specs* — not
resolved packages, not script content. So content-only rebuilds (new llvm
behind the same spec) collide with old filenames and get silently skipped.
The fix used all session — manual channel recovery — is replaced by the
boring correct one: **bump `build.number`** (lld/flang/flang-rt now build
1). New filenames, clean publishes, and the solver automatically prefers
the higher build number over any stale build 0.

Two more environment lessons: Windows scheduled tasks created without
`/ru` run on the interactive token and **die with CONTROL_C_EXIT when that
user's session ends** (two mysterious mid-build deaths on shared kappa) —
`/ru SYSTEM /rl HIGHEST` with an explicit PATH in the command (SYSTEM lacks
pixi) is the durable pattern. And superseded same-version packages left in
a channel make build-env solves ambiguous — remove them promptly.

**Validation state after the flip**: gamma and omicron chains fully
republished as build 1, smokes PASS on both; the r-zig-pixi regression
gate re-run on gamma against the new flang — **R rebuilds, `make check`
passes, `lapack.R` OK**.

**Kappa chain completed too** (evening): llvm 4.53 GiB cross-capable,
then lld/flang/flang-rt as build 1. One last extraction bug found by the
packaged build: with `ZIG_GLOBAL_CACHE_DIR` under the CWD (as build.bat
sets it), zig prints **relative** artifact paths
(`.zig-global-cache\o\...`) and the absolute-only path regex harvested
nothing — the first packaged flang-rt shipped empty stubs while the
interactive validation (different CWD → absolute paths) had worked.
Fixed with tokenize-and-resolve parsing. Also: SYSTEM-context tasks need
`C:\Windows\System32\WindowsPowerShell\v1.0` in PATH explicitly, or
every `powershell` step in a build.bat silently no-ops (this resurrected
the llvm-config bug once before it was caught; llvm-zig's build.bat now
hard-fails if the filter can't run).

**Final validation: a completely clean Windows env solved from the
channel — `pixi add flang-zig flang-rt-zig`, zero hand patches — compiles,
links and runs both test programs.** The win-64 toolchain is
self-contained end to end.

### win-64 COMPLETE (packages): full chain published; smoke blocked on the known MinGW-CRT frontier (2026-08-26)

All four packages now exist for win-64 in `channel/win-64/` — **a MinGW-ABI
flang.exe exists**, which was this leg's reason to exist:

| package | size | note |
|---|---|---|
| llvm-zig | 4.18 GiB installed, 6369 files | 6659/6659 targets clean |
| lld-zig | 276 MiB, 31 files | |
| flang-zig | 1.41 GiB, 439 files | flang.exe --version + -emit-llvm test passed |
| flang-rt-zig | 93.76 MiB, 35 files | static-only (upstream: no shared flang-rt on Windows) |

Three recipe/toolchain bugs found by building (beyond the earlier
CMAKE_ASM_FLAGS one):

- **zig's wrapper .exe strips embedded quotes when re-spawning zig**:
  `-DCMAKE_CFG_INTDIR="$<CONFIG>"` reached the compiler as a bare
  identifier ("use of undeclared identifier 'Release'"). Fixed by removing
  llvm-config's define (its uses are `#if defined`-guarded).
- **Backslash `%SRC_DIR%` in CMAKE_MODULE_PATH** → CMake "Invalid character
  escape '\U'" at try_compile. Forward-slash everything CMake sees
  (`SRC_DIR_CMAKE` variable in both flang build.bat files).
- **Upstream flang bug for MinGW**: RTBuilder.h's getModel specialization
  for the memcpy-style fptr (`unsigned __int64`) is `#ifdef _MSC_VER`-only,
  but MinGW is LLP64 too → undefined
  `getModel<...unsigned long long>` at the first .exe link. Patched via
  `packages/flang-zig/recipe/patch-rtbuilder.ps1` (spell it
  `unsigned long long`, widen guard to `_WIN64`). **Worth reporting
  upstream** — nobody builds MinGW flang, which is how this survives.

Windows-environment lessons (all needed to get any build running at all):
github.com is DNS-blocked on kappa → seed rattler's per-build-dir
`src_cache` (tarball + `.metadata` json + `_extracted/`; and note the
build-dir hash MOVES when build-deps change, e.g. flang-rt's dir changed
when flang-zig published — re-seed the current dir); symlink privilege
(os error 1314) → Developer Mode + `schtasks /rl HIGHEST` (Start-Process
detachment silently fails; schtasks one-shots are the reliable pattern,
with IgnoreNew semantics — wait for Running→Ready before re-triggering);
logs arrive CP437-garbled over ssh (scp + iconv) and flush in bursts;
PowerShell 5.1 here-strings are unusable for embedded C code.

### The smoke-equivalent: compile works, link is the next frontier

`flang hello.f90` in a fresh solver env: **Fortran → object works**
(`-fc1 -triple x86_64-w64-windows-gnu -emit-obj` succeeds). The LINK fails
exactly as docs/11 anticipated, now with precise data. The MinGW driver
invokes bare **`ld`** (GNU ld, not in the env — needs `-fuse-ld=lld`
wiring plus lld's `ld.lld` MinGW flavor) and demands the full GNU MinGW
link world: `crt2.o crtbegin.o`, `-lmingw32 -lgcc -lgcc_eh -lmoldname
-lmingwex -lmsvcrt`, searched under `Library/x86_64-w64-mingw32/lib` —
none of which exist in the env (zig's bundled MinGW CRT is private to
zig). **Decision needed** (deliberately not made unilaterally): (a) run-dep
on conda-forge's MinGW toolchain libs (`gcc_impl_win-64` world — attractive
because r-zig-pixi already ships it for gfortran, and the driver's search
paths match its layout), or (b) extract/ship zig's CRT pieces in
flang-rt-zig (self-contained, mirrors the linux compiler-rt approach, more
engineering). Either way a `flang.cfg` with `-fuse-ld=lld` is needed on
Windows (build.bat writes no cfg today).

### win-64 stage 1 compiling: past 1200/6659 targets, zero failures (2026-08-26)

The first-ever Windows build of this project is deep in compilation. Getting
there took four Windows-environment fixes and one real recipe bug — all
found by running, none by guessing:

- **kappa cannot resolve github.com** (DNS-filtered network; conda CDN
  works). Worked around by seeding rattler-build's per-build-dir source
  cache (`packages/<pkg>/.pixi/bld/<pkg>/<hash>/output/src_cache/`) with
  the tarball scp'd from gamma's cache + its `.metadata/<hash>.json` + a
  locally-extracted `<hash>_extracted/` dir (`tar --strip-components=1` on
  kappa — the tarball alone is NOT enough; the metadata's `extracted_path`
  must exist or the work dir silently gets no source). NOTE: every new
  build-dir hash needs the cache re-seeded (robocopy from an old dir).
- **os error 1314 (symlink privilege)** during source copy: fixed by
  enabling Developer Mode (registry) and recreating the launcher as an
  elevated scheduled task (`schtasks /rl HIGHEST`). Plain `Start-Process`
  detachment silently failed; **`schtasks` one-shot tasks are the reliable
  Windows detachment pattern** for long builds over ssh.
- Windows console output arrives CP437-garbled over ssh — scp the log to
  gamma and `iconv -f CP437` to read it.
- **vs2022 activation's Windows-SDK registry probing fails harmlessly** on
  a VS-less machine ("I'm not sure if things will work, but let's
  try...") — W2 resolved in practice: the MinGW-target build needs nothing
  from MSVC, the stdlib('c') activation is inert noise here.
- **Real recipe bug: `CMAKE_ASM_COMPILER_TARGET` does not put `--target`
  on `.S` assembly compile lines.** First casualty: LLVM's
  `blake3_sse2_x86-64_windows_gnu.S` at target 183 — zig fell back to its
  windows-msvc default and died with `WindowsSdkNotFound`. Fix:
  `-DCMAKE_ASM_FLAGS=--target=x86_64-windows-gnu` (a plain flag always
  reaches the command line) in all three build.bat files + cross branches.

What the run has already proven: zig activation, cmake configure with the
zig wrappers, ninja, and C/C++/ASM compilation with the windows-gnu target
all work on Windows. The link steps and the packaging half are still ahead.

### win-64 (host `kappa`, Windows 11, 12 cores): stage-0 probe PASSES

The dormant Windows leg is now real. Getting the probe to run surfaced
three Windows-tooling lessons before any compiler question:

- **Windows PowerShell 5.1 failed to parse the probe's here-strings**
  (content with C/C++ braces/`&`/`<<` got read as PowerShell; CRLF
  conversion did NOT fix it). Rewrote `probe-zig-toolchain.ps1` to build
  embedded sources as arrays of single-quoted lines — boring and robust.
  `.gitattributes` now forces `eol=crlf` for `*.ps1`/`*.bat` regardless.
- **W1 confirmed on real hardware**: `zig cc -v` reports
  `Target: x86_64-unknown-windows-msvc` — the MSVC default. On a machine
  without Visual Studio it is not even usable: plain `zig cc t.c` dies
  with `failed to find libc installation: WindowsSdkNotFound`.
- **`--target=x86_64-windows-gnu` works out of the box**: C and C++17
  compile, link and run with zig's bundled MinGW CRT, no Windows SDK, no
  VS. CMake integration passes with `CMAKE_{C,CXX}_COMPILER_TARGET` set.
  The probe now tests this target explicitly, since it is the one every
  build.bat passes.

All six probe checks green. First `pixi run build-llvm` attempt on
Windows started — expect the unverified build.bat scripts and the W2
(`stdlib('c')` → vs2022) question to bite next.

### osx-arm64 COMPLETE: all four packages published, smoke PASSES (night update)

Stage 3 and the first end-to-end run surfaced macOS bugs 8–10:

8. **`COMPILER_RT_BUILD_CTX_PROFILE` was missing from the OFF list** — a
   newer compiler-rt component that defaults ON and drags `sanitizer_common`
   in, which needs Apple SDK headers zig doesn't expose (`asl.h`,
   `sys/timeb.h`). Now OFF everywhere. Also added the Darwin twin of the
   CRT relocation block (`lib/darwin/libclang_rt.osx.a` → resource dir;
   Mach-O has no crtbegin/crtend, so no CRT objects on this platform).
9. **conda-forge's `libcxx` has NO run_exports on itself** — a host dep
   alone adds nothing to `run:`, so every binary aborted at load with
   "Library not loaded: @rpath/libc++.1.dylib" in a fresh env. All four
   recipes now carry an explicit osx-gated `libcxx >=21` run dep; the
   already-published osx packages' repodata was hand-patched (their
   internal `info/index.json` stays stale until the next real rebuild —
   same class of fix as the "already exists" recoveries).
10. **flang's Darwin driver needs `SDKROOT`** to find libSystem at link
   time ("ld: library 'System' not found"), same as clang. It links via
   Apple's `ld` from the Command Line Tools (fine — CLT is a macOS
   developer prerequisite anyway). `smoke-test.sh` now auto-resolves
   SDKROOT via `xcrun` on Darwin; r-zig-pixi integration must ensure the
   same (it already manages SDK discovery for zig cc).

With those three: `pixi run smoke` on omicron **PASSES** self-contained —
`hello: OK`, `modules: OK`, compiled/linked/run by our own osx-arm64 flang
against a solver-clean env. **The highest-value platform of the whole
project now works end to end.** Next gate there: the ABI probe, then
r-zig-pixi's macOS validation (removing the gfortran `-O1` cap is the
prize).

### osx-arm64 stages 1, 1.5, 2 all published (evening update)

After the six macOS fixes, the clean packaged builds on omicron went
straight through: `llvm-zig-22.1.8-zig_aa435b6_0.conda` (596 MB compressed,
vs linux's 740 MiB), `lld-zig-22.1.8-zig_d40d935_0.conda` (31 content
files, 220 MiB installed — the ignore_run_exports fix held on the second
platform), and `flang-zig-22.1.8-zig_01c9890_0.conda` — all in
`channel/osx-arm64/`. One more stage-2 lesson first: **the fd-limit fix
must live in EVERY package's osx block, not just llvm-zig's** — flang-22's
link list also exceeds macOS's 256-fd default (`ProcessFdQuotaExceeded`),
so the `ulimit -n 65536` block is now in all four build.sh files. Stage 3
(flang-rt) in flight; the ELF-only `COMPILER_RT_BUILD_CRT=ON` is the
predicted next failure point there.

### r-zig-pixi validation (linux-64): R BUILDS with flang-zig

In a git worktree of `../r-zig-pixi` (branch `flang-zig-validation`, user's
WIP untouched) with `flang-zig`/`flang-rt-zig` swapped in and our channel
first: **`pixi run build` completes — "zig-built R OK: R version 4.6.1"**.
The zig-built R, with every Fortran object compiled by our flang, builds
and passes its own verify step. `pixi run check` (R's regression suite,
incl. the `lapack.R` that catches the gfortran miscompile class) launched
next — result in the following entry.

Two validation-run notes: (1) a fresh conda-forge solve pulls pango 1.58 +
the newly split `libharfbuzz` 14.3, which **breaks R 4.6.1's cairo module
compile** (`hb.h` include churn) — r-zig-pixi's own next lock refresh will
hit this; the validation pinned `pango 1.56.*`/`harfbuzz 14.2.*` to match
its current lock. Unrelated to flang. (2) zig build's parallel failure
reporting can list innocent in-flight steps as "failed command" — a
reported flang failure on `dlamch.f` turned out to reproduce cleanly (exit
0) when run manually; always re-run a "failed command" in isolation before
blaming it.

### lld-swap verified on linux-64: runtime closure 3.9 GiB → 1.5 GiB

flang-zig and flang-rt-zig rebuilt with the new run deps; **both hit the
"already exists" trap again** — extending the earlier lesson: run-dep-only
recipe changes do NOT change the build-string hash either (it really is
host/build deps + variant inputs only). Manual recovery both times, with
the fresh packages' own `info/index.json` supplying the new `depends`
(flang-zig: `lld-zig ==22.1.8` + sysroot, **no llvm-zig**; flang-rt-zig:
only `__glibc`, constrains preserved).

Fresh `pixi run smoke`: **PASS**, and the solved env now contains
flang-zig + flang-rt-zig + lld-zig + sysroot + kernel-headers + tzdata —
**no llvm-zig anywhere**. Measured: **1.5 GiB** installed (was 3.9 GiB
with llvm-zig as flang's run dep). Remaining slimming (not done): lld-zig
ships 289 MiB of which ~230 MiB is `liblld*.a` + headers nobody links at
runtime; llvm-zig also still ships its own now-redundant `bin/lld` copy.
Both are cleanup-on-next-rebuild items, not blockers.

---

## 2026-08-25 — lld-zig split proven viable; osx-arm64 probe run: macOS inverts ADR-1's libc++ story

### lld-zig split: decisive YES

Question from the size work: can `flang-zig`'s 2.98 GiB `llvm-zig` run
dependency be replaced by just lld? **Proven empirically**: in a copy of the
smoke env, deleted all 6,369 `llvm-zig`-owned files except `bin/lld` (56 MiB
stripped) + the `bin/ld.lld` symlink — flang still compiles, links
executables **and** shared libraries (the R-package mode), and the outputs
run correctly. The link line (`flang -v`) confirms `ld.lld` is the *only*
llvm-zig tool invoked at use time; every other input comes from flang-zig,
flang-rt-zig, or the sysroot.

Runtime closure math: flang-zig 880 MiB + lld 56 MiB + flang-rt-zig 38 MiB +
sysroot ≈ **1.2 GiB**, vs 3.9 GiB with the full llvm-zig dependency.
Implementation (a `packages/lld-zig` recipe + flang-zig run-dep swap with
`ignore_run_exports` on llvm-zig's strong export) is queued; note the
flang-zig rebuild for it will get a **new build string** (host-dep change),
so for once the "already exists" trap will not fire.

### osx-arm64 (host `omicron`, M2-class, 10 cores/32 GiB): stage-0 probe run

`pixi run probe`: **5 of 6 checks pass, check 5 (CMake integration) FAILS**
— and the root cause is a genuine platform-story inversion, exactly the kind
of macOS surprise the R1 notes predicted:

**On osx-arm64, conda-forge's zig links libc++ *dynamically*, against
conda-forge's own `libcxx` package** (`zig_impl_osx-arm64` depends on
`libcxx 21.*`; produced binaries reference `@rpath/libc++.1.dylib`) — the
opposite of Linux, where zig statically bundles its own libc++ (the fact
ADR-1 is built on). Worse, zig injects **no `LC_RPATH` whatsoever**, so
*every* C++ binary it links crashes at load with `Library not loaded:
@rpath/libc++.1.dylib` unless the link adds one. Verified both ways on
omicron: bare `$ZIG_CXX t.cpp -o t` → crash; adding
`-Wl,-rpath,$CONDA_PREFIX/lib` → runs, `otool -l` shows the LC_RPATH.

Consequences for the recipes (not yet applied as of this entry):

1. All three `build.sh` need a Darwin branch adding the rpath to link flags
   (and `CMAKE_INSTALL_RPATH` pointing at the install-time lib dir —
   `@loader_path/../lib` is the conda-forge convention).
2. `libcxx` must be an explicit **host + run** dependency on osx in the
   recipes — today it only arrives transitively via zig, a *build* dep,
   whose deps do not propagate to run.
3. **ADR-1's premise inverts on macOS**: our zig-built LLVM will link the
   *same* `libcxx` every other conda-forge osx package uses. There is no
   two-C++-runtimes problem on macOS at all — and by the same token, the
   "cheap path" (building flang against conda-forge's own `llvmdev`, per
   the cost observation in [11](11-r-zig-integration.md)) loses its main
   ABI risk on this platform. Staying on the zig route as specified, but
   the trade-off should be recorded honestly: on macOS the zig route's
   ABI-isolation rationale is gone; what remains is toolchain uniformity.

(Correction on a first misreading: probe check 3 — direct C++
compile+link+run — *also* failed, its log dump was just mistaken for warning
noise. The probe caught the problem in both places; no probe gap. Checks 3,
4 and 5 have since been updated to add the Darwin rpath and to treat
dynamic conda-forge libcxx as the *expected* macOS result.)

---

## 2026-08-11 (later) — full-tree rebuild: llvm-zig finally rebuilt with `-g0`+strip; whole toolchain 59.8 GiB → 3.9 GiB

**Prompted by:** user asked to "rebuild the whole package tree to see if the
changes to the LLVM package size are meaningful." Answer: **very** — this was
the deferred fix from the two previous entries finally being cashed in.

**Ran:** `pixi run build-llvm` (49 min) → channel recovery → `pixi run
build-flang` (53 min) → recovery → `pixi run build-flang-rt` (3 min) →
recovery → fresh `rm -rf .smoke && pixi run smoke`. Sequential, not
`build-all`, because each stage's channel copy had to be manually recovered
from the "already exists" trap **before** the next stage built against it
(all three hit the trap, as expected — only `build.sh` files changed since
the original builds, so all build-string hashes were unchanged).

| package | installed, before | installed, after | compressed, before | compressed, after |
|---|---|---|---|---|
| `llvm-zig` | 42.7 GiB | **2.98 GiB** (14.3x) | 9 GiB | **740 MiB** (11.7x) |
| `flang-zig` | 880 MiB | 880 MiB *(unchanged, expected)* | 100 MiB | 99.6 MiB |
| `flang-rt-zig` | 38.31 MiB | 38.31 MiB *(unchanged, expected)* | 3.31 MiB | 3.31 MiB |
| **total** | **~43.6 GiB** | **~3.9 GiB** | **~9.1 GiB** | **~843 MiB** |

Against the original pre-optimization state (before any of the three size
fixes): **59.8 GiB → 3.9 GiB installed (15x), ~11.1 GiB → ~843 MiB
compressed (13x).**

flang-zig and flang-rt-zig coming out byte-different but size-identical is
exactly right: their own code was already `-g0`+stripped last round, and the
llvm-zig `.a` archives they consume at *build* time don't land in their
packages. The rebuild's purpose for those two was verifying the tree still
builds and links cleanly against the slim llvm-zig — it does. Stage-2 link
also got cheaper (53 min vs 61 min total) since the linker now chews through
debug-free archives.

Verified on the fresh llvm-zig package before promoting it: `readelf -S` on
`bin/llvm-tblgen`, `bin/clang-22`, `lib/libclang-cpp.so.22.1` — zero debug
sections, no `.symtab` (i.e. `--strip-all`/`--strip-unneeded` both took).
Largest remaining files are honest code: `bin/mlir-opt` 137 MiB,
`lib/libclang-cpp.so.22.1` 108 MiB.

**Smoke: PASS** on a fresh throwaway env solved from the recovered channel —
which exercises all three rebuilt packages (llvm-zig comes in as flang-zig's
run dependency).

**What remains, sizewise:** conda-forge's flang stack is ~116 MiB installed
*total* because it dynamically links `libLLVM.so`/`libMLIR.so`/
`libclang-cpp.so` once, while ours statically duplicates LLVM into every
tool binary (ADR-2, the deliberate ABI-safety choice). That ~34x remaining
gap is architectural, not waste — revisiting it means revisiting ADR-2,
which is a separate decision, not a build-flag fix. The per-flag
low-hanging fruit is now fully harvested.

---

## 2026-08-11 — further size cuts: `llvm-strip` + `flang-new` dedup on flang-zig/flang-rt-zig; llvm-zig still deferred

**Prompted by:** follow-up to the `-g0` fix (previous entry) — user asked
"Are there other places where size could be optimized for the flang-zig
package?", then confirmed ("yes") applying both fixes found.

### Investigation: two more concrete, non-speculative wins

1. **`bin/flang-new` was a full second copy of `bin/flang-22`**, not a
   symlink/hardlink — installed by upstream flang's own CMake as two separate
   `install(PROGRAMS ...)` targets pointing at the same built executable.
   Confirmed byte-identical with `cmp` before touching anything. At
   ~140 MiB each post-strip, this alone was pure waste.
2. **`-g0` only stops *new* debug info from being emitted — it does not undo
   the symbol-table/relocation bloat already baked into `-O2`-built
   binaries.** `llvm-strip` (built by our own `llvm-zig`, already a runtime
   dependency) removes symbol tables and any remaining non-essential
   sections. Verified `--strip-all`/`--strip-unneeded` both work against our
   own build first, on a throwaway 738 MiB test binary → 51.5 MiB, before
   touching the real recipes.

**Fix, applied to all three packages' `build.sh` *and* `build.bat`** (Windows
mirrored pre-emptively, unverified there — same pattern as every other
cross-platform fix this session):

- `llvm-zig`: strip pass over `bin/*` (`--strip-all`) and `lib/*.so*`
  (`--strip-unneeded`), inserted after the tblgen safety-net copy loop.
- `flang-zig`: `flang-new` deduplicated into a symlink to
  `flang-<major>` (guarded by a `cmp -s` byte-check — falls back to leaving
  both files alone with a warning if they ever differ), then a strip pass
  over `bin/*` (`--strip-all`).
- `flang-rt-zig`: strip pass over `lib/*.so*` only (`--strip-unneeded`).
  **Deliberately does not touch `.a`/`.o` files** — those are linker inputs
  for consumers (r-zig-pixi links against `libflang_rt.runtime.a`), and
  stripping a static archive's member objects is a different, riskier
  operation than stripping a final binary/shared library. (In practice this
  turned out moot on Linux — `.a` members here already carried zero debug
  sections, because `-g0` in the previous fix already stopped debug info
  from being generated in the first place.)

### Rebuilt flang-zig and flang-rt-zig (llvm-zig still deliberately deferred)

Same scoping as the `-g0` round: apply the fix everywhere, spend rebuild time
only on the two smaller/cheaper packages.

| package | installed, before (post-`-g0`) | installed, after (post-strip/dedup) | compressed, before | compressed, after |
|---|---|---|---|---|
| `flang-zig` | 5.55 GiB | **880 MiB** (6.5x) | 969 MiB | **100 MiB** (9.7x) |
| `flang-rt-zig` | 40.47 MiB | **38.31 MiB** (1.06x) | 3.57 MiB | **3.31 MiB** (1.08x) |
| `llvm-zig` *(still unchanged)* | 42.7 GiB | 42.7 GiB | 9 GiB | 9 GiB |

`flang-rt-zig`'s modest gain is expected and consistent with the design
above: its dominant files (`libflang_rt.runtime.a` 20.80 MiB,
`libflang_rt.runtime.so` 13.34 MiB before stripping down further) are mostly
static archive, which this fix intentionally leaves untouched; only the
`.so` had anything left to strip.

Verified directly, not just trusted:

- `flang-zig`: `bin/flang-new` extracted as a real symlink
  (`lrwxrwxrwx ... flang-new -> flang-22`), `readelf -S bin/flang-22 | grep
  debug` empty.
- `flang-rt-zig`: `readelf -S lib/.../libflang_rt.runtime.so | grep debug`
  empty; `.a` sibling confirmed untouched (still present, same content,
  simply never had debug sections to begin with post-`-g0`).

**Hit the "already exists" packaging trap on both packages again** (expected
— only `build.sh` changed, build-string hash unchanged), recovered with the
now-standard procedure (fresh `.conda` copied over stale, `md5`/`sha256`/
`size`/`depends`/`constrains` patched into `repodata.json` from the fresh
package's own `info/index.json`, `repodata.json.zst` regenerated, stale
shard files deleted).

**Re-verified end to end:** `rm -rf .smoke && pixi run smoke` passes cleanly
— `sum of squares 1..10 = 385.` / `hello: OK`, `modules: OK`. Functionally
unchanged.

**`llvm-zig` remains the dominant unsolved factor.** Three-package installed
total is now ~43.6 GiB (was ~48.3 GiB after the `-g0`-only round, ~59.8 GiB
before either fix) — `llvm-zig`'s untouched 42.7 GiB is now **>97% of the
total**. Applying `-g0`+strip to `llvm-zig` itself remains the single highest-
leverage remaining size fix. *(Update: done the same day — see the entry
above; llvm-zig dropped to 2.98 GiB.)* Separately, and much bigger than
either of these fixes: static-vs-dynamic linking (ADR-2) is still the actual
dominant architectural size driver long-term (conda-forge's flang ships
~116 MiB total via shared `libLLVM.so`/`libMLIR.so`/`libclang-cpp.so`; ours
is fundamentally multi-GB via static duplication into every tool binary) —
noted here again as a distinct, larger, riskier decision that was
investigated but explicitly not pursued this session.

---

## 2026-08-10 — package sizes: found and fixed the `-g0` gap; flang-zig/flang-rt-zig rebuilt, llvm-zig deliberately deferred

**Prompted by:** user noticing `flang-zig`/`flang-rt-zig` were far larger than
conda-forge's equivalents (`flang` 14.5 MiB compressed vs our 2.12 GiB;
`libflang-rt` 2.5 MiB vs our ~20 MiB).

### Root cause: `zig cc`/`zig c++` emit full DWARF debug info by default

Confirmed empirically, not assumed: `readelf -S` on `bin/flang-22` showed
`.debug_info` alone at 1.33 GB, with `.debug_loc`/`.debug_str`/`.debug_line`/
`.debug_ranges` bringing the total to ~3.0 GB of a 3.2 GB binary — `.text`
(actual code) was only 97 MB. The captured `compile_commands.json` for
`Bridge.cpp` showed `-O2 -O3 -DNDEBUG ...` with **no `-g` anywhere** — proving
this isn't something our flags requested. Isolated with a two-line test: the
identical `zig c++` invocation compiling a trivial file with `-g0` added
dropped the object from 81,512 bytes to 1,200 bytes (68x on a trivial file).
`-O2`/`-DNDEBUG` govern optimization and assertions; debug-info emission is a
separate axis in Clang that neither implies, and stock Clang defaults to none
— zig's bundled Clang does not.

**Fix:** added `-g0` to `CFLAGS`/`CXXFLAGS` in all three packages' `build.sh`
*and* `build.bat` (Windows untested but the same zig binary/defaults apply,
so applied pre-emptively). Full reasoning documented inline in
`llvm-zig/recipe/build.sh`, referenced from the other two.

**A near-miss while validating:** the first spot-check after starting the
flang-zig rebuild inspected a *stale leftover work directory from a prior
session* (`o97m4YHjt3I`, containing 24 GB of old objects) instead of the
actual new one — rattler-build had allocated a genuinely fresh work-dir hash
this time (`9v7Bi7XlQC4`, unlike every previous fix this session which reused
the same hash). Caught by checking `ps aux` for the actual running process's
CWD before concluding anything was wrong. Reclaimed the stale directory
(24 GB) once confirmed unrelated to the current build.

### Rebuilt flang-zig and flang-rt-zig (llvm-zig deliberately NOT rebuilt)

**User's explicit choice**, given the cost of another ~50-minute llvm-zig
rebuild: apply the fix everywhere, but only spend the rebuild time on
flang-zig and flang-rt-zig now. This is a *partial* fix, and known to be one
going in — flang-zig statically links llvm-zig's already-built `.a` archives,
which still carry their own embedded debug info regardless of flang-zig's own
flags.

| package | installed, before | installed, after | compressed, before | compressed, after |
|---|---|---|---|---|
| `flang-zig` | 16.87 GiB | **5.55 GiB** (3.0x) | 2.12 GiB | **969 MiB** (2.2x) |
| `flang-rt-zig` | 239 MiB | **40.47 MiB** (5.9x) | ~20 MiB | **3.57 MiB** (5.6x) |
| `llvm-zig` *(unchanged)* | 42.7 GiB | 42.7 GiB | 9 GiB | 9 GiB |

`bin/flang-22` itself: 3.06 GiB → 1.25 GiB. Verified directly with
`readelf -S` that the *remaining* 1.25 GiB binary still carries ~1.1 GB of
debug sections (`.debug_info` 506 MB, `.debug_loc` 248 MB, `.debug_str`
229 MB, `.debug_line` 71 MB, `.debug_ranges` 46 MB) — down from ~3.0 GB
before, a 63% reduction in debug bytes for this one binary, entirely
consistent with "flang's own new code lost its debug info; the
statically-linked LLVM/Clang/MLIR code from unrebuilt llvm-zig kept its own."

**The honest bottom line: total toolchain size barely moved.**
`llvm-zig` (42.7 GiB / 9 GiB compressed) is unchanged and dwarfs the combined
savings on the other two packages (11.3 GiB / 1.15 GiB reclaimed). The
three-package total went from ~59.8 GiB to ~48.3 GiB installed (~19% overall)
— a real but modest win, because the single largest package was intentionally
left untouched. **A full fix requires rebuilding `llvm-zig` with `-g0`**,
deferred to whenever it's next touched for another reason (e.g. starting
osx-arm64, which needs a fresh llvm-zig build anyway).

**Hit the "already exists" packaging trap twice more** (once per package),
applying the now-established recovery both times — extract the fresh
package's own `info/index.json` for `depends`/`constrains`, patch
`repodata.json`'s `md5`/`sha256`/`size` *and* those fields, regenerate
`repodata.json.zst`, drop the sharded index files.

**Re-verified end to end:** `pixi run smoke` fresh (`rm -rf .smoke` first)
still passes cleanly against the resized packages — `sum of squares 1..10 =
385.` / `hello: OK`, `modules: OK`. The size fix changed nothing functional.

---

## 2026-08-08 (final) — clean rebuild published; smoke + ABI probe both pass against our own flang; session complete

**Ran:** final clean `pixi run build-flang` → `build-flang-rt` → `smoke` →
ABI probe against our own flang, on linux-64.

### Both final rebuilds hit the "already exists" trap again — now with the full fix

Both `flang-zig` (71 min) and `flang-rt-zig` (4 min — compiler-rt turned out
cheap, mostly small C files despite ~445 ninja targets) rebuilt cleanly and
published with `⏭ Skipping ... (already exists)` **both times**, confirming
this is a systematic property of unchanged build-string hashes, not a fluke.

**Extended the recovery procedure** from the earlier entry: patching only
`md5`/`sha256`/`size` in `repodata.json` is **not enough** —
`flang-zig`'s stale entry still listed `depends: [llvm-zig, __glibc]` with no
`sysroot_linux-64`, which would have made a fresh solver-driven install repeat
the exact bug just fixed, even though the *file itself* was correct. The
correct recovery, now used for both packages:

1. Copy the fresh `.conda` over the stale one in `./channel/<subdir>/`.
2. Extract the fresh file (`rattler-build package extract`) and read its own
   `info/index.json` — this is the *authoritative* dependency list, generated
   correctly by rattler-build from the recipe.
3. Patch `repodata.json`'s entry: `md5`, `sha256`, `size`, **and** `depends`
   (and `constrains`, where present — `flang-rt-zig` has a `libflang <0.0a0` /
   `libflang-rt <0.0a0` constraint that also needs to survive the patch).
4. Regenerate `repodata.json.zst`; delete the stale sharded index files
   (`repodata_shards.msgpack.zst`, `shards/`) rather than hand-maintain them.

### `pixi run smoke`: PASS, clean, no manual patches

```
== hello ==
  |  sum of squares 1..10 = 385.
  |  hello: OK
  -> PASS

== modules ==
  |  diagonal  = 5.656854249492381
  |  centroid  = 2. 2.
  |  modules: OK
  -> PASS

smoke test PASSED
```

A throwaway environment created purely via `pixi add flang-zig flang-rt-zig`
against the real published channel — no manual dependency additions, no
manually-copied files, no hand-edited `.cfg` content. This is the first time
in the project's history that this has worked without human intervention
inside the environment.

### ABI probe: PASS, against our own flang for the first time

Every prior ABI-probe run this session used **conda-forge's** flang as a
baseline (see the earlier entry). This is the first time it ran against our
own zig-built `flang`:

```
== toolchain ==
  flang : .../bin/flang
          flang version 22.1.8 (...)
          Target: x86_64-conda-linux-gnu
  zig cc: .../bin/x86_64-conda-linux-gnu-zig-cc

== running ==
  bind(C) scalar by value      ok
  assumed-size array byref     ok
  complex*16 argument          ok
  hidden character length      ok

ABI probe passed: zig cc and flang agree.
```

Identical result to the conda-forge baseline. `zig cc`-compiled C and
our-flang-compiled Fortran agree on: `bind(C)` scalar passing, F77-style
assumed-size array by-reference passing (the actual `.Fortran()`/R-calling
convention), `COMPLEX*16` arguments (the historically fragile one), and hidden
`CHARACTER` length arguments. **This is the real gate before wiring this
compiler into r-zig-pixi, and it is green.**

### Session summary — every bug found and fixed, linux-64

| # | Stage | Bug | Fix |
|---|---|---|---|
| 1 | 1 | `llvm-exegesis` link fails: `__rseq_size`/`__rseq_offset` need glibc ≥2.35, sysroot pins 2.28 | `LLVM_TOOL_LLVM_EXEGESIS_BUILD=OFF` |
| 2 | 1 | `LLVM_INCLUDE_TESTS=ON` hard-depends on the now-disabled `llvm-exegesis` target | `LLVM_INCLUDE_TESTS=OFF` |
| 3 | 2, 3 | `FlangCommon.cmake` uses `cmake_push_check_state()` without including the module that defines it | `CMAKE_PROJECT_INCLUDE` seed file forcing `include(CMakePushCheckState)` |
| 4 | 2, 3 | `.pixi`-symlink (our own disk-space fix) causes a logical-vs-canonical path split; `cmake --install`'s RPATH rewrite fails a literal string match | `CMAKE_BUILD_WITH_INSTALL_RPATH=ON` |
| 5 | 3 | `float128.h`'s libc++ detection (`_LIBCPP_VERSION`) only works for C++ files; the C file `complex-reduction.c` wrongly enables `COMPLEX(16)` support the C++ side never defines | `-D_LIBCPP_VERSION=1` in `CFLAGS` only |
| 6 | 2 | `CONDA_TOOLCHAIN_HOST` fallback missing → `flang.cfg` never written at all | copied the fallback `case` block from `llvm-zig` |
| 7a | 2 | `sysroot_linux-64` never a runtime dependency → `--sysroot=` in `flang.cfg` points nowhere outside the build sandbox | added to `recipe.yaml`'s `run:` |
| 7b | 1, 3 | No GCC anywhere in the toolchain (by design), but `flang.exe`'s driver does classic GNU/Linux CRT-object probing at runtime | built `compiler-rt` (`COMPILER_RT_BUILD_CRT=ON`) in stage 3, relocated its output into the clang resource dir, added `-fuse-ld=lld --rtlib=compiler-rt` to `flang.cfg` |

Plus one **tooling trap**, not a bug in our recipes: `pixi publish` silently
skips re-copying a package when its build-string hash is unchanged (which
happens whenever only `build.sh`/`recipe.yaml` run-deps change, not
variant/host-dep inputs) — always verify the channel file's checksum actually
changed after such a fix, and always re-sync `depends`/`constrains` from the
fresh package's own `info/index.json`, not just the file hash.

**None of these bugs are in our own architecture or CMake flag choices** —
every one is a gap between upstream flang/flang-rt's assumptions (built and
tested against gcc+libstdc++ or MSVC, never libc++, never GCC-less) and this
specific combination this project deliberately set out to build. That the
list is this long, and none of it required abandoning the architecture, is
itself a reasonable signal that ADR-1 was the right call.

### Status: linux-64 is done

All items in [01](01-goals-and-scope.md)'s "Definition of done" are met on
linux-64: `build-all` succeeds, `smoke` passes, `flang --version` reports the
right version, and (from Q5, resolved two entries ago) there's no C++ runtime
leak. The ABI probe — the actual gate for r-zig-pixi — passes.

**Next session should start with osx-arm64** ([01](01-goals-and-scope.md)'s
priority order, [11](11-r-zig-integration.md)'s rationale), reading
[09](09-risks-and-open-questions.md) R1 first. Given how many of this
session's bugs were libc++-specific gaps in flang/flang-rt that conda-forge
never exercises, expect macOS — a *second* libc++ platform, but with a
completely different C library/CRT story than Linux's sysroot — to surface
its own new set rather than repeat these exact five.

---

## 2026-08-08 (even later) — FIRST SUCCESSFUL END-TO-END RUN: two more bugs, both now fixed and validated

**This is the milestone the whole project has been building toward:** a
Fortran program, compiled and linked by our own zig-built `flang`, actually
running and producing correct output.

```
$ flang tests/hello.f90 -o hello && ./hello
 sum of squares 1..10 = 385.
 hello: OK
$ flang tests/modules.f90 -o modules && ./modules
 diagonal  = 5.656854249492381
 centroid  = 2. 2.
 modules: OK
```

Getting here required finding two more bugs after the `CONDA_TOOLCHAIN_HOST`
fix (previous entry) — both discovered by actually trying to link and run a
program, which nothing before this point had done (every prior check was
either frontend-only or used conda-forge's flang instead of ours).

### Bug 6 — `sysroot_linux-64` was never a runtime dependency of flang-zig

With `flang.cfg` now being written (previous entry's fix), linking failed
differently:

```
/usr/bin/ld: cannot find Scrt1.o / crti.o / crtbeginS.o / -lm / -lgcc / -lc ...
```

`flang.cfg`'s `--sysroot=<CFGDIR>/../x86_64-conda-linux-gnu/sysroot` — the
same convention conda-forge's clangdev uses — pointed at a path that only
existed inside the *build sandbox* (where `sysroot_linux-64` was a build
dependency). Outside it, in a real install, nothing was ever there:
`flang-zig/recipe/recipe.yaml`'s `requirements/run` never listed
`sysroot_linux-64`, unlike conda-forge's own `flang-feedstock`, which does.

**Fix:** added `sysroot_${{ target_platform }} >=${{ c_stdlib_version }}`
under `if: linux` in `flang-zig/recipe/recipe.yaml`'s `run:` section.

### Bug 7 — flang has no GCC anywhere in its toolchain, but its driver assumes one

Even with a real sysroot providing `crt1.o`/`crti.o`/`crtn.o` (glibc's own
objects), linking *still* failed on `crtbeginS.o`, `libgcc`, `libgcc_s` —
none of which `sysroot_linux-64` provides. Those are **compiler-runtime**
objects, normally supplied by an actual GCC install (conda-forge's
`gcc_impl_linux-64` or similar). We have no GCC anywhere in this toolchain
by design (ADR-1) — `flang.exe` is a genuine Clang-derived driver (not
`zig cc`), and left to its own defaults it does classic GNU/Linux toolchain
probing at runtime, assuming a GCC install exists. It doesn't, here.

**Root cause was two-layered:**

1. Stage 1 (`llvm-zig`) never built `compiler-rt` — only
   `LLVM_ENABLE_PROJECTS=clang;lld;mlir`. LLVM's `compiler-rt`, built with
   `COMPILER_RT_BUILD_CRT=ON`, produces exactly the GCC-independent
   replacements needed: `clang_rt.crtbegin.o` / `clang_rt.crtend.o` and
   `libclang_rt.builtins.a` (replacing `libgcc.a`). Clang's driver
   automatically prefers these over GCC's objects once told
   `--rtlib=compiler-rt`.
2. Even after building compiler-rt, its own CMake installs these files to
   `$PREFIX/lib/linux/` — a **top-level sibling** of `lib/clang/`, not
   *inside* the clang resource directory Clang's driver actually searches
   (`$PREFIX/lib/clang/<major>/lib/linux/`). Left where CMake put them,
   `--rtlib=compiler-rt` still finds nothing.

**Fix, three parts:**

1. `flang-rt-zig/recipe/build.sh` now builds `compiler-rt` *alongside*
   `flang-rt` in the same `-S runtimes` invocation
   (`LLVM_ENABLE_RUNTIMES="compiler-rt;flang-rt"`), with
   `COMPILER_RT_BUILD_CRT=ON` and every other `COMPILER_RT_BUILD_*` component
   (sanitizers, XRay, memprof, profiling, ORC, libFuzzer) turned off — none
   of it is needed to link a Fortran program, all of it costs build time.
   `COMPILER_RT_DEFAULT_TARGET_ONLY=ON` additionally required
   `CMAKE_C_COMPILER_TARGET` to be set even for a **native** (non-cross)
   build, which nothing previously set on this path — added the same
   `CONDA_TOOLCHAIN_HOST` fallback used elsewhere, this time to the
   native-build branch.
2. A new step in `build.sh` after install, copying (not symlinking, to
   survive package re-extraction) `$PREFIX/lib/linux/*` into
   `$PREFIX/lib/clang/<major>/lib/linux/` — the location Clang's driver
   actually searches.
3. `flang-zig/recipe/build.sh`'s `flang.cfg` now includes `-fuse-ld=lld`
   (route through `llvm-zig`'s own bundled `ld.lld`, already a runtime
   dependency, rather than depending on whatever `ld` a host happens to
   have — this dev machine's system binutils happened to exist and mask
   that we were silently relying on it) and `--rtlib=compiler-rt`.

### How this was validated without paying for more full rebuilds

Each fix was tested **in place**, without a `pixi publish` cycle, before
committing to the expensive real pipeline:

- Added `sysroot_linux-64` directly to the throwaway smoke-test environment
  (`pixi add sysroot_linux-64` in `.smoke/`) — confirmed it was *necessary
  but not sufficient* (got past `Scrt1.o`, still missing `crtbeginS.o`).
- Resumed `flang-rt-zig`'s build **in place** (same validated pattern as
  every other fix this session) to build compiler-rt cheaply and inspect
  exactly where its output landed.
- Manually copied the freshly-built `compiler-rt` artifacts into the
  smoke-test environment's clang resource directory, and manually rewrote its
  `flang.cfg` with the two new flags — **this is what actually produced the
  first successful `hello`/`modules` run above**, entirely without an
  expensive `pixi publish` cycle.

All three fixes are now in the recipe files. A final clean `pixi run
build-flang` → `build-flang-rt` → `smoke` sequence is in progress as of this
entry to produce genuinely self-consistent, correctly-published packages (the
manual patches above proved the *architecture* works, but the channel itself
still held pre-fix artifacts) — **check the next entry for that outcome.**

### A packaging trap worth remembering: `pixi publish` silently skips existing filenames

Discovered mid-session: rebuilding `flang-zig` after the `CONDA_TOOLCHAIN_HOST`
fix produced a build string hash (`zig_c2a7154_0`) **identical** to the
pre-fix build — run-dependency and script-content changes do not appear to
enter the hash, only host/build dependency and variant inputs do. `pixi
publish --to ./channel` saw that filename already existed and **silently
skipped copying the new (fixed) artifact over it**, printing
`⏭ Skipping ... (already exists)` and still reporting overall success. The
channel kept serving the *stale, pre-fix* package.

**Recovery:** `pixi publish --force` exists for exactly this but forces
another full rebuild-from-source (the "always re-copies source" behaviour
noted elsewhere). Cheaper: manually overwrote the stale `.conda` file, then
patched `repodata.json`'s `md5`/`sha256`/`size` for that entry by hand
(computed via Python `hashlib`), regenerated `repodata.json.zst`, and deleted
the (now-stale, unpatched) sharded index files
(`repodata_shards.msgpack.zst`, `shards/`) rather than hand-maintain them —
local `file://` channels resolve fine from plain `repodata.json` alone.

**Lesson for future sessions:** after any fix that changes only a build
script (not recipe/variant inputs) and you see "already exists" during
publish, **verify the channel file's checksum actually changed** before
trusting the "success" — it will report success either way.

---

## 2026-08-08 (later) — stage 3 succeeds cleanly; smoke test finds a stage-2 gap

**Ran:** `pixi run build-flang-rt` on linux-64.

### Stage 3: PASS, first attempt at the CMake level — but a real runtime bug

Configure and compile went cleanly (no `cmake_push_check_state` recurrence —
`CMAKE_PROJECT_INCLUDE` *does* propagate through the `-S runtimes` build, so
the sed-patch fallback was never needed). At the final link of
`libflang_rt.runtime.so`, a new, different bug:

```
ld.lld: error: undefined symbol: _FortranACppSumComplex16
>>> referenced by complex-reduction.c:126
>>>               .../complex-reduction.c.o:(_FortranASumComplex16)
>>> did you mean: _FortranACppSumComplex10
```

(plus `ProductComplex16`, `DotProductComplex16`, `ReduceComplex16Ref`,
`ReduceComplex16Value` — all the `COMPLEX(KIND=16)` reduction entry points.)

**Root cause, found by reading `flang/include/flang/Common/float128.h`:**
that header decides whether 128-bit `__float128` support is enabled with

```c
#if (defined(__FLOAT128__) || defined(__SIZEOF_FLOAT128__)) && \
    !defined(_LIBCPP_VERSION) && !defined(__CUDA_ARCH__)
```

— deliberately disabled under libc++, whose header comment explains why:
*"libc++ does not fully support `__float128` right now, e.g.
`std::complex<__float128>` multiplication ends up calling `copysign()` that
is not defined for `__float128`."* **This is upstream correctly anticipating
our exact situation** (ADR-1: zig always links libc++). But the detection
only works for C++ translation units — `_LIBCPP_VERSION` is defined by
libc++'s own headers, and the file only probes for it behind
`#ifdef __cplusplus / #include <cstddef>`.
`flang-rt/lib/runtime/complex-reduction.c` is a **C** file that also
includes this header: under C, `__cplusplus` is undefined, `<cstddef>` is
never included, `_LIBCPP_VERSION` is never seen — so the C file wrongly
concludes float128 support **is** available (zig's clang defines
`__SIZEOF_FLOAT128__` regardless of C++ stdlib) and emits calls to the
Complex16 entry points, while the C++ side (`sum.cpp`, `product.cpp`, ...)
correctly sees libc++ and never defines them. Declared in C, never defined
in C++, only under libc++ — exactly why conda-forge (libstdc++, no
`_LIBCPP_VERSION` ambiguity in either language) never encounters this.

**Fix:** `-D_LIBCPP_VERSION=1` added to `CFLAGS` (not `CXXFLAGS`) in
`flang-rt-zig/recipe/build.sh`. Grepped the whole flang/flang-rt tree first —
this macro is checked nowhere else, so only its definedness matters, not the
value. This makes the C file reach the same "disable float128" conclusion
the C++ side already reaches, restoring upstream's actual intent rather than
routing around it. Mirrored into `build.bat` for Windows, marked unverified
there.

**Validated cheaply first:** cleared the work directory's cached `build/`
(a mere env-var change doesn't invalidate CMake's already-cached
`CMAKE_C_FLAGS`, so a plain reconfigure wouldn't have picked it up) and
resumed via the raw-script pattern — clean link, no undefined symbols, the
runtime glob-and-symlink logic in `build.sh` found both `libflang_rt.runtime.a`
and `.so`. *Then* ran the real `pixi run build-flang-rt` for an actual
packaged/tested/published artifact — this one was fast (72 targets, ~2
minutes total) since flang-rt is far smaller than flang itself.

**Result: PASS.** Published `flang-rt-zig-22.1.8-zig_7d4df44_0.conda` to
`./channel/linux-64/` — **233.01 MiB installed, 41 files.** Largest:
`libflang_rt.runtime.a` (145.26 MiB), `libflang_rt.runtime.so` (87.50 MiB).

**All three stages now build successfully on linux-64.** Five bugs found and
fixed across the three stages this session — none in our own CMake flags or
architecture, all in gaps between upstream flang/flang-rt's assumptions and
a standalone, libc++-linked, glibc-2.28-floor build that nobody else
exercises this combination of:

1. `llvm-exegesis` vs. glibc < 2.35 (`__rseq_size`/`__rseq_offset`) — stage 1
2. `LLVM_INCLUDE_TESTS=ON` hard-depending on the now-disabled `llvm-exegesis`
   target — stage 1
3. `FlangCommon.cmake`'s missing `include(CMakePushCheckState)` — stages 2 & 3
4. `.pixi`-symlink RPATH mismatch at `cmake --install` time — stages 2 & 3
5. `float128.h`'s libc++ detection gap for C translation units — stage 3

### Q5 (two C++ runtimes in one process): RESOLVED — no leak

```
$ nm -D --defined-only lib/libflang_rt.runtime.so | grep -E '_Znwm|_ZdlPv|__cxa_throw|__cxa_begin_catch'
(no output)
$ ldd lib/libflang_rt.runtime.so
	linux-vdso.so.1, libm.so.6, libc.so.6, ld-linux-x86-64.so.2,
	libresolv.so.2, libpthread.so.0, libdl.so.2, librt.so.1, libutil.so.1
	(no libstdc++, no libc++)
```

No C++ runtime symbols exported, no C++ runtime linked at all. Safe to load
`libflang_rt.runtime.so` alongside libstdc++-based R packages (Rcpp,
data.table, ...) — the concern in [09](09-risks-and-open-questions.md) Q5 is
closed.

### `pixi run smoke`: FAILED — a second, different bug in stage 2

First real link-and-run test of our own flang (everything before this only
tested the frontend, or used conda-forge's flang). Compiling `tests/hello.f90`
and `tests/modules.f90` through the throwaway smoke-test environment
**succeeded** (flang linked them without error, itself evidence flang-rt's
static archive resolves correctly at link time — the Q5-adjacent symbol gap
does not appear in the static `.a`, only would have blocked the `.so`).
**Running the produced binaries failed:**

```
./hello: error while loading shared libraries: libflang_rt.runtime.so:
cannot open shared object file: No such file or directory
```

`readelf -d hello` showed **no RPATH/RUNPATH entry at all**, and no
`*.cfg` file existed anywhere in the installed environment — meaning stage
2's driver-config-file block (documented in [04](04-build-stages.md) and
flagged as an open risk, R8, in [09](09-risks-and-open-questions.md)) never
ran at all.

**Root cause:** `flang-zig/recipe/build.sh` only *checks*
`if [[ -n "${CONDA_TOOLCHAIN_HOST:-}" ]]` before writing `flang.cfg` — unlike
`llvm-zig/recipe/build.sh`, it never *sets* a fallback value.
`CONDA_TOOLCHAIN_HOST` is normally populated by conda-forge's gcc/clang
compiler activation packages, which this project never uses (zig is the
compiler). The variable was simply never set, the whole cfg-writing block
was silently skipped, and nothing downstream noticed until a produced binary
actually tried to run outside the build sandbox.

**Fix:** copied the exact fallback `case` block from `llvm-zig/recipe/build.sh`
into `flang-zig/recipe/build.sh`, right before the stage-1-presence sanity
check. Validated via the raw-script resume pattern first (confirmed
`[[ -n x86_64-conda-linux-gnu ]]` now true, `flang.cfg` /
`x86_64-conda-linux-gnu-flang.cfg` written with the expected `-rpath`/
`--sysroot` content) — this resume was fast since nothing needed
recompiling, only the tail of the script re-ran. A full `pixi run build-flang`
re-run (needed for an actual packaged/tested/published artifact — see the
"re-running pixi publish always forces a full recompile" lesson from earlier)
was in progress as of this entry; **check the next entry for the outcome**,
and re-run `pixi run smoke` immediately after to get the real end-to-end
confirmation this project has been building toward.

**Updates R8** in [09](09-risks-and-open-questions.md): the config-file
*mechanism* (the `.cfg` syntax, `-rpath`/`--sysroot` content, `<CFGDIR>`
expansion) was correct and works exactly as intended the moment it actually
runs — the bug was a silently-skipped build-script guard, not a wrong
mechanism. R8 should be marked resolved once `pixi run smoke` passes.

---

## 2026-08-08 — stage 2 (flang-zig) succeeds; two new bugs found and fixed

**Ran:** `pixi run build-flang` on linux-64, three attempts.

### Attempt 1: full compile succeeded (65 min, 427/427 targets); install failed on RPATH

Configure, compile and link all completed cleanly, including `bin/flang`
itself. `cmake --install` got through most libraries and binaries, then
failed installing `bin/bbc`:

```
CMake Error at build/tools/bbc/cmake_install.cmake:55 (file):
  file RPATH_CHANGE could not write new RPATH: ...
  which does not contain: ...
```

**Root cause, confirmed by reading the binary's actual RUNPATH with
`readelf -d`:** `packages/flang-zig/.pixi` is a symlink to
`/data/gamma/.../pkg-pixi/flang-zig` (our own fix for the disk-exhaustion
incident, previous entry). `$PREFIX`/`$BUILD_PREFIX` are set using the
LOGICAL (symlinked) path throughout the build, but the linker embedded the
REAL (canonical, post-symlink) path in `bin/bbc`'s RUNPATH. CMake's
`file(RPATH_CHANGE)` does a literal byte-for-byte match against the OLD
rpath it recorded at configure time (the logical path) and fails when the
binary's actual embedded rpath (the real path) doesn't match — even though
both refer to the identical file.

**This is a direct, previously-unforeseen side effect of the `.pixi`
symlink fix.** Only `bin/bbc` failed (not `flang`, which apparently hadn't
been reached yet — the install script processes `tools/bbc` before
`tools/flang-driver`, so the hard error aborted before `flang` itself was
ever copied to `$PREFIX`). **The whole install failing meant `flang` was
NOT actually installed despite the compile succeeding** — this is not a
"mostly worked" situation, it's a full stage failure.

**Fix:** `-DCMAKE_BUILD_WITH_INSTALL_RPATH=ON`, added to all three
build.sh (and the Windows build.bat, defensively — the mechanism is
POSIX-specific but the flag is harmless there). This makes CMake link
binaries directly with their final install RPATH, skipping the
old-rpath-must-match rewrite step entirely. Added to llvm-zig and
flang-rt-zig too, pre-emptively, since they have the same symlink exposure
even though stage 1 happened not to trip it.

**A bug introduced while fixing this, caught before it shipped:** the first
attempt at this fix put a multi-line `#`-comment *between* two
backslash-continued lines of the `cmake ... \` invocation. Verified with a
throwaway test (`echo foo \ ... # comment ... \ bar` splits into two
separate commands, the second failing with "command not found") — a `#`
starting a word inside a backslash-continuation block terminates the
*entire* multi-line command at that point, silently truncating everything
after it. **Never interleave a `#comment` line between `\`-continued
arguments in bash** — put explanatory comments entirely before or after the
continued command, never inside it. Fixed by moving the comment above the
`cmake` invocation in all three files.

### Attempt 2: manual resume (raw script), confirms both fixes work

Rather than lose the 427/427 already-compiled objects, resumed by editing
the surviving work directory's script snapshot in place and re-running
`source build_env.sh && ./conda_build.sh` directly (same pattern as
stage 1's exegesis fix). Completed in a few minutes — reconfigure + relink
+ install, no recompile, `test -x $PREFIX/bin/flang` passed, no RPATH
error. This validated the fix cheaply before spending a full cycle on it,
but only ran the raw build script, not the real `pixi publish` pipeline
(no packaging, no test execution, no channel index).

### Attempt 3: full `pixi run build-flang`, actually published — but a full recompile

**Learned the hard way:** re-invoking `pixi publish` reuses the same
work-dir hash (`o97m4YHjt3I`, unchanged since only `build.sh`'s content
changed, not the recipe/variant hash inputs) but **still re-copies the
source tree into `work/`**, which refreshes file mtimes and invalidates
ninja's dependency tracking — forcing a full 427-target recompile despite
nothing source-level having changed. There is no cheap way to get
`pixi publish` to reuse a previous ninja build directory; the "resume in
place" trick only works by *not* going through `pixi publish` again.

**Result: PASS.** 71 minutes total (65 min build/install + ~5 min
packaging). Published `flang-zig-22.1.8-zig_c2a7154_0.conda` to
`./channel/linux-64/` — **16.87 GiB installed, 447 files, 2.12 GiB
compressed.** Largest files: `bin/flang-22` (3.06 GiB), `bin/flang-new`
(3.06 GiB, likely a hardlink/duplicate of flang-22), `bin/bbc` (2.73 GiB),
`lib/libFortranSemantics.a` (2.21 GiB), `lib/libFortranLower.a` (1.67 GiB).

**Independently verified** (not just trusting the pipeline's exit code —
the log showed no explicit "running test" section, only test files being
staged into the package): extracted the published `.conda` directly and
ran the recipe's own test commands by hand.

```
$ bin/flang --version
flang version 22.1.8 (...)
Target: x86_64-conda-linux-gnu
$ bin/flang -S -emit-llvm hello.f90 -o hello.ll   # exit 0
$ grep -c define hello.ll
2
```

Matches the recipe test's `grep -q "define"` check exactly. `Target:
x86_64-conda-linux-gnu` matches stage 1's `LLVM_DEFAULT_TARGET_TRIPLE`.

**Memory during compile:** peaked around 39/62 GiB used (23 GiB available)
through `lib/Lower`, the heaviest library — comfortable headroom at
`FLANG_PARALLEL_COMPILE_JOBS=2`, no OOM risk observed on this 62 GiB
machine.

**Resolves:** the `cmake_push_check_state` bug from the first attempt this
session (see below) stayed fixed across all three attempts — no
regression.

---

## 2026-08-08 — earlier same day: `cmake_push_check_state` bug (stage 2, first configure attempt)

**Ran:** `pixi run build-flang`, before any of the above.

**Result: FAILED at configure**, ~26 seconds in:

```
CMake Error at cmake/modules/FlangCommon.cmake:78 (cmake_push_check_state):
  Unknown CMake command "cmake_push_check_state".
```

**Root cause:** `flang/cmake/modules/FlangCommon.cmake` calls
`cmake_push_check_state()`/`cmake_pop_check_state()` (in its `quadmath.h`
detection, reached because zig's clang auto-detected a system GCC
installation but `quadmath.h` wasn't found via the direct check) without
ever `include(CMakePushCheckState)` — it only includes
`CheckCSourceCompiles` and `CheckIncludeFile`. This is a real gap in
upstream flang's own CMake, that a standalone/out-of-tree build (this one,
and conda-forge's) can hit directly; an in-tree LLVM super-build likely
never notices because something else processed earlier happens to pull in
the module first (CMake module state is global per configure run).

**Fix:** `-DCMAKE_PROJECT_INCLUDE=<recipe>/cmake-project-include.cmake`,
a one-line seed file containing `include(CMakePushCheckState)`, injected
via CMake's standard `CMAKE_PROJECT_INCLUDE` hook (processed right after
`project()`, well before `FlangCommon.cmake` is reached). Added to both
`flang-zig` and `flang-rt-zig` (which also processes `FlangCommon.cmake`,
being "shared between Flang and Flang-RT" per its own header comment) —
untested for stage 3 as of this entry; stage 3 builds via `-S runtimes`,
which may process this file through a different (possibly nested
ExternalProject-style) CMake invocation where `CMAKE_PROJECT_INCLUDE`
might not propagate the same way it did for stage 2's direct `-S flang`
build. Verify when stage 3 is attempted; if it resurfaces there, the
fallback is sed-patching `FlangCommon.cmake`'s source directly (works
regardless of project nesting).

Kept entirely on our side (a build-time include, not a source patch),
self-documented in `cmake-project-include.cmake`.

---

## 2026-08-07 (even later) — disk exhaustion on the primary disk; build relocated to /data

**Ran:** `pixi run build-llvm` for real (first genuine compile attempt) on
this host (`gamma`).

### Attempt 1: got to 99% (6682/6735 targets), then a real, fixable bug

47 minutes in, failed linking `llvm-exegesis` (an optional microarch
benchmarking tool):

```
ld.lld: error: undefined symbol: __rseq_size
ld.lld: error: undefined symbol: __rseq_offset
```

`__rseq_size`/`__rseq_offset` are glibc symbols for restartable-sequence
thread registration, only present in **glibc >= 2.35**. Our sysroot
deliberately pins 2.28 for the glibc-floor story ([05](05-platform-matrix.md)).
llvm-exegesis is irrelevant to flang — fixed by disabling it:
`-DLLVM_TOOL_LLVM_EXEGESIS_BUILD=OFF` in both `build.sh` and `build.bat`.

**Resumed from the surviving work directory** (rattler-build's `.pixi/bld/.../work`
survives a failed build) to avoid redoing 47 minutes of compilation — edited the
snapshot copy of the build script in place, re-sourced `build_env.sh`, re-ran.
Worth remembering for any future mid-build fix.

That surfaced a second, related bug: `LLVM_INCLUDE_TESTS=ON` makes
`test/CMakeLists.txt` wire `check-llvm-tools-*` targets with a **hard**
`add_dependencies()` on `llvm-exegesis`, so CMake's generate step fails outright
once the tool is disabled ("dependency target llvm-exegesis ... does not
exist"). Fixed by turning `LLVM_INCLUDE_TESTS` off too — we never intended to
run `check-llvm` anyway, and tblgen installation is governed by
`LLVM_INSTALL_UTILS`, not this flag. Both fixes are now in `build.sh`/`build.bat`
with the reasoning inline.

### Attempt 2: disk exhaustion, unrelated to the recipe

Second resume died with **exit 134 (SIGABRT)** — not a build bug. The root
filesystem (`/dev/nvme0n1p2`, 476 GB, shared with other sessions on this host)
filled to 100% (471/476 GB used, then down to low tens of MB free). The stage-1
work tree alone was 53 GB and climbing; combined with `~/.cache/rattler` (145 GB,
shared across other pixi projects on this box) and other tenants' project
directories (`~/projects` 151 GB, `~/workspaces` 28 GB), there was no room left
to finish linking + installing + packaging.

This machine hosts multiple concurrent sessions (other zellij panes, an
`opencode` process visible in `ps`), so the large shared caches were not touched
— only my own throwaway scratch conda environments (`abicheck`, `zigprobe`,
~4.4 GB) were removed, and even that wasn't enough.

**User pointed at a second disk**: `/data/gamma/luciorq/workspaces/temp`, 8.3 TB
total / 7.8 TB free (`gammadata` filesystem, separate device from the root
`nvme0n1p2`).

### First fix attempted (`--build-dir`): did NOT work — corrected below

Initially tried redirecting via:

```bash
PIXI_CACHE_DIR=/data/gamma/luciorq/workspaces/temp/pixi-cache \
  pixi publish --path packages/llvm-zig --to ./channel \
  --build-dir /data/gamma/luciorq/workspaces/temp/build
```

This build actually **succeeded** (see below) — but investigating afterward,
`--build-dir` had **no effect**: `packages/llvm-zig/.pixi/bld/...` still grew
to 113 GB on the root disk; `/data/.../build` stayed essentially empty (29 KB).
It succeeded anyway only because other tenants on this shared host apparently
freed space concurrently during the ~54-minute build (root disk usage dropped
from 413 GB to 365 GB used *during* a run that itself added ~120 GB — the only
explanation is concurrent activity from other sessions, not anything this
project did). **Do not rely on this — it was luck, not a fix.**

`PIXI_CACHE_DIR` *did* work (verified via `pixi info --extended`), but the
package cache was never the actual disk-space problem — the `.pixi/bld` work
tree was.

### Actual, verified fix: symlink `<package>/.pixi` to the roomy disk

Filesystem-level, tool-agnostic, does not depend on any flag being honored:

```bash
mkdir -p /data/gamma/luciorq/workspaces/temp/pkg-pixi/llvm-zig
mv packages/llvm-zig/.pixi /data/gamma/luciorq/workspaces/temp/pkg-pixi/llvm-zig
ln -s /data/gamma/luciorq/workspaces/temp/pkg-pixi/llvm-zig packages/llvm-zig/.pixi
```

Applied to `llvm-zig` after the fact (moved 122 GB — `bld` 113 GB +
`artifacts-v0` 8.5 GB — across filesystems; this took several minutes since it
is a cross-device copy+delete, not a rename). Applied to `flang-zig` and
`flang-rt-zig` **preemptively**, before their first build, since for those the
symlink can just point at an empty directory (no data to move).

Each package needs its own symlink — they do not share one `.pixi`. The root
workspace's own `.pixi/` (dev tools: zig-probe, rattler-build) is small
(~1.5 GB) and was left alone.

**This pattern — not `--build-dir` — is what `docs/07-local-workflow.md` now
documents.** If you are continuing this project on `gamma` (or hit the same
problem on another constrained host), symlink each package's `.pixi` before
its first build, don't reach for `--build-dir`.

---

## 2026-08-07 (later) — reframed around r-zig-pixi; W1 resolved; ABI probe validated

**Context change:** the consumer is `r-zig-pixi` (R built from source with zig
cc/c++), not conda-forge's `r-base`. It already uses conda-forge flang on
linux-64 and falls back to gfortran elsewhere. That inverts the priorities —
see [11](11-r-zig-integration.md) and the table above.

### W1 RESOLVED: `zig_win-64` targets MSVC

`xc_w64` in zig-feedstock is `cross_target_platform_ == "win-64"`,
**unconditionally**, so it is true for the plain native package too and selects
`zig_triplet: "x86_64-windows-msvc"`. The `x86_64-w64-mingw32` conda triplet is
only a binary-name prefix.

**Wrong ABI for R.** R (upstream Rtools43+, conda-forge `r-base win-64`, and
r-zig-pixi's gnuwin32 build) is MinGW-w64/UCRT. conda-forge's own
`flang_win-64` is MSVC too (`CHOST: x86_64-pc-windows-msvc`,
`FFLAGS=-fms-runtime-lib=dll`), which is exactly why r-zig-pixi dropped it.

**Fixed in the recipes:** the Windows build scripts now pass
`--target=x86_64-windows-gnu` explicitly (the wrapper only injects its own
`-target` when the caller supplies none) and set
`LLVM_DEFAULT_TARGET_TRIPLE=x86_64-w64-windows-gnu`. zig backs this: its own
`testing/test_mingw_crt.py` asserts `libucrt.a` and `libwinpthread.a` ship in
the package — UCRT + winpthread, the same world `gcc_impl_win-64` lives in.
New risk **R9** tracks that flang has never really been aimed at `windows-gnu`.

### ABI probe: PASS on linux-64 (baseline)

**Ran:** `scripts/abi-probe.sh` in an env with conda-forge `flang 22.1.8` +
`flang-rt_linux-64` + `zig_linux-64 0.16.0`. Fortran half compiled by flang,
C half by `zig cc`, deliberately different compilers.

```
bind(C) scalar by value      ok
assumed-size array byref     ok
complex*16 argument          ok
hidden character length      ok
```

This is the **baseline to compare our own flang against**, and it independently
confirms r-zig-pixi's working premise: a non-zig-built flang interoperates fine
with zig-built C, because the only linkage is `libflang_rt`'s `extern "C"` API.

Two things learned wiring it up, both matching r-zig-pixi's own findings:

- `libflang_rt.runtime` lives in the **clang resource dir**
  (`$PREFIX/lib/clang/22/lib/x86_64-unknown-linux-gnu`), which is on neither the
  default link path nor the loader path. Needs explicit `-L` **and** `-rpath`.
  This is why r-zig-pixi globs for it and passes `FLIBS` by hand.
- conda-forge's flang reports `Target: x86_64-conda-linux-gnu`.

### Also changed

- Dropped the `flang-zig-activation` package drafted earlier: r-zig-pixi
  consumes flang as a plain dependency and detects it by **binary name on
  PATH**, not via `${{ compiler('fortran') }}`. No activation package needed.
- Added `tests/abi/` + `scripts/abi-probe.sh` + `pixi run abi-probe`.
- New risks **R9** (windows-gnu flang) and **Q5** (two C++ runtimes in one R
  process). **W2** sharpened: `${{ stdlib('c') }}` → `vs2022` is now clearly
  questionable against a MinGW target.

---

## 2026-08-07 — repository scaffolding, stage 0, recipe rendering

**Done:** repo structure, three package recipes, docs 01–10, CI workflow,
stage 0 probe scripts.

### Recipe rendering — all three stages verified

**Ran:** `rattler-build build --render-only` on each recipe, plus
`pixi publish --path packages/llvm-zig --to ./channel` far enough to see full
dependency resolution (then aborted — no compilation attempted).

**Result: all three recipes render and resolve.** Build strings:
`llvm-zig zig_547aedf_0`, `flang-zig zig_c2a7154_0`, `flang-rt-zig zig_7d4df44_0`.

Two bugs found and fixed in the process:

1. **Conditional variant values need a LIST under `then:`.** Written as
   ```yaml
   c_stdlib_version:
     - if: linux
       then: "2.17"     # ← silently ignored
   ```
   the override does not apply and you inherit rattler-build's built-in default
   (2.28) with no warning. Caught because the resolved spec read
   `sysroot_linux-64 2.28.*` despite the variant saying 2.17. Correct form is
   `then:` followed by a list item. Verified the fix by rendering with a
   temporary 2.17 variant and confirming the spec changed to
   `sysroot_linux-64 2.17.*`.

   The committed value is **2.28**, matching conda-forge's current default
   glibc floor.

2. **`channels` under `[package.build]` is deprecated** in favour of
   `backend.channels`. Note these are *not* the same thing as they look:
   `backend.channels` is only where the build-backend package is fetched from.
   The recipe's own build/host dependencies resolve from the `[workspace]`
   channel list — which is why `../../channel` belongs there, not here.

**Also confirmed:** `variants.yaml` sitting next to `recipe.yaml` is
auto-discovered by the pixi-build-rattler-build backend (the resolved spec
`zig_linux-64 0.16.*` comes from our `zig_compiler_version`, which is not a
rattler-build default).

**Caveat:** a `pixi publish`/`pixi build` run leaves a ~6.7 GB extracted source
cache under `packages/<pkg>/.pixi/bld/`. Gitignored, but budget for it.

### Stage 0 toolchain probe

**Ran:** `pixi run probe` on linux-64 (Ubuntu, kernel 6.8, `zig_linux-64 0.16.0`).

**Result: PASS.** All six checks:

| check | result |
|---|---|
| activation exports `ZIG`/`ZIG_CC`/`ZIG_CXX`/`ZIG_AR`/`ZIG_RANLIB` | ✅ |
| `zig cc` compiles + links + runs C | ✅ |
| `zig c++` compiles + links + runs C++17 incl. exceptions | ✅ |
| C++ runtime | ✅ **statically linked libc++** — `ldd` shows only libc/libm/libpthread/…, no `libstdc++.so.6`, no `libc++.so.1` |
| CMake accepts `$ZIG_CC`/`$ZIG_CXX` incl. try-compile | ✅ — identifies as `Clang 21.1.8` |
| conda sysroot detected | ✅ `…/x86_64-conda-linux-gnu/sysroot`; test binary's highest glibc ref `GLIBC_2.2.5` |

**Facts established** (these are why the architecture looks the way it does):

- zig 0.16.0 bundles **Clang 21.1.8**.
- `zig c++` links **its own libc++, statically**. Confirms
  [ADR-1](02-architecture-decisions.md): we cannot link against conda-forge's
  libstdc++-built `llvmdev`/`clangdev`/`mlir`, so we build LLVM ourselves.
- The zig activation exports `ZIG_CC`/`ZIG_CXX` but **not** `CC`/`CXX`. Every
  build script must pass them to CMake explicitly or CMake finds system gcc.
- `zig_<target>` packages are published only into same-OS-family subdirs, so
  cross-OS building is impossible. **`zig_win-arm64` exists only in the win-64
  subdir**, making win-arm64 a cross-only target.
- `pixi publish --to <dir>` writes an indexed local channel; `pixi build -o DIR`
  does not (bare `.conda`, no repodata). Stages hand off via `pixi publish`.
- `pixi-build-rattler-build` 0.4.5 is on conda-forge; the manifest schema in
  `packages/*/pixi.toml` was validated against a throwaway package that built
  successfully.
- rattler-build's `script.file: build` (no extension) resolves to
  `build.sh`/`build.bat` per platform.

**Open:** W1 (Windows C ABI), W2 (`stdlib('c')` on Windows), Q3 (tblgen install),
Q4 (static LLVM link viability). See
[09](09-risks-and-open-questions.md).

---

## Template for new entries

```markdown
## YYYY-MM-DD — <one-line summary>

**Ran:** <exact command> on <platform / machine spec>

**Result:** PASS | FAIL at <stage/step>

**Wall clock:** …   **Peak RAM:** …   **Installed size:** …

**Log excerpt:**
```
<the ~20 lines that matter>
```

**Diagnosis:** …

**Changed:** <files touched in response>

**Resolves / opens:** <R#, W#, Q# from doc 09>
```
