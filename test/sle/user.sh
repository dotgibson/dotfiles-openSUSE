#!/usr/bin/env bash
# test/sle/user.sh <backports repo|none> — the ordinary-user half of test/sle/system.sh.
set -uo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." || exit 1
hub="$1"
rc=0
ok() { printf '  ok   %s\n' "$*"; }
bad() {
  printf '  FAIL %s\n' "$*" >&2
  rc=1
}
section() { printf '\n== %s\n' "$*"; }
export DOTFILES_NO_AUTOTMUX=1 TERM=xterm-256color

section "before"
grep -E '^(ID|ID_LIKE|VERSION_ID)=' /etc/os-release

section "bootstrap"
./bootstrap.sh || bad "bootstrap exited $?"
section "bootstrap again changes nothing"
if ./bootstrap.sh >/tmp/second.log 2>&1; then ok "second run"; else bad "second run: $(tail -n 30 /tmp/second.log)"; fi
if grep -E '\(cargo|go install|linked:|relinking' /tmp/second.log | grep -v 'os\.capabilities'; then bad "the second run did something again"; fi
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

section "tools"
want=(zsh tmux eza bat fd rg zoxide fzf delta btop tldr yazi dust duf procs sd glow gum xh yq ouch
  ast-grep tree-sitter hyperfine watchexec git-absorb uv nvim lazygit jj viddy jnv mise carapace
  sesh doggo starship atuin direnv jq git gcc make cargo op)
if [[ "$hub" != none ]]; then want+=(gron gping shellcheck shfmt htop lnav); fi
for t in "${want[@]}"; do
  command -v "$t" >/dev/null || { bad "missing: $t"; continue; }
  # Every download has to start on this glibc. tmux knows -V only.
  case "$t" in tmux) v=(-V) ;; *) v=(--version) ;; esac
  "$t" "${v[@]}" >/tmp/v 2>&1 </dev/null
  st=$?
  # Judge by the exit status: 126 and up is "could not run". A tool that merely lacks the flag
  # exits low, and tree-sitter's loader warning about GLIBC_2.39 comes with a 0.
  if ((st >= 126)) || { ((st)) && grep -q 'GLIBC_' /tmp/v; }; then bad "$t does not start ($st): $(head -n 2 /tmp/v)"; fi
done
if nvim --headless +'if !has("nvim-0.12") | cquit | endif' +qa >/tmp/nvim.log 2>&1; then
  ok "Neovim is 0.12 or newer"
else
  bad "Neovim: $(tail -n 5 /tmp/nvim.log)"
fi
echo "tree-sitter: $(tree-sitter --version), fzf: $(fzf --version)"

section "the shell"
if [[ "$(awk -F: '$1 == "tester" { print $7 }' /etc/passwd)" == */zsh ]]; then ok "zsh is the login shell"; else bad "zsh is not the login shell"; fi
complaint="$(zsh -lic true </dev/null 2>&1 >/dev/null)"
if [[ -z "$complaint" ]]; then ok "zsh starts without a complaint"; else bad "zsh says: $complaint"; fi
zsh -lic core-doctor </dev/null 2>&1 | tail -n 40
if out="$(zsh -ic 'up -n' </dev/null 2>&1)"; then ok "up -n: $(tail -n 1 <<<"$out")"; else bad "up -n: $(tail -n 20 <<<"$out")"; fi
if [[ "$(readlink ~/.config/zsh/os.capabilities)" == */os/opensuse.leap.capabilities ]]; then ok "upgrades with zypper up"; else bad "wrong declaration"; fi
# SUSE's own tmux (16) keeps its sockets in /run/tmux, which systemd makes at boot. Nothing
# booted here, so make what the package asks for.
if [[ -e /usr/lib/tmpfiles.d/tmux.conf ]]; then sudo systemd-tmpfiles --create tmux.conf; fi
if tmux new-session -d -s t && tmux kill-server; then ok "tmux starts with the configuration"; else bad "tmux"; fi
exit "$rc"
