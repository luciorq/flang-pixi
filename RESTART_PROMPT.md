# RESTART_PROMPT — state of flang-pixi as of 2027-01-02 (read first in a new session)

Authoritative detail lives in `docs/10-status-log.md` ("Current state at a
glance" and "Next actions" at the top, then entries newest first) and the
numbered docs; this file is the map. Rewritten 2026-12-17 (decision 39a);
the 2026-12-04 version is in git history (9a70481).

## Where things stand

- **Current release, 2027-01-02: flang-rt-zig `_10` / llvm-openmp `_10`**
  (CI run 53205378621, commit 38acdc2, decision 6a) with lld-zig `_4` /
  flang-zig `_6` / flang-zig-wasm32/64 `_1` unchanged. Fixes `_9`'s macOS
  `libclang_rt.osx.a`, which recorded the build machine's SDK path in its
  debug info. linux-64 equals omega, osx-64 iota, osx-arm64 omicron.
  docs/10 2027-01-02.
- **2026-12-30: lld-zig `_4` / flang-zig `_6` /
  flang-rt-zig `_9` / llvm-openmp `_9` on six subdirs, flang-zig-wasm32/64
  `_1` on linux-64** (CI run 52624041776, commit 950c8e4, decision 1a):
  one Zig shim from zig-toolchain-core on every platform (5a) and
  compiler-rt's builtins on macOS. linux-64 equals omega, linux-aarch64 the
  omicron VM. docs/10 2026-12-30.
- **2026-12-21: flang-rt-zig `_8` / llvm-openmp `_8` published** on six
  subdirs (CI run 50710698161, commit 0b4b9c8, decision 3b): the macOS
  runtime is built with `-fno-c++-static-destructors`, because zig
  0.17.1's Mach-O linker puts `___dso_handle` in `__DATA` and a dlclosed
  R package then crashes R at exit (CRAN tweedie; docs/12 §8). Payload
  differs from `_7` only in the macOS `libflang_rt.runtime.a`.
  Byte-gated against omega. docs/10 2026-12-20.
- **2026-12-20: flang-rt-zig `_7` / llvm-openmp `_7` published** (CI run
  50554064240, commit b382554, decision 1a): `omp.h` compiles after R's
  `#define match Rf_match` (patch 0003). r-zig build 19 pins `_7`, so it
  is retained.
- **2026-12-18: flang-rt-zig `_6` / llvm-openmp `_6` published** on six
  subdirs (CI run 50186966776, commit 3b62029, decision 43a): libomp
  shares a process with another OpenMP runtime (patch 0002, macOS
  `-unexported_symbol,__Z*`). Byte-gated against omega; two-runtime tests
  pass on linux-64, win-64, win-arm64. docs/10 2026-12-18.
- **Release before it (2026-12-17): lld-zig `_3` / flang-zig `_5` /
  flang-rt-zig `_5` / llvm-openmp `_5` on all six subdirs, plus
  flang-zig-wasm32 / flang-zig-wasm64 `_0` on linux-64**, LLVM 23.1.5
  built with **upstream zig 0.17.1** (ziglang.org tarball, sha-pinned in
  each recipe's sources). Built and tested by hosted CI (`build.yml` run
  49848253776, commit 0a35a50); its linux-64 packages are byte-identical to
  an independent omega build; uploaded from gamma and downloaded back
  26/26. Alignment OK. docs/10 2026-12-17, docs/14.
- **Every release since 2026-12-13 is reproducible and byte-gated:** CI's
  build and one independent host chain of the same tree must give the same
  `.conda` bytes before anything is published. What makes that hold:
  flang's source-path backport and prefix maps (2026-12-07), a fixed
  `source_date_epoch` per release in `scripts/build-alignment.json` (set
  for the next release, not the commit time), the canonicalizer from
  the vendored zig-toolchain-core (`vendor/`, v0.6.1 since 2026-12-24)
  on every package, Linux builds under `setarch "$(uname -m)" -R` (ASLR off: zig 0.17.1's x86_64 codegen
  can depend on addresses; decision 30a) and no `.pyc` in any package
  (decision 33a). Local builds use `git archive <commit>`, never a tar of
  the working tree.
- **CI reuses llvm-zig (decision 4a, 2026-12-21):** the stage action keeps
  the canonical llvm-zig `.conda` in the actions cache, keyed on its
  recipe, pixi.lock, the action, the canonicalizer and the epoch;
  dispatch input `rebuild_llvm` builds anyway and compares. The byte gate
  is unchanged (omega builds llvm-zig itself). docs/08 "llvm-zig cache".
- **The WebAssembly compilers (decisions 28b, 29a):** `packages/flang-zig/recipe/wasm.yaml`
  builds `bin/wasm32-unknown-emscripten-flang` /
  `bin/wasm64-unknown-emscripten-flang` (driver takes the target from its
  own name; emscripten-forge's wasm patches plus a COMMON-block fix);
  compile only (`-c`). The wasm runtime (libflang-rt) and emscripten come
  from emscripten-forge. CI job `wasm` ("4 flang-zig-wasm (linux-64)")
  builds them after flang-rt.
- **Retained** (`retain` in `scripts/build-alignment.json`, 23.1.5): lld-zig
  3 / flang-zig 5 / flang-rt-zig and llvm-openmp 5, 7, 8, 9. Everything
  older is pruned (decisions 40a, 3a, and 5a of 2027-01-01).
- **llvm-openmp** is the channel's own libomp (since 23.1.5), an output of
  the flang-rt-zig recipe under conda-forge's name with `zig_*` build
  strings (docs/18 §5.4; cause: conda-forge's win-arm64 libomp breaks
  parallel regions with more than six shared variables). Built without
  host-library probes since `_4` (decision 22a). flang-rt-zig requires
  `llvm-openmp ==23.1.5 zig_*`.
- **Channel order is part of the contract:** strict channel priority
  filters dependencies by the first channel that has the name, so
  **consumers list universe before conda-forge** (`pixi workspace channel
  add --prepend https://prefix.dev/universe`). universe has **no base or
  override channel** on prefix.dev since 2026-11-12; keep it that way.
- **Every published file is libc-only at load time** (docs/18 §6.1; the
  allowlist tripwire runs at the end of every build): Linux NEEDED = glibc +
  loader (GLIBC ≤ 2.17), macOS = `libSystem.B` with `minos 11.0`, Windows =
  OS DLLs + `api-ms-win-crt-*`. Run sections declare `__glibc >=2.17` /
  `__osx >=11.0` by hand; `check-stdlib-floor.py` rejects any C++/GCC/MSVC
  runtime dependency. On macOS flang-zig no longer depends on lld-zig
  (decision 21a, from `_4`: the driver links with Apple's ld); lld-zig is
  still published on all six subdirs.
- **Build path:** standalone rattler-build only, via `scripts/rb-stage.sh`
  / `scripts/rb-stage.bat` locally and `.github/actions/stage` in CI;
  `recipe/variants.yaml` is the single source of floors (glibc 2.17,
  macOS 11.0) and of `zig_source` (`upstream` = release build; `conda` =
  conda-forge's `compiler('zig')`, a once-per-wave check). CI
  (`.github/workflows/build.yml`, workflow_dispatch) builds all six subdirs
  on ubuntu-26.04 / ubuntu-26.04-arm / macos-26 / macos-26-intel /
  windows-2025, win-arm64 cross from win-64 with smoke on windows-11-arm
  (decision 26). Tools: **pixi 0.87.0** (CI and `~/.pixi/bin/pixi`
  locally), **rattler-build 0.81.0** (pixi.lock), `prefix-dev/setup-pixi`
  **v0.11.3**. `.github/workflows/test.yml` validates what is on universe
  on six runners (last green 2027-01-02, run 53249479384, the `_10` set).
- **Fix core, not workarounds (decision 45a, 2026-12-19, all three
  repos):** a problem traced to zig-toolchain-core is fixed in core (PR,
  signed tag, re-vendor as a tree-hash-checked byte copy), never in our
  wrappers, scripts or recipes. Next llvm-zig-rebuilding release takes
  the newest core tag then (v0.5.1 or later); one `zig-shim.zig`,
  compiled at build time with the vendored core on every platform, is the
  shim (no more unix bash shims) and takes its query/link classification
  and query target from core (`ztc.query_words`) (46a, 5a; docs/10 entry
  2026-12-25).
- **One build number per package on all six subdirs** (docs/13 rule since
  2026-10-07); the wasm packages exist on linux-64 only.
  `scripts/check-build-alignment.py` checks universe against
  `scripts/build-alignment.json` for the four six-subdir packages;
  `prune-universe.py` covers the same four and never touches retained
  builds or the wasm packages.
- **Consumer (r-zig-pixi):** uses flang-zig on all six subdirs; its
  published builds 18 / 19 / 20 pin flang-zig `_5` and flang-rt-zig `_5` /
  `_7` / `_8`; build 21 locks the release-9 set (not published yet,
  2027-01-01). We own only
  `§6` and `§7` of its `.github/devdocs/consolidation/FLANG_PIXI_HANDOFF.md`;
  never edit other files there unasked. libs-zig-pixi is the other peer
  session (zig standardization decisions M-1..M-20, 2026-12-11).

## Long-term vision: a static R channel (recorded 2026-10-06, docs/18)

A conda channel distributing a portable R and R packages whose compiled
code is statically linked: packages stay `.so`/`.dylib`/`.dll` (R dlopens
them) but carry their third-party libraries inside with hidden visibility,
and depend at run time only on R, libc, and a small set of single-instance
runtimes shipped with R (libomp, BLAS/LAPACK, libR, Tcl/Tk; JVM/Python/MPI
where used). Built with conda-forge tools, distributable without conda-forge
run-time dependencies — the CRAN macOS/Windows binary model extended to
Linux, zig as the toolchain, flang-pixi as the compiler layer. Design
points, costs (own static library tree, rebuild-on-CVE, LGPL relinking,
X11/fontconfig/Cairo stay system-dynamic, `ignore_run_exports` + hand-written
run sections) and sequencing (portable R with the runtimes → static library
tree → packages) are in docs/18 §2. flang-pixi's packages already meet the
run-time contract; docs/18 §5 (libomp) is done as of 23.1.5 (§5.4) and
§6.6 (allowlist tripwire) runs in every build; handoff §7 is r-zig-pixi's.

## Standalone Fortran toolchain (r-zig-pixi proposal, measured 2026-10-06, docs/19)

The minimal conda-free compile set = `flang-23` (+link) + the intrinsic/OpenMP
`.mod` files + `libflang_rt.runtime.a` (+ a one-line cfg on macOS only): 24
files on unix, 40 on Windows, 30.5–43.9 MB as zstd; compiles with nothing
else on PATH and zig links it on all three platforms (no lld-zig, sysroot,
SDK or CRT snapshot). The flang *driver* link needs lld + sysroot (Linux),
`SDKROOT` (macOS), lld + the CRT snapshot (Windows). Recommendation: no
second artifact; `scripts/carve-fortran-standalone.py` carves it from the
published `.conda` (tested on all six subdirs). `flang-compile.cfg.in`
ships as `bin/flang-compile.cfg` from flang-zig build 6. Upstream-zig
switch = principle decision, estimated in docs/19 §6 (identical code, fewer
NEEDED, no conda-forge wait). The `llvm-openmp` requirement it asked for
is in flang-rt-zig on every subdir since 23.1.5 (`==23.1.5 zig_*` from
build 1).

## Decisions in force, and why

1. Never publish llvm-zig; never publish 22.x (prefix.dev storage).
2. Standalone rattler-build only: pixi-build derives `c_stdlib_version`
   from the build machine and ignores `variants.yaml` (shipped `__glibc
   >=2.28` once). Tripwire `scripts/check-stdlib-floor.py` in rb-stage.
3. *(Superseded 2026-12-07: hosted CI builds every subdir, `build.yml`; our hosts give the independent byte check, decision 17.)* Builds on our hosts, tests on hosted runners (osx-arm64 runners too
   small for stage 1; 6 h cap). Staging via GitHub pre-releases possible
   (`scripts/stage-release.sh`, `test.yml` `release:<tag>` + promote).
4. OpenMP: **since 23.1.5 (decision 2026-11-11, docs/18 §5.4) the channel
   builds libomp** — `llvm-openmp` `zig_*`, an output of the flang-rt-zig
   recipe; `omp_lib.mod` / `omp_lib.h` come from openmp's own runtimes
   build; flang-rt-zig requires `llvm-openmp ==23.1.5 zig_*` (build 1);
   consumers list universe first; the channel follows conda-forge's libomp
   majors. History below (superseded). Until 23.1.1: never build libomp;
   conda-forge `llvm-openmp` was the single
   runtime; flang-rt-zig shipped `omp_lib.mod` (+ `libomp.dll.a`, empty
   `libatomic.a` on Windows). **Under review, unchanged (2026-10-06):**
   docs/18 §5 assesses a channel-owned `llvm-openmp-zig` drop-in (same
   names/soname/exports/symbol versions, `run_constraints: llvm-openmp
   <0.0a0`, scheduled with the 0.17 wave, r-zig-pixi switches in the same
   wave) and lists eight checks to do first; measured: conda-forge's libomp
   is libc-only on Linux/macOS (GLIBC 2.17, libSystem) and MSVC-built on
   Windows (`VCRUNTIME140`, `vc14_runtime`/`ucrt`); r-zig-pixi's lock pulls
   `llvm-openmp` through flang-rt-zig, its own `23.*` pin, and on macOS the
   `openmp_*` openblas builds + `_openmp_mutex *_kmp_llvm` (by name). The
   decision flips only when the user confirms (it did, 2026-11-11).
5. win-arm64: cross-only from win-64 (no native zig on 0.16);
   `libcompat_arm64.a` = wcstold shim + `__C_specific_handler` import
   redirect to `api-ms-win-crt-private` (zig 0.16's arm64 kernel32 import
   lib leaks an x64-only export → `0xC0000139`). Both retired with zig 0.17
   (2026-10-11; win-arm64 green without them). Still cross-only on 0.17:
   the zig-probe env has no win-arm64 platform (pixi.toml).
6. **Static libc++ everywhere (2026-09-30):** conda-forge's zig prefers a
   shared libc++ when one is in the env (no opt-out); every unix `build.sh`
   sets `ZIG_LIB_DIR` to a symlink mirror of `$BUILD_PREFIX/lib/zig` so the
   probe misses; `libcxx` removed from all recipes.
7. **flang-rt build 9 (2026-10-01): static-only, hidden visibility** — the
   shared runtime beside the archive made `-l` pick the dylib and made
   Apple's `ld` fail to link the archive through the flang driver
   (zig-built dylibs export `___dso_handle`); hidden visibility stops every
   Fortran `.so` re-exporting ~1,100 runtime symbols. Windows unchanged.
   This is the template for every package under the static-channel vision.
8. macOS floor through the conda wrapper: only a zig-form triple
   (`aarch64-macos.11.0-none`) carries the version; flang-rt's build.sh
   rewrites CMake's conda triple on the way to the wrapper (docs/16 D4).
9. *(Superseded by 16: upstream zig 0.17.1 since 2026-12-07.)* zig 0.17: landed on conda-forge's main label 2026-10-10 and adopted the
   same day (user decision 2026-10-10: conda-forge zig, the build scripts
   keep every workaround either zig source needs; docs/10 2026-10-10/11).
   History: **wait for a main-label conda-forge
   package** (the `dev` branch publishes snapshots under
   `conda-forge/label/zig_dev` only, same version string), then one
   chain-wide wave on all six subdirs. docs/17 has the full impact
   assessment; LLVM 22.1.8, mingw-w64 15, macOS default floor 15.0,
   shared-libc++ patch still present (mirror still works), aarch64 shims
   retire, native win-arm64 zig becomes possible.
10. No upstream filing (drafts in docs/12; no drafts for Zig's tracker either:
    facts and a repro only, a person writes reports); workarounds
    self-contained; the user commits and pushes; I never commit.
11. **One build number per package per release (2026-10-06, docs/13), first applied 2026-10-07:**
    from the next release on every published package is rebuilt on all six
    subdirs at one number, so a release is identifiable by its build number
    alone; per-subdir rebuilds between releases are hotfixes declared in
    docs/14 and `scripts/build-alignment.json`. The 0.17 wave is the first
    such release was pulled forward: **lld-zig 5, flang-zig 6, flang-rt-zig
    10, llvm-zig 4 are the zig 0.16 release built 2026-10-07** (r-zig-pixi's
    final 0.16 set); the 0.17 wave (or the upstream-zig switch, docs/19 §6)
    takes **lld 6 / flang 7 / flang-rt 11 / llvm-zig 5**
    (`build-alignment.json` `next_release`). (2026-11-12: applied —
    0.17 wave = 6/7/11; LLVM 23.1.5 reset the numbers: 0/0/1/1, llvm-zig 0.) No zig run constraint on any
    package: it cannot act on published builds and run metadata stays
    minimal; consumers pin build numbers and add upper bounds when 0.17
    packages appear.
12. **Load-time dependency allowlist tripwire (patch written 2026-10-06,
    in every build since 2026-10-07):** the end-of-build check is now
    positive — Linux: glibc's `libc/libm/libdl/libpthread/librt/libresolv/
    libutil` + loader; macOS: `libSystem.B` only (+ `minos <= floor`);
    Windows: `KERNEL32/ntdll/ADVAPI32/SHELL32/ole32/VERSION` +
    `api-ms-win-crt-*` (`check-imports.ps1` in each recipe dir, via
    `llvm-objdump --private-headers`). flang-rt's Windows build asserts "no
    PE image" for flang-rt itself and, since 23.1.5, runs the allowlist on
    its own `libomp.dll`. The
    same predicates ran over the 18 extracted published packages: zero
    violations (`scripts/check-load-deps.sh`).
14. **Consumer contract (2026-10-07):** build strings end in `_<N>`;
    release builds a published consumer pins (`retain` in
    `build-alignment.json`, keyed by version since 23.1.5; now only 23.1.5
    lld 0 / flang 0 / flang-rt 1 / llvm-openmp 1 then; the current list is
    under "Where things stand") are never pruned;
    flang-zig pins its lld-zig by build string from build 7 (`lld_build`
    recipe context, bump with each release; now `lld_build` 3). r-zig-pixi's `atexit`
    auto-export report: reproduced on upstream 0.16.0 and 0.17.0, parked as
    docs/12 #7, not filed (rule 10).
13. **Dependency trims evaluated, recipes unchanged (docs/18 §6.2–§6.5):**
    llvm-zig's optional libraries are all OFF (`LLVMConfig.cmake`: ZLIB 0,
    ZSTD OFF, LIBXML2 OFF, LIBEDIT 0, FFI OFF; TERMINFO no longer exists in
    LLVM ≥ 19). `stdlib('c')` → hand-declared `__glibc >=2.17,<3.0.a0` /
    `__osx >=11.0`: feasible (the sysroot changes nothing, docs/16 D6) and
    it fixes the linux-aarch64 gap; recommendation = declare the virtual
    floors by hand in `run:` in the 0.17 wave, make `check-stdlib-floor.py`
    fail on a missing floor, drop `stdlib('c')` only together with an
    explicit `MACOSX_DEPLOYMENT_TARGET` export in the three build.sh that
    rely on the wrapper's fold. `compiler('zig')` → `zig_impl_*` directly:
    no measured binary difference (the wrapper adds `-mcpu=baseline`, which
    we want, and an inert `-isysroot`); keep `compiler('zig')` through the
    wave. `python` is build-only (LLVM's build system; `pe-exports.py` until
    23.1.1, no recipe calls it since 23.1.5).
15. **Channel order (2026-11-12):** universe before conda-forge for every
    consumer, and universe keeps no base or override channel on prefix.dev.
    Strict priority filters a dependency (flang-rt-zig's `llvm-openmp
    zig_*`) by the first channel that has the name; a base relation ranks
    the base above universe. docs/10 2026-11-12, docs/18 §5.4.

16. **Upstream zig (P38, 2026-12-06; published from 2026-12-07):** the
    release build uses the ziglang.org 0.17.1 archive pinned by sha256 in
    each recipe, with own compiler shims (`zig-shim.zig` in each recipe) and an explicit
    per-build `ZIG_GLOBAL_CACHE_DIR` (a fresh cache per build on purpose: a
    shared cache once caused the win CRT bug, fix/win-crt-private-cache).
    Supersedes decision 9's conda-forge zig and decision 13's "keep
    `compiler('zig')`"; the conda path stays as a once-per-wave check.
17. **Byte gate for every release (2026-12-13):** publish only builds whose
    bytes CI and an independent host agree on. For the 2026-12-17 release
    the gate was linux-64 only (decision 34c); a runner or tool change gets
    a full six-subdir comparison against the previous run (decision 27a).
18. **LLVM stays 23.1.5 until the next zig bump (25a).** Reproducibility
    knobs added in December: ASLR off on Linux (30a; zig-toolchain-core
    v0.3.3's `address_space` is option 30b, not taken), no `.pyc` (33a).
19. **WebAssembly compilers as separate packages (28b, 29a)**, linux-64
    host only; never folded into flang-zig (patch ef-0003 makes the
    compiler use wasm type sizes for every target).
20. **Userspace tools only (37b, 2026-12-16):** build and check scripts use
    tools from environments whose provenance we control (`pixi run`,
    `pixi exec`); pixi is always the user-installed `~/.pixi/bin/pixi`,
    never a system copy (omega's `/usr/local/bin/pixi` 0.84.2 stays, unused).

## Working tree

main is at e1bfe0d (2026-12-30), pushed. The user commits, merges and pushes (a hook blocks
git commit/tag/push for me); I hand over `git add` / `git commit` blocks
with conventional types only. Decisions go to the user as numbered,
lettered options, recommended first. Nothing is published without the
user's word; llvm-zig never.

## What remains (in order)

The live list is docs/10 "Next actions"; in short:

1. *(done 2027-01-01: 54 files no published consumer pinned are pruned,
   decision 5a)*
2. *(done: origin has only `main`, 2026-12-24)*
3. Next zig bump → next LLVM, one byte-gated wave on six subdirs (25a);
   decide `setarch -R` vs `address_space` (30a/30b) for it.
4. *(done 2026-12-17: `test.yml` green on the `_5` set, run 50106334726)*
5. *(done 2026-12-25: CRAN flang 23.1.1 parity on omicron, docs/10;
   macOS compiler-rt builtins in flang-rt-zig 9)*
6. *(done 2026-12-24: duplicate doc deleted, `stage-release.sh` hosts
   from `STAGE_OSX_SRC` / `STAGE_WIN_SRC`)*
7. *(done 2027-01-02: flang-rt-zig 10 / llvm-openmp 10 published, decision
   6a)* Merge PR 6.

## Hosts and credentials

- **gamma** = this machine. No heavy work on gamma or kappa (user,
  2026-12-08). Anything big on gamma lives under
  `/data/gamma/luciorq/workspaces/temp/` (caches, TMPDIR, outputs); `/` is
  nearly full. Release checks: `.../flang-pixi-repro/`.
- **omega**: first choice for linux-64 host chains (`~/rz/flang-wasm` was
  the last one, 38c9ef8). Don't touch r-zig's dirs there.
- **omicron** (macOS): work only under `~/rz/...` and `~/vms/linux-arm`
  (LuLu allows only `~/.pixi/*` and `~/rz/*`); queue on the heavy lock
  `~/rz/heavy.lock`; no network retry loops (each blocked try raises an
  alert). The linux-arm VM (Ubuntu 26.04 arm64, port 2224, own lock) is
  ours; r-zig may use it on the agreed terms. `~/.lima/default` is the
  user's own.
- **delta**: win2025 VM (`ssh -J delta -p 2222 runneradmin@…`), r-zig's
  image; lock, reset/start/stop/reset; never modify its golden.
- **ssh**: `SSH_AUTH_SOCK=/run/user/1000/fp.sock`, always
  `-o BatchMode=yes`, never `-A`.
- **Shared hosts**: announce heavy work to the r-zig-pixi and
  libs-zig-pixi sessions and send "released" afterwards.
- **prefix.dev**: key with upload and delete scope in
  `~/.rattler/credentials.json` on gamma and as repo secret
  `PREFIX_API_KEY`. Check it with the `publish-preflight` skill
  (GraphQL `viewer`; judge the body, not the HTTP status).

## Commands to verify the work

```bash
# channel state vs scripts/build-alignment.json (live GraphQL, not the CDN repodata)
pixi exec -s python python -I scripts/check-build-alignment.py   # "build alignment OK" (release 4/6/9/9)
pixi exec -s python python -I scripts/prune-universe.py          # dry run; "delete (0)" = clean
# native validation of what is published, six runners
gh workflow run test.yml && gh run list --workflow=test.yml --limit 1
# a full CI build (no upload unless publish=true)
gh workflow run build.yml && gh run list --workflow=build.yml --limit 1
# local build of one stage from a commit (Linux runs under setarch -R by itself)
git archive <commit> | tar -x -C <scratch> && cd <scratch> && pixi run build-<stage>
# byte check: whole-file sha256 of each .conda; per-file diff of differing ones
sha256sum <dir>/*.conda
# floors/deps from a package's metadata
pixi exec --spec "python>=3.14" --spec pyyaml python scripts/check-stdlib-floor.py packages/flang-rt-zig/recipe/variants.yaml <file>.conda
# load-time dependency allowlist (docs/18 §6.6) on an extracted package / installed prefix
bash scripts/check-load-deps.sh <dir>
# standalone Fortran set (docs/19): carve, compile with nothing else on PATH, link with zig
pixi exec --spec "python>=3.14" python scripts/carve-fortran-standalone.py --out <dir> <flang-zig>.conda <flang-rt-zig>.conda
```
