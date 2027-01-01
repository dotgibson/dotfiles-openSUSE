# CLAUDE.md — dotfiles-openSUSE

Project memory for Claude Code, auto-loaded every session. The rules every dotgibson
repo shares (the system and its layers, `core/` being read-only, the `make` vocabulary,
no tooling attribution, commit conventions) are vendored from Core and pulled in here:

@core/CLAUDE.fleet.md

This file says only what is true of this repo. For the Core rules that are not fleet-wide
(the load order, the manifest contract) see dotfiles-core's
[`README.md`](https://github.com/dotgibson/dotfiles-core/blob/main/README.md) and
[`CONTRIBUTING.md`](https://github.com/dotgibson/dotfiles-core/blob/main/CONTRIBUTING.md).

## What this repo is

`dotfiles-openSUSE` is the **OS-native layer for openSUSE** in a **twelve-repo dotfiles system** built on a three-layer
model (Core → OS-native → Role). Stamped from the Fedora template (see `core/PORTING-MATRIX.md`). Three editions with **different update commands** — Tumbleweed (rolling) uses `zypper dup`, Leap (stable) uses `zypper up`, and the transactional edition (MicroOS / Aeon / Kalpa) stages `transactional-update dup` into a new snapshot that a reboot applies. Get this wrong and you half-update. Add the Packman repo for codecs.

The transactional edition is picked by a **host marker, not the ID** (`transactional-update` on PATH beside a read-only `/usr`; MicroOS says `ID_LIKE=…tumbleweed`), relinks `os/opensuse.microos.capabilities`, and transacts the package list in ONE `transactional-update -n --no-selfupdate --continue pkg in` — `--continue` on **every** call, or each call restarts from the booted snapshot and drops the pending one (measured). The run ends "reboot to apply, then re-run once". `BOOTSTRAP_PROVISIONER=transactional` forces the branch for CI. Its `/etc` is **per-snapshot** too: a file changed in both the pending snapshot and the running `/etc` keeps only the **snapshot's** copy at the next boot, so while a snapshot is pending the login-shell writes (`/etc/shells` + `chsh`) are staged *inside* it via `--continue run` and Core's own step is stood down with `BOOTSTRAP_LOGIN_SHELL=0` (#199) — a successful `/etc` write there is not a durable one.

**SUSE Linux Enterprise 15 and 16** are let in beside openSUSE (`IS_SLE`; 16's immutable mode is refused). They use the Leap declaration. Their repositories lack most of the list, so `_sle_pkgs` drops what zypper cannot install, `_sle_tools` downloads the rest from Core's pinned home-folder list, and `_sle_report` names what is still missing without failing the run.

## The rule that bites

`core/` is vendored Core and read-only here: fix it upstream (see the fleet rules above).

What belongs **here** is only the OS-native layer: the `zypper` package list, clipboard + paths, and the bootstrap.

## Where things are

- `os/opensuse.zsh` — clipboard + package-manager aliases for openSUSE
- `os/opensuse.capabilities`, `os/opensuse.leap.capabilities`, `os/opensuse.microos.capabilities` — the three declarations; `test/check-flavors.sh` holds them to their declared deltas
- `os/opensuse.conf`, `os/opensuse.gitconfig` — tmux + git OS overlays
- `install/packages.txt` — openSUSE package names
- `bootstrap.sh` — symlinks Core + OS files into place
- `test/` — the repo's own suite (`make suite`, and `.github/workflows/test.yml`):
  package-list hygiene/resolution, and the Tumbleweed / Leap / transactional capability split
- `test/check-sle.sh` — who the guard lets in; `test/sle/` + `.github/workflows/sle.yml` do a
  real install on SLES 15.7 and 16.0
- `core/` — vendored Core (read-only here; edit upstream in dotfiles-core)
