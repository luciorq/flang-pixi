# flang-zig-wasm patches

Applied by `../wasm.yaml` only, after `../0001-flang-keep-source-path-as-given.patch`.
flang-zig itself (`../recipe.yaml`) does not use them: patch 0003 makes the
compiler use wasm type sizes for every target, so a patched flang cannot be
the native compiler.

| file | origin |
|---|---|
| `ef-0001` … `ef-0004` | emscripten-forge/recipes, branch emscripten-6x, `recipes/recipes_native/flang_emscripten-wasm/patches/` (from Serge Guelton's `feature/flang-wasm` branch and Isabel Paredes), copied 2026-12-15. Their 0005–0007 are for the wasm flang-rt, which flang-pixi does not build (decision 29a). |
| `0005-flang-wasm-common-weak.patch` | r-zig-pixi `feat-wasm` (W-P8): COMMON blocks and uninitialized BIND(C) module variables as weak definitions on wasm. |
| `0006-flang-driver-target-from-program-name.patch` | flang-pixi: a `<triple>-flang` program name selects the target, as in clang's driver (register the target infos, then insert `-target <triple>` after the program name); without it `wasm32-unknown-emscripten-flang` compiled for the host (omega, 2026-12-15). |

All apply with `git apply` on llvmorg-23.1.5 (checked 2026-12-15). Upstream
work toward a target-aware flang: llvm/llvm-project#226471 (PRs #226424,
#226427, #226470).
