# 14 — Publishing runbook: universe channel on prefix.dev

Decisions made (2026-09-05, user): publish to the existing **`universe`**
channel on prefix.dev (the same one r-zig-pixi publishes R packages to),
**consumer set only** — `lld-zig` + `flang-zig` + `flang-rt-zig` per
platform (~0.1–0.7 GB each), plus `llvm-openmp` (`zig_*` builds) since
23.1.5 (docs/18 §5.4). `llvm-zig` stays in the local file:// channels;
it is a build-time-only input needed to rebuild flang itself, not to use it.

## Status: flang-rt-zig 10 / llvm-openmp 10 of 23.1.5 — PUBLISHED 2027-01-02 (six subdirs; lld-zig 4 / flang-zig 6 / wasm 1 unchanged)

From CI run 53205378621 (commit 38acdc2), 12 files; byte-identical to
omega (linux-64), iota (osx-64) and omicron (osx-arm64). Same build hashes
as release 9 below. Hashes: docs/10 entry 2027-01-02.

## Status: release 9 of 23.1.5 — PUBLISHED 2026-12-30 (lld-zig 4 / flang-zig 6 / flang-rt-zig 9 / llvm-openmp 9 on all six subdirs; flang-zig-wasm32 / flang-zig-wasm64 1 on linux-64)

From CI run 52624041776 (commit 950c8e4), 26 files; linux-64 is
byte-identical to omega's build and linux-aarch64 to the omicron VM's.
Procedure, hashes and gate scope: docs/10 entry 2026-12-30. The releases
between this one and 2026-12-17 rebuilt flang-rt-zig / llvm-openmp only:
6 (2026-12-18, pruned 2026-12-30), 7 (2026-12-20), 8 (2026-12-21).

| package 23.1.5 (upstream zig 0.17.1) | build | linux-64 | linux-aarch64 | osx-arm64 | osx-64 | win-64 | win-arm64 |
|---|---|---|---|---|---|---|---|
| lld-zig, flang-zig, flang-rt-zig, llvm-openmp | 4 / 6 / 9 / 9 | `zig_89e26e6` | `zig_9514942` | `zig_305a1c2` | `zig_b1f408d` | `zig_2c0d875` | `zig_6573887` |
| flang-zig-wasm32, flang-zig-wasm64 | 1 / 1 | `zig_89e26e6` | — | — | — | — | — |

Retained (`retain` in `scripts/build-alignment.json`, 23.1.5): lld-zig 3 / flang-zig 5 / flang-rt-zig and llvm-openmp 5, 7, 8, 9 (the rest pruned 2027-01-01, decision 5a).

**Byte gate on macOS:** compare both osx packages with independent macOS
builds too (iota for osx-64, omicron for osx-arm64), before the CI run.
The linux gates cannot see a macOS-only path leak (flang-rt-zig 9 went out
with one), and osx-64 cannot show an arm64-only source file (docs/10
2027-01-01).

**Deleting a published build:** `prune-universe.py` (dry run, then
`--apply` on the user's word). The files answer 404 at once; repodata
follows within about 40 minutes. Then delta's local channel: add the files
to `channel-tools/exclude.tsv` and run `rz-push.sh sync` (`rz-push.sh rm`
takes local builds only).

## Status: release 23.1.5 with the WebAssembly compilers — PUBLISHED 2026-12-17 (lld-zig 3 / flang-zig 5 / flang-rt-zig 5 / llvm-openmp 5 on all six subdirs; flang-zig-wasm32 / flang-zig-wasm64 0 on linux-64)

From CI run 49848253776 (commit 0a35a50); its linux-64 packages are
byte-identical to omega's independent build (gate scope linux-64 only,
decision 34c). 26 files uploaded from gamma out of the run's `channel-*`
artifacts, then downloaded back from universe: 26/26 sha256 match;
`check-build-alignment.py` OK. Procedure and hashes: docs/10 entry
2026-12-17 (decision 38a). The 2026-12-16 release before it (flang-zig 4 /
flang-rt-zig 4 / llvm-openmp 4 with lld-zig 2; CI run 49560880108, 18
files) went out the same way (docs/10 entry 2026-12-16, decision 32a).

The `_4` set was pruned 2026-12-17 (18 files, decision 40a).

