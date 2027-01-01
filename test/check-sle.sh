#!/usr/bin/env bash
# test/check-sle.sh — which systems bootstrap.sh's guard lets in.
# openSUSE and SUSE Linux Enterprise 15 and 16; not 12, not SLE's immutable mode, no strangers.
# The SLE probe and the guard are lifted out of bootstrap.sh, so the shipped lines are what
# runs. .github/workflows/sle.yml installs on real SLE; this runs anywhere in a second.
# Exit codes: 0 pass · 2 a finding
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
sed -n '/^IS_SLE=0$/,/^if .*BOOTSTRAP_OS_RELEASE/p; /^bootstrap_guard() {$/,/^}$/p' bootstrap.sh >"$tmp/guard.sh"
fails=0
# guard_says <in|out> <label> <transactional 0|1> <os-release line>…
guard_says() {
  local want="$1" label="$2" trans="$3" got=in
  shift 3
  printf '%s\n' "$@" >"$tmp/os-release"
  # shellcheck disable=SC2016  # expanded by the child shell
  BOOTSTRAP_OS_RELEASE="$tmp/os-release" IS_TRANSACTIONAL="$trans" IS_WSL=0 BLIB_LINKS_ONLY=0 \
    bash -c 'set -eu; . "$1"; bootstrap_guard; echo reached' _ "$tmp/guard.sh" >"$tmp/out" 2>&1 || got=out
  # A guard that was not found would pass everything or refuse everything; "reached" and the
  # refusal text tell those apart from a real answer.
  if [[ "$got" == in ]]; then grep -qx reached "$tmp/out" || got=broken; else grep -qE 'bootstrap (targets|supports|does not support)|which this bootstrap' "$tmp/out" || got=broken; fi
  if [[ "$got" == "$want" ]]; then
    printf '  ✓ %s: %s\n' "$label" "$want"
  else
    printf '  ✗ %s: %s, expected %s\n' "$label" "$got" "$want" >&2
    fails=$((fails + 1))
  fi
}
guard_says in "Tumbleweed" 0 'ID="opensuse-tumbleweed"' 'ID_LIKE="opensuse suse"' 'VERSION_ID="20261226"'
guard_says in "Leap 16.0" 0 'ID="opensuse-leap"' 'VERSION_ID="16.0"'
guard_says in "MicroOS" 1 'ID="opensuse-microos"' 'ID_LIKE="suse opensuse opensuse-tumbleweed"'
guard_says in "SLES 15.7" 0 'ID="sles"' 'ID_LIKE="suse"' 'VERSION_ID="15.7"'
guard_says in "SLED 15.7" 0 'ID="sled"' 'ID_LIKE="suse"' 'VERSION_ID="15.7"'
guard_says in "SLES for SAP 15.7" 0 'ID="sles_sap"' 'ID_LIKE="suse"' 'VERSION_ID="15.7"'
guard_says in "SLES 16.0" 0 'ID="sles"' 'ID_LIKE="suse opensuse"' 'VERSION_ID="16.0"'
guard_says out "SLES 16.0, immutable mode" 1 'ID="sles"' 'ID_LIKE="suse opensuse"' 'VERSION_ID="16.0"'
guard_says out "SLES 12" 0 'ID="sles"' 'VERSION_ID="12.5"'
guard_says out "Fedora" 0 'ID=fedora' 'VERSION_ID=43'
guard_says out "another SUSE" 0 'ID="sle-micro"' 'ID_LIKE="suse"' 'VERSION_ID="5.5"'
((fails == 0)) || exit 2
