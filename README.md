# flang-pixi

Build **LLVM Flang** for Linux, macOS and Windows with **`zig cc` /
`zig c++`** as the C/C++ compiler, packaged as conda packages with
standalone **rattler-build**, driven by **Pixi** tasks. Release builds use
the upstream zig 0.17.1 archive from ziglang.org, sha-pinned in each
recipe; conda-forge's `compiler('zig')` is kept as a check path
(`--variant zig_source=conda`).

**Why:** [`r-zig-pixi`](../r-zig-pixi) builds R from source with `zig cc` /
`zig c++`. Zig has no Fortran frontend, so R's Fortran (LAPACK, BLAS, CRAN
packages) needs a separate compiler. conda-forge ships flang only for linux-64
and win-64 — and its win-64 build targets the **MSVC** ABI, which R cannot use.
Before this project r-zig-pixi fell back to **gfortran on macOS, linux-aarch64
and Windows**, including an `-O1` cap on osx-arm64 to dodge a gfortran
miscompile that returns silently wrong LAPACK results. Since 2026-10-03 it
uses this project's flang on every platform it builds — see
[`docs/11-r-zig-integration.md`](docs/11-r-zig-integration.md).

> **Status (2026-12-30): LLVM 23.1.5 on all six subdirs** (linux-64,
> linux-aarch64, osx-64, osx-arm64, win-64, win-arm64). On prefix.dev
> [`universe`](https://prefix.dev/channels/universe): `lld-zig` build 4,
> `flang-zig` build 6, `flang-rt-zig` build 9 and `llvm-openmp` build 9
> (`zig_*` build strings), plus the WebAssembly compilers
> `flang-zig-wasm32` / `flang-zig-wasm64` build 1 on linux-64 (all
> published 2026-12-30). Older builds that published consumers pin stay on the
> channel (`retain` in `scripts/build-alignment.json`).
>
> - **Reproducible:** every release since 2026-12-13 is byte-gated. CI's
>   linux-64 build and an independent host build of the same commit must
>   produce identical `.conda` files before anything is uploaded. Known
>   exception: the macOS `flang-rt-zig` build 9 records the build
>   machine's SDK path in `libclang_rt.osx.a`'s debug info (code
>   identical; fixed in build 10, not published yet).
> - **libc-only at load time:** every binary links zig's **static**
>   libc++. Build-time tripwires reject shared C++ runtimes, glibc above
>   2.17, and macOS floors above 11.0.
> - **Tested:** `test.yml` checks what is on universe on six native GitHub
>   runners (last green 2026-12-30 on the build-9 set, run 52747139684).
>
> **libomp coexists:** since build 6 the channel's libomp shares a
> process with another OpenMP runtime (MKL's, conda-forge's) instead of
> aborting with "OMP Error #15"; `KMP_DUPLICATE_LIB_OK` is not needed.
>
> **R packages:** since build 7 `omp.h` compiles after R's `Rinternals.h`
> (which defines `match` as a macro). Since build 8 a Fortran R package
> on macOS can be unloaded (`dyn.unload`) without crashing R at exit:
> the macOS runtime has no C++ static destructors, which zig's Mach-O
> linker would leave registered after `dlclose` (docs/12 §8). Since build 9
> `flang` links complex division on macOS: the package ships
> compiler-rt's builtins there.
>
> [`docs/10-status-log.md`](docs/10-status-log.md) is the authoritative
> record; [`RESTART_PROMPT.md`](RESTART_PROMPT.md) is the map.

## Using the packages

flang-rt-zig requires `llvm-openmp ==23.1.5 zig_*`, a name conda-forge also
publishes. Under strict channel priority (pixi's default) a dependency comes
from the first channel that has the name, so **list universe before
conda-forge**; with conda-forge first, flang-rt-zig is unsolvable.

```bash
pixi workspace channel add --prepend https://prefix.dev/universe
pixi add flang-zig flang-rt-zig    # lld-zig and llvm-openmp come as dependencies
```

Every conda-forge package in that environment that depends on
`llvm-openmp` then shares the channel's libomp. To pin a release, pin the
build string, for example `flang-zig ==23.1.5 zig_*_5` and
`flang-rt-zig ==23.1.5 zig_*_8`; flang-zig pins its lld-zig by build
string itself. On macOS flang-zig links with Apple's `ld` and does not
depend on lld-zig. docs/14 lists the published files.

The WebAssembly compilers (`bin/wasm32-unknown-emscripten-flang`,
`bin/wasm64-unknown-emscripten-flang`, linux-64 only) compile Fortran to
wasm objects (`-c`). The wasm runtime and emscripten come from
emscripten-forge:

```bash
pixi add flang-zig-wasm32        # or flang-zig-wasm64
```

## Quick start

```bash
pixi run probe        # stage 0 — verify the zig toolchain. ~10 s. Do not skip.
pixi run build-all    # stages 1-3 (llvm-zig, lld-zig, flang-zig, flang-rt-zig). Hours.
pixi run smoke        # compile and run tests/*.f90 with the result
pixi run abi-probe    # do `zig cc` and our flang agree on calling conventions?
```

Tools come from `pixi.lock`: rattler-build 0.81.0 (standalone, through
`scripts/rb-stage.sh` / `.bat`, not `pixi publish`), with pixi 0.87.0 (the
version CI pins; use the user-installed `~/.pixi/bin/pixi`). On a win-64
host use the `-winarm` task variants to cross-build win-arm64 after
`build-all`. The wasm compilers build from
`packages/flang-zig/recipe/wasm.yaml` after stage 3 (CI job
`4 flang-zig-wasm`).

For a build you mean to compare bytes with, build from
`git archive <commit>`, never from the working tree. The
`source_date_epoch` of each release is fixed in
`scripts/build-alignment.json`.

`abi-probe` is the gate before wiring the compiler into r-zig-pixi: it links a
`zig cc`-compiled C caller against flang-compiled Fortran and checks
`complex*16` returns, hidden `CHARACTER` lengths and by-reference arrays — the
conventions whose mismatch produces silently wrong numbers rather than a crash.

## How it works

```
                         llvm-project 23.1.5
                                  │
   ┌──────────────┬───────────────┼─────────────────────┐
   │              │               │                     │
 stage 1       stage 1.5        stage 2              stage 3
 -S llvm       -S lld           -S flang             -S runtimes
 clang;mlir                     out-of-tree          flang-rt;openmp
   │              │               │                     │
   ▼              ▼               ▼                     ▼
 llvm-zig ─host─► lld-zig ─run─► flang-zig ─build─► flang-rt-zig + llvm-openmp
 (build-only)                    (the Fortran compiler)
     │
     └────── stage 4 (linux-64) ──► flang-zig-wasm32 / flang-zig-wasm64
```

Four recipes, built in order, handed between stages through a local conda
channel at `./channel`. llvm-zig is a build-time input only and is never
published. The consumer set is lld-zig, flang-zig, flang-rt-zig,
llvm-openmp and the two wasm compilers. Every package goes through
core's `canonicalize-conda.py` (vendored), and Linux builds run with
ASLR off (`setarch -R`), so the same commit gives the same bytes.

**Why we build LLVM ourselves instead of using conda-forge's `llvmdev`:**
`zig c++` statically links its own bundled libc++ and strips any `-stdlib=` flag,
so a zig-built flang cannot link against conda-forge's libstdc++-built LLVM. That
one fact drives the whole design — see
[`docs/02-architecture-decisions.md`](docs/02-architecture-decisions.md), which
includes the experiment that establishes it.

## Platform matrix

Ordered by value to r-zig-pixi, not by ease. The last column is what
r-zig-pixi used before this project; today it uses flang-zig on all six
subdirs.

| target | release build (`build.yml`) | mode | r-zig-pixi before flang-pixi |
|---|---|---|---|
| linux-64 | ubuntu-26.04 | native | conda-forge `flang`, the **parity harness** while the others were brought up |
| **osx-arm64** | macos-26 | native | `gfortran`, **`-O1` cap** for a miscompile ← highest value |
| **osx-64** | macos-26-intel | native | `gfortran` |
| **win-64** | windows-2025 | native | MinGW `gfortran`; needs a **MinGW-ABI** flang |
| linux-aarch64 | ubuntu-26.04-arm | native (cross from linux-64 also works) | `gfortran` |
| **win-arm64** | windows-2025, smoke on windows-11-arm | **cross from win-64** | n/a |

win-arm64 is cross-built because the conda-forge `zig_win-arm64` toolchain
ships only in the win-64 subdir, and the release pipeline keeps that path.
Details in [`docs/05-platform-matrix.md`](docs/05-platform-matrix.md) and
[`docs/08-ci.md`](docs/08-ci.md).

On Windows the build deliberately targets **MinGW-w64/UCRT**
(`x86_64-w64-windows-gnu`), not the `x86_64-windows-msvc` that `zig_win-64`
defaults to, because R's gnuwin32 build and `zig cc`'s `-windows-gnu` target are
both MinGW. Zig ships `libucrt.a` and `libwinpthread.a` to make this work.

## Documentation

Start at [`docs/README.md`](docs/README.md). The documents that matter most:

- [02 — Architecture decisions](docs/02-architecture-decisions.md) — why this is
  shaped the way it is
- [03 — Zig toolchain reference](docs/03-zig-toolchain-reference.md) — how the
  conda-forge zig packages actually behave
- [09 — Risks and open questions](docs/09-risks-and-open-questions.md) — what is
  expected to break, and what is still unresolved
- [10 — Status log](docs/10-status-log.md) — what has been run
- [11 — r-zig-pixi integration](docs/11-r-zig-integration.md) — **who this is
  for, the interface they consume, and the priority order**
- [13 — zig-feedstock coupling](docs/13-zig-feedstock-coupling.md) — the glibc
  floor and the one-build-number-per-release rule
- [14 — Publishing runbook](docs/14-publishing-runbook.md) — the published files,
  the byte gate and the upload / prune commands
- [18 — Static R channel vision](docs/18-static-r-channel-vision.md) — the
  libc-only load-time rule and why llvm-openmp uses conda-forge's name

## Layout

```
pixi.toml              workspace root: dev tools + task graph
packages/              four recipes (llvm-zig, lld-zig, flang-zig with wasm.yaml for
                       the wasm compilers, flang-rt-zig with its llvm-openmp output),
                       each with recipe/ and build scripts
scripts/               stage 0 probes, rb-stage build driver, smoke/ABI/OpenMP tests,
                       canonicalizer, load-time and stdlib-floor checks,
                       publishing helpers (build-alignment.json, prune, alignment check)
tests/                 Fortran programs the smoke test compiles and runs
docs/                  design, reference and status
.github/workflows/     build.yml (six-subdir release build + wasm, manual publish)
                       and test.yml (validates universe on six native runners)
RESTART_PROMPT.md      current state and decisions, read first in a new session
```

## Shared code: zig-toolchain-core

flang-pixi, r-zig-pixi and libs-zig-pixi share their zig toolchain rules
through zig-toolchain-core. flang-pixi vendors core v0.6.1's whole tree
under `vendor/zig-toolchain-core/` (tag and tree hash in
`vendor/zig-toolchain-core.txt`; docs/10, entries 2026-12-21 and 2026-12-24). The build
uses its package canonicalizer (`tools/canonicalize-conda/`) and its
Mach-O relocatability check (`tools/check-macho-relocatable/`). The rules:

- The vendored tree is a byte copy of a signed core tag. CI's `vendor`
  job (`scripts/check-vendor.sh`) recomputes its tree hash with the tag's
  `tools/tree-hash.zig` and fails on any difference from the record.
- A new core version is taken only in the release after the current one,
  and that release must pass the byte gate like any other.
- A problem that traces to core is fixed in core (PR, tag, re-vendor),
  never worked around in this repository's recipes, wrappers or scripts
  (decision 45a, 2026-12-19).

Core is vendored (v0.6.0 on 2026-12-21, v0.6.1 on 2026-12-24). The
compiler shim is one Zig program on every platform, `zig-shim.zig`
(decision 5a), compiled from source at build time with the vendored core
(recipe source `zig-toolchain-core/src`, module `ztc`) and copied as
zig-cc, zig-c++, zig-ar, zig-ranlib, zig-libtool (and zig-rc on
Windows); no shim binary ships. It takes the query classification from
core: a query-only call (`-v`, `-###`, `-dumpmachine`, `-print-*`, no
input) gets no link flags and, for the shim's own target, no glibc floor
(decisions 46a, 5a; docs/10 entry 2026-12-25).

## Relationship to conda-forge

These packages are deliberately **not** interchangeable with conda-forge's
`llvmdev` / `clangdev` / `mlir` / `flang`. The `-zig` package-name suffix and the
`zig_` build-string prefix are guard rails: co-installing them as substitutes
would produce C++ ABI mismatches. This is a parallel, self-contained toolchain.

One exception, by decision (2026-11-11): the OpenMP runtime is published
under conda-forge's name, `llvm-openmp`, with `zig_*` build strings, so
conda-forge packages that depend on `llvm-openmp` (fftw, openblas'
`openmp_*` builds, ...) share the same libomp in one environment. It is
ABI-compatible with conda-forge's and is chosen by channel order (universe
first). Background: docs/18 §5.4.

The recipes borrow their structure from `conda-forge/flang-feedstock` and
`conda-forge/flang-rt-feedstock`, which are the closest thing to a reference
build of standalone flang.

## Licence

The build scripts and documentation in this repository: see `LICENSE.txt`.
LLVM, Flang and MLIR are Apache-2.0 WITH LLVM-exception. Zig is MIT.