| package 23.1.5 (upstream zig 0.17.1) | build | linux-64 | linux-aarch64 | osx-arm64 | osx-64 | win-64 | win-arm64 |
|---|---|---|---|---|---|---|---|
| lld-zig, flang-zig, flang-rt-zig, llvm-openmp | 3 / 5 / 5 / 5 | `zig_89e26e6` | `zig_9514942` | `zig_305a1c2` | `zig_b1f408d` | `zig_2c0d875` | `zig_6573887` |
| flang-zig-wasm32, flang-zig-wasm64 | 0 / 0 | `zig_89e26e6` | — | — | — | — | — |

How a release goes out now: `build.yml` (workflow_dispatch) builds and
tests all six subdirs; one independent host chain of the same tree
(`git archive`, same `source_date_epoch`) must give the same bytes; then
the consumer set (never llvm-zig) is uploaded with
`rattler-build -v upload prefix --channel universe --skip-existing`
(`build.yml`'s `publish` input does the same with the repo secret) and
verified by downloading every file back. universe's repodata is CDN-cached
(`max-age` 1800): a file missing from repodata right after the upload
proves nothing.

## Status: reproducible release 23.1.5 — PUBLISHED 2026-12-13 (lld-zig 2 / flang-zig 3 / flang-rt-zig 3 / llvm-openmp 3 on all six subdirs)

From CI run 48957478115 (commit 4302f08), byte-identical to independent
host builds; procedure and checks in docs/10 entry 2026-12-13. Retained (since
2026-12-14, decision 19a): only what r-zig 15–17 pin, lld 0 / flang 0, 1 /
flang-rt 1 / llvm-openmp 1; the 2026-12-07 set was pruned (keep 24 /
retained 30 / delete 24, docs/10 entry 2026-12-14).

| package 23.1.5 (upstream zig 0.17.1) | build | linux-64 | linux-aarch64 | osx-arm64 | osx-64 | win-64 | win-arm64 |
|---|---|---|---|---|---|---|---|
| lld-zig, flang-zig, flang-rt-zig, llvm-openmp | 2 / 3 / 3 / 3 | `zig_89e26e6` | `zig_9514942` | `zig_305a1c2` | `zig_b1f408d` | `zig_2c0d875` | `zig_6573887` |

## Status: flang-zig 23.1.5 build 1 (macOS fold fix) — PUBLISHED 2026-12-04 (lld-zig 0 / flang-zig 1 / flang-rt-zig 1 / llvm-openmp 1 on all six subdirs)

Only flang-zig was rebuilt (`-fvisibility=hidden` on osx-*, docs/10
2026-12-03 and 2026-12-04); the other three packages are the 2026-11-12
files below. `lld_build` stays 0.

| package 23.1.5 (zig 0.17.0) | release build | linux-64 | linux-aarch64 | osx-arm64 | osx-64 | win-64 | win-arm64 |
|---|---|---|---|---|---|---|---|
| flang-zig | **1** | `zig_8dcaa78_1` | `zig_22c055e_1` | `zig_679338f_1` | `zig_6d949fe_1` | `zig_3effd8f_1` | `zig_52d3e10_1` |

Retained (`retain` in `scripts/build-alignment.json`): the 23.1.5 lld 0 /
flang 0 / flang-rt 1 / llvm-openmp 1 set (r-zig-pixi release 11 pins
flang-zig `_0`). The 23.1.1 lld 6 / flang 7 / flang-rt 11 entry was
dropped; prune deleted those 18 files (keep 6 / retained 42 / delete 18).
The 23.1.1 lld 5 / flang 6 / flang-rt 10 set followed on 2026-12-05 in
r-zig's universe trim, with its r-zig-toolchain consumers; its `retain`
entry is gone (prune: keep 6 / retained 24 / delete 0).
Alignment OK, `release` 0/1/1/1.

How it went out: staging pre-release `staging-23.1.5-b1-20261204` (24
assets), `test.yml` green on all six runners, then `promote=true` (run
47364332322) — whose promote job failed at `gh release download` (no
checkout, so no repository; fixed with `GH_REPO`). The six files were
uploaded from gamma instead, with the `~/.rattler/credentials.json` key
(it has upload and delete scope; the "BearerToken gets 401" note under
Cautions is from 2026-09 and no longer holds):

```bash
# gamma; files copied from the staging assets with the <subdir>-- prefix removed
pixi run rattler-build -v upload prefix --channel universe --skip-existing \
  flang-zig-23.1.5-zig_8dcaa78_1.conda flang-zig-23.1.5-zig_22c055e_1.conda \
  flang-zig-23.1.5-zig_679338f_1.conda flang-zig-23.1.5-zig_6d949fe_1.conda \
  flang-zig-23.1.5-zig_3effd8f_1.conda flang-zig-23.1.5-zig_52d3e10_1.conda
python3 scripts/prune-universe.py --apply && python3 scripts/check-build-alignment.py && gh workflow run test.yml
```

## Status: third aligned release — LLVM 23.1.5 with `llvm-openmp` — PUBLISHED 2026-11-12 (lld-zig 0 / flang-zig 0 / flang-rt-zig 1 / llvm-openmp 1 on all six subdirs)

| package 23.1.5 (zig 0.17.0) | release build | linux-64 | linux-aarch64 | osx-arm64 | osx-64 | win-64 | win-arm64 |
|---|---|---|---|---|---|---|---|
| lld-zig | **0** | `zig_88cbac0_0` | `zig_ea2e60d_0` | `zig_58db1ef_0` | `zig_ca035d8_0` | `zig_10a5536_0` | `zig_279c4b1_0` |
| flang-zig | **0** | `zig_8dcaa78_0` | `zig_22c055e_0` | `zig_679338f_0` | `zig_6d949fe_0` | `zig_3effd8f_0` | `zig_52d3e10_0` |
| flang-rt-zig | **1** | `zig_4a37d76_1` | `zig_ea2e60d_1` | `zig_ec1468c_1` | `zig_db81c21_1` | `zig_136e600_1` | `zig_1e4a608_1` |
| llvm-openmp | **1** | `zig_4a37d76_1` | `zig_ea2e60d_1` | `zig_ec1468c_1` | `zig_db81c21_1` | `zig_136e600_1` | `zig_1e4a608_1` |

Retained beside it (`retain` in `scripts/build-alignment.json`): the 36
23.1.1 files of the first and second aligned releases below. Prune dry run
before upload (2026-11-12): keep 0 / retained 36 / delete 0; after the
build-1 upload and prune: keep 24 / retained 36 / delete 0, alignment OK
0/0/1/1, `test.yml` run 43339367038 green on all six runners (docs/10).

Build 1 (2026-11-12, docs/10): flang-rt-zig's run requirement became
`llvm-openmp ==23.1.5 zig_*`, and universe's base-channel relation to
conda-forge was removed (prefix.dev ranks a base channel above the channel,
so conda-forge's libomp won in every order). **Consumers must list universe
before conda-forge** (`pixi workspace channel add --prepend
https://prefix.dev/universe`). Keep universe's Base and Overrides empty.
Only flang-rt-zig and llvm-openmp were rebuilt; the build-0 upload
commands below are kept as published. Build 1 was uploaded with the same
commands, `flang-rt-zig` / `llvm-openmp` `_1` and without lld-zig /
flang-zig; prune then deleted the 12 `_0` files of those two packages (no
consumer pins them). Build 1 is the release build on all six subdirs, so
it is not a hotfix (`hotfixes` stays empty).

### Upload commands (each host uploads its own subdirs; kappa uploads its own, see Cautions)

```bash
# gamma (~/projects/flang-pixi)
rattler-build -v upload prefix --channel universe --skip-existing \
  channel/linux-64/{lld-zig-23.1.5-zig_88cbac0_0,flang-zig-23.1.5-zig_8dcaa78_0,flang-rt-zig-23.1.5-zig_4a37d76_0,llvm-openmp-23.1.5-zig_4a37d76_0}.conda \
  channel/linux-aarch64/{lld-zig-23.1.5-zig_ea2e60d_0,flang-zig-23.1.5-zig_22c055e_0,flang-rt-zig-23.1.5-zig_ea2e60d_0,llvm-openmp-23.1.5-zig_ea2e60d_0}.conda
# omicron (~/rz-fp-2315/flang-pixi; binary ~/.pixi/bin/rattler-build)
~/.pixi/bin/rattler-build -v upload prefix --channel universe --skip-existing \
  channel/osx-arm64/{lld-zig-23.1.5-zig_58db1ef_0,flang-zig-23.1.5-zig_679338f_0,flang-rt-zig-23.1.5-zig_ec1468c_0,llvm-openmp-23.1.5-zig_ec1468c_0}.conda \
  channel/osx-64/{lld-zig-23.1.5-zig_ca035d8_0,flang-zig-23.1.5-zig_6d949fe_0,flang-rt-zig-23.1.5-zig_db81c21_0,llvm-openmp-23.1.5-zig_db81c21_0}.conda
# kappa (C:\Users\admin\rz-fp-2315\flang-pixi; binary C:\Users\admin\.pixi\bin\rattler-build.exe)
rattler-build -v upload prefix --channel universe --skip-existing ^
  channel\win-64\lld-zig-23.1.5-zig_10a5536_0.conda channel\win-64\flang-zig-23.1.5-zig_3effd8f_0.conda channel\win-64\flang-rt-zig-23.1.5-zig_136e600_0.conda channel\win-64\llvm-openmp-23.1.5-zig_136e600_0.conda ^
  channel\win-arm64\lld-zig-23.1.5-zig_279c4b1_0.conda channel\win-arm64\flang-zig-23.1.5-zig_52d3e10_0.conda channel\win-arm64\flang-rt-zig-23.1.5-zig_1e4a608_0.conda channel\win-arm64\llvm-openmp-23.1.5-zig_1e4a608_0.conda
# then, from gamma: prune keeps 24 / retains 36 / deletes 0; alignment says release 0/0/0/0
python3 scripts/prune-universe.py --apply && python3 scripts/check-build-alignment.py && gh workflow run test.yml
```

## Status: second aligned release (zig 0.17 wave) PUBLISHED 2026-10-11 — lld-zig 6 / flang-zig 7 / flang-rt-zig 11 on all six subdirs; universe = these 18 files + the 18 RETAINED 0.16 files below

| package 23.1.1 (zig 0.17.0, LLVM 22 inside zig) | release build | linux-64 | linux-aarch64 | osx-arm64 | osx-64 | win-64 | win-arm64 |
|---|---|---|---|---|---|---|---|
| lld-zig | **6** | `zig_88cbac0_6` | `zig_ea2e60d_6` | `zig_58db1ef_6` | `zig_ca035d8_6` | `zig_10a5536_6` | `zig_279c4b1_6` |
| flang-zig | **7** | `zig_8dcaa78_7` | `zig_22c055e_7` | `zig_679338f_7` | `zig_6d949fe_7` | `zig_3effd8f_7` | `zig_52d3e10_7` |
| flang-rt-zig | **11** | `zig_4a37d76_11` | `zig_ea2e60d_11` | `zig_ec1468c_11` | `zig_db81c21_11` | `zig_136e600_11` | `zig_1e4a608_11` |

(win-arm64 strings are the same for the no-shim rebuild: the shims were
build-script content, not variant inputs.) Retained alongside, never
pruned while r-zig-toolchain pins them (`retain` in
`scripts/build-alignment.json`): the first aligned release below.

Uploaded, pruned and tested by the user on 2026-10-11:
`check-build-alignment.py` → "build alignment OK" (release 6/7/11),
`prune-universe.py` → keep 18 / retained 18 / delete 0, `test.yml` run
38144463412 green on all six native runners.

### Upload commands used for the 0.17 release (template for the next one)

```bash
# gamma
rattler-build -v upload prefix --channel universe --skip-existing \
  channel/linux-64/{lld-zig-23.1.1-zig_88cbac0_6,flang-zig-23.1.1-zig_8dcaa78_7,flang-rt-zig-23.1.1-zig_4a37d76_11}.conda \
  channel/linux-aarch64/{lld-zig-23.1.1-zig_ea2e60d_6,flang-zig-23.1.1-zig_22c055e_7,flang-rt-zig-23.1.1-zig_ea2e60d_11}.conda
# omicron
rattler-build -v upload prefix --channel universe --skip-existing \
  channel/osx-arm64/{lld-zig-23.1.1-zig_58db1ef_6,flang-zig-23.1.1-zig_679338f_7,flang-rt-zig-23.1.1-zig_ec1468c_11}.conda \
  channel/osx-64/{lld-zig-23.1.1-zig_ca035d8_6,flang-zig-23.1.1-zig_6d949fe_7,flang-rt-zig-23.1.1-zig_db81c21_11}.conda
# kappa
rattler-build -v upload prefix --channel universe --skip-existing ^
  channel\win-64\lld-zig-23.1.1-zig_10a5536_6.conda channel\win-64\flang-zig-23.1.1-zig_3effd8f_7.conda channel\win-64\flang-rt-zig-23.1.1-zig_136e600_11.conda ^
  channel\win-arm64\lld-zig-23.1.1-zig_279c4b1_6.conda channel\win-arm64\flang-zig-23.1.1-zig_52d3e10_7.conda channel\win-arm64\flang-rt-zig-23.1.1-zig_1e4a608_11.conda
# then, from gamma: prune must list the 18 retained 0.16 files, alignment must say release 6/7/11
python3 scripts/prune-universe.py --apply && python3 scripts/check-build-alignment.py && gh workflow run test.yml
```

## First aligned release PUBLISHED 2026-10-07 — lld-zig 5 / flang-zig 6 / flang-rt-zig 10 on all six subdirs (retained until 2026-12-05, then deleted with r-zig-toolchain in r-zig's universe trim)

One line per package, one build number per release (docs/13 rule). Verify
after upload with `python3 scripts/check-build-alignment.py` (expects the
`release` numbers in `scripts/build-alignment.json`, no legacy map).

| package 23.1.1 | release build (all six) | linux-64 | linux-aarch64 | osx-arm64 | osx-64 | win-64 | win-arm64 |
|---|---|---|---|---|---|---|---|
| lld-zig | **5** | `zig_495485e_5` | `zig_ea2e60d_5` | `zig_1c2e337_5` | `zig_42a4ac4_5` | `zig_21cbb96_5` | `zig_279c4b1_5` |
| flang-zig | **6** | `zig_b4d422a_6` | `zig_22c055e_6` | `zig_3010818_6` | `zig_0257dba_6` | `zig_0ff6bf8_6` | `zig_52d3e10_6` |
| flang-rt-zig | **10** | `zig_3054d59_10` | `zig_ea2e60d_10` | `zig_a7874a2_10` | `zig_e4a4366_10` | `zig_03d85fb_10` | `zig_1e4a608_10` |

Built with zig 0.16.0 (zig_impl build 20 on every host), LLVM 23.1.1;
what changed versus the previous spread: docs/10 2026-10-07. Uploaded,
pruned and tested by the user on 2026-10-07: `check-build-alignment.py` →
"build alignment OK" (release build 5/6/10), `prune-universe.py` → keep 18 /
delete 0, `test.yml` run 37610086141 green on all six native runners. The
pre-rule spread (lld `_1/_0/_4/_4/_0/_3`, flang `_2/_1/_5/_5/_1/_4`,
flang-rt `_9/_9/_9/_9/_4/_7`; hotfix history in docs/13) is gone from the
channel.

**Consumer contract (r-zig-pixi, 2026-10-07):** (1) build strings always
end in `_<build number>` (`zig_<hash>_<N>`, the recipes' `string:` line) —
r-zig-toolchain's recipe pins `flang-zig ==23.1.1 *_6`, `lld-zig ==23.1.1
*_5`, `flang-rt-zig ==23.1.1 *_10` (build-string form: the only pin every
solver parses; pixi/rattler-build reject build-number ranges, libmamba/
micromamba reject `[build_number=…]` brackets). (2) **Release builds a
published r-zig-toolchain pins are never pruned**: they are listed under
`retain` in `scripts/build-alignment.json` and `prune-universe.py` skips
them even after a newer release (their lock broke with 404s when
superseded builds were deleted on 2026-10-01). Remove a set from `retain`
only when r-zig-pixi says no published r-zig-toolchain pins it any more.
Cost: ~6 files / ~0.6 GB kept per retained release on prefix.dev. (3) From
the next release flang-zig pins its own lld-zig by build string
(`lld-zig ==23.1.1 *_<lld build>`), so releases cannot mix.

**Next release after the 0.17 wave: lld-zig `_7`, flang-zig `_8`, flang-rt-zig
`_12`** (llvm-zig `_6`, build-only) — planned as the upstream-zig switch
(docs/19 §6). Hotfixes between releases: declare in `scripts/build-alignment.json`
`hotfixes` and note here.

### Upload commands used for this release (template for the next one)

Every host uploads its own subdirs from its channel directory with the
stored key (`~/.rattler/credentials.json`); `--skip-existing` makes reruns
idempotent; the channel re-indexes asynchronously (check with
`check-build-alignment.py`, which reads the GraphQL variants, not repodata).

```bash
# gamma (/home/luciorq/projects/flang-pixi)
rattler-build -v upload prefix --channel universe --skip-existing \
  channel/linux-64/lld-zig-23.1.1-zig_495485e_5.conda channel/linux-64/flang-zig-23.1.1-zig_b4d422a_6.conda channel/linux-64/flang-rt-zig-23.1.1-zig_3054d59_10.conda \
  channel/linux-aarch64/lld-zig-23.1.1-zig_ea2e60d_5.conda channel/linux-aarch64/flang-zig-23.1.1-zig_22c055e_6.conda channel/linux-aarch64/flang-rt-zig-23.1.1-zig_ea2e60d_10.conda
# omicron (/Users/luciorq/projects/flang-pixi, binary ~/.pixi/bin/rattler-build)
rattler-build -v upload prefix --channel universe --skip-existing \
  channel/osx-arm64/lld-zig-23.1.1-zig_1c2e337_5.conda channel/osx-arm64/flang-zig-23.1.1-zig_3010818_6.conda channel/osx-arm64/flang-rt-zig-23.1.1-zig_a7874a2_10.conda \
  channel/osx-64/lld-zig-23.1.1-zig_42a4ac4_5.conda channel/osx-64/flang-zig-23.1.1-zig_0257dba_6.conda channel/osx-64/flang-rt-zig-23.1.1-zig_e4a4366_10.conda
# kappa (C:\Users\admin\projects\flang-pixi; rattler-build.exe via pixi)
rattler-build -v upload prefix --channel universe --skip-existing ^
  channel\win-64\lld-zig-23.1.1-zig_21cbb96_5.conda channel\win-64\flang-zig-23.1.1-zig_0ff6bf8_6.conda channel\win-64\flang-rt-zig-23.1.1-zig_03d85fb_10.conda ^
  channel\win-arm64\lld-zig-23.1.1-zig_279c4b1_5.conda channel\win-arm64\flang-zig-23.1.1-zig_52d3e10_6.conda channel\win-arm64\flang-rt-zig-23.1.1-zig_1e4a608_10.conda
# then, from gamma
python3 scripts/prune-universe.py --apply && python3 scripts/check-build-alignment.py && gh workflow run test.yml
```

### Previous status (2026-09-18 → 2026-10-06): 23.1.1 pre-rule spread, 18 files

Exactly 18 files, nothing else (superseded flang-rt `_4`/`_5`/`_8` pruned
2026-10-01 after build 9): every superseded or broken build was deleted with
`scripts/prune-universe.py --apply` (keeps the newest build per subdir of
the three consumer packages; dry run without `--apply`). The current key
has the delete scope.

Lessons from the first publish: `rattler-build upload prefix` prints nothing
on success without `-v`; the channel's `repodata.json` re-indexes
asynchronously (the win subdirs lagged ~30 min and win-arm64 was 404 until
then) — check variants via GraphQL before assuming an upload failed;
uploading from kappa works but is silent, uploading from gamma is
equivalent (copy the files over first, 6.5 MB/s).

### Earlier status (2026-09-17): SUPERSEDED for 22.1.8 (never published); reuse the procedure for 23.x

The `pfx-…` API key is now stored on all three hosts (2026-09-17). The
file lists below were the 22.1.8 generation and had to be regenerated for
23.1.1 (`ls channel/<subdir>/*23.1.1*`); 2026-11-12: the section below now
lists the 23.1.5 set. The GHA workflow's `publish` job
(docs/08) can do the same upload from artifacts.

### Original status (2026-09-05): staged, BLOCKED on auth

Everything below was attempted on 2026-09-05 and failed only on
authentication. The `~/.rattler/credentials.json` on gamma/omicron holds a
`*.prefix.dev` **BearerToken** — a download-scoped credential that gets
**HTTP 401** from the upload API; kappa has no prefix.dev entry at all.
Uploads need a real **API key** (`pfx_…`, prefix.dev → Account Settings →
API Keys, write scope on `universe`), supplied as `PREFIX_API_KEY` or
stored via `rattler-build auth login prefix.dev --api-key pfx_…`.
r-zig-pixi's own `scripts/prefix-delete-package.sh` documents the same
BearerToken-vs-API-key distinction. **No pfx_ key exists on any build
host** — get one from the user, place it on all three hosts, rerun.

## Exactly what to upload (current generation, per host)

The current generation is LLVM 23.1.5 at `release` 0/1/1/1 (flang-zig
`_1` since 2026-12-04: same hashes, build number 1, in place of the `_0`
names in the lists below)
(`scripts/build-alignment.json`). Every command is `rattler-build -v
upload prefix --channel universe --skip-existing <files>` run from the
checkout that holds the host's `channel/` (paths in the upload commands
above). The 24 files, by host:

**gamma** (linux-64 native, linux-aarch64 cross):

```
linux-64/lld-zig-23.1.5-zig_88cbac0_0.conda
linux-64/flang-zig-23.1.5-zig_8dcaa78_0.conda
linux-64/flang-rt-zig-23.1.5-zig_4a37d76_1.conda
linux-64/llvm-openmp-23.1.5-zig_4a37d76_1.conda
linux-aarch64/lld-zig-23.1.5-zig_ea2e60d_0.conda
linux-aarch64/flang-zig-23.1.5-zig_22c055e_0.conda
linux-aarch64/flang-rt-zig-23.1.5-zig_ea2e60d_1.conda
linux-aarch64/llvm-openmp-23.1.5-zig_ea2e60d_1.conda
```

**omicron** (osx-arm64 native, osx-64 under Rosetta):

```
osx-arm64/lld-zig-23.1.5-zig_58db1ef_0.conda
osx-arm64/flang-zig-23.1.5-zig_679338f_0.conda
osx-arm64/flang-rt-zig-23.1.5-zig_ec1468c_1.conda
osx-arm64/llvm-openmp-23.1.5-zig_ec1468c_1.conda
osx-64/lld-zig-23.1.5-zig_ca035d8_0.conda
osx-64/flang-zig-23.1.5-zig_6d949fe_0.conda
osx-64/flang-rt-zig-23.1.5-zig_db81c21_1.conda
osx-64/llvm-openmp-23.1.5-zig_db81c21_1.conda
```

**kappa** (win-64 native, win-arm64 cross):

```
win-64/lld-zig-23.1.5-zig_10a5536_0.conda
win-64/flang-zig-23.1.5-zig_3effd8f_0.conda
win-64/flang-rt-zig-23.1.5-zig_136e600_1.conda
win-64/llvm-openmp-23.1.5-zig_136e600_1.conda
win-arm64/lld-zig-23.1.5-zig_279c4b1_0.conda
win-arm64/flang-zig-23.1.5-zig_52d3e10_0.conda
win-arm64/flang-rt-zig-23.1.5-zig_1e4a608_1.conda
win-arm64/llvm-openmp-23.1.5-zig_1e4a608_1.conda
```

For the next release, regenerate the list with `ls
channel/<subdir>/{lld-zig,flang-zig,flang-rt-zig,llvm-openmp}-<version>-zig_*_<N>.conda`
at the `next_release` numbers; one number per package on all six subdirs
(docs/13). The 22.1.8 per-host lists that stood here until 2026-11-12
(never published, mixed build numbers per subdir) are in git history.

## After upload

1. Verify with r-zig-pixi's `scripts/prefix-list-packages.sh universe
   <subdir>` for all six subdirs.
2. Flip the r-zig-pixi validation worktree's channel from
   `file:///home/luciorq/projects/flang-pixi/channel` to
   `https://prefix.dev/universe`... (universe is already first in its
   channel list — just drop the file:// entry), `pixi update
   flang-zig flang-rt-zig lld-zig`, and re-run `pixi run build` +
   `pixi run check` once as the end-to-end proof that CI machines can
   consume the published toolchain.
3. Note in docs/10.

## Cautions

- kappa cannot reach github (~1 KB/s) but reaches prefix.dev at full
  speed — upload FROM kappa, never route win packages through gamma
  (gamma↔kappa ssh is ~50–110 KB/s; see docs/10 2026-09-03 ops lessons).
- `--skip-existing` makes reruns idempotent.
- Do NOT publish `llvm-zig` without a fresh decision — ~0.8–4 GB per
  subdir, ~10 GB total.
