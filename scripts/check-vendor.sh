#!/usr/bin/env bash
# Check the vendored zig-toolchain-core against its recorded tree hash
# (vendor/zig-toolchain-core.txt; core README "Vendoring", step 3).
# Usage: scripts/check-vendor.sh [zig]   (default: $ZIG, then zig on PATH)
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
zig="${1:-${ZIG:-zig}}"
want=$(awk '$1 == "tree" {print $2}' "$root/vendor/zig-toolchain-core.txt")
tag=$(awk '$1 == "tag" {print $2}' "$root/vendor/zig-toolchain-core.txt")
[[ -n "$want" && -n "$tag" ]] || { echo "check-vendor: no tag/tree line in vendor/zig-toolchain-core.txt" >&2; exit 1; }
got=$(cd "$root/vendor" && "$zig" run zig-toolchain-core/tools/tree-hash.zig -- zig-toolchain-core)
if [[ "$got" != "$want" ]]; then
  echo "check-vendor: zig-toolchain-core $tag tree hash $got, recorded $want" >&2
  exit 1
fi
echo "check-vendor OK: zig-toolchain-core $tag, tree $got"
