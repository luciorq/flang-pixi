# shellcheck shell=bash
# Sourced by rb-stage.sh and mac-stage.sh. On a Mac running LuLu (omicron),
# refuse to start unless every program that may open a socket, and every
# directory a build runs programs from, lies under a directory LuLu allows.
#
# Why: LuLu rules are per executable path. On omicron only ~/.pixi/* and
# ~/rz/* are allowed (flang's work goes in ~/rz/flang-<run>/, user decision
# 2026-12-06). Any other binary that connects is blocked AND pops an alert
# the user must answer by hand on omicron's screen. E3 (docs/10 2026-12-06)
# raised a string of alerts from ~/fp-e3 before anyone noticed. Failing here,
# before the first network call, costs no alert.
#
# FLANG_PIXI_LULU_ALLOW: colon-separated allowed prefixes; default
# "$HOME/rz:$HOME/.pixi". FLANG_PIXI_LULU=off skips the check (no LuLu,
# or the user added a rule for the path in use).
lulu_guard() {
  [[ "$(uname -s)" == Darwin && -d /Applications/LuLu.app ]] || return 0
  [[ "${FLANG_PIXI_LULU:-on}" == off ]] && return 0
  local allow="${FLANG_PIXI_LULU_ALLOW:-$HOME/rz:$HOME/.pixi}" bad=0 what p real ok a d
  for what in "$@"; do
    p="${what#*=}"; [[ -n "$p" ]] || continue
    # resolve symlinks: LuLu sees the real executable path
    if [[ -L "$p" ]]; then real="$(readlink -f "$p" 2>/dev/null || echo "$p")"
    elif d="$(cd "$(dirname "$p")" 2>/dev/null && pwd -P)"; then real="$d/$(basename "$p")"
    else real="$p"; fi
    ok=0; IFS=: read -ra _allow <<< "$allow"
    for a in "${_allow[@]}"; do
      a="$(cd "$a" 2>/dev/null && pwd -P || echo "$a")"
      [[ "$real" == "$a"/* ]] && { ok=1; break; }
    done
    if [[ $ok == 0 ]]; then
      echo "lulu-guard: ${what%%=*} is outside LuLu's allowed dirs ($allow): $real" >&2; bad=1
    fi
  done
  if [[ $bad == 1 ]]; then
    echo "lulu-guard: refusing to start (each blocked connection raises an alert on this Mac's screen)." >&2
    echo "lulu-guard: run from ~/rz/flang-<run>/ with caches, TMPDIR and RB_OUT inside it (scripts/mac-stage.sh does this)." >&2
    return 1
  fi
}
