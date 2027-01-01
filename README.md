<!-- Back to top link -->
<a id="readme-top"></a>

<!-- Project Shields -->
<div align="center"><nobr>

[![dotgibson][dotgibson-shield]][dotgibson-url]<!--
-->[![CI][ci-shield]][ci-url]<!--
-->![Last Commit][lastcommit-shield]<!--
-->[![Contributors][contributors-shield]][contributors-url]<!--
-->[![Forks][forks-shield]][forks-url]<!--
-->[![Stargazers][stars-shield]][stars-url]<!--
-->[![Issues][issues-shield]][issues-url]<!--
-->[![MIT License][license-shield]][license-url]

</nobr></div>

> [!NOTE]
> **Community-maintained.** This repo still gets every Core release, and its CI still
> runs, but new tools and features land first on the three fully maintained OS repos:
> [dotfiles-MacBook](https://github.com/dotgibson/dotfiles-MacBook),
> [dotfiles-Windows](https://github.com/dotgibson/dotfiles-Windows) and
> [dotfiles-Debian](https://github.com/dotgibson/dotfiles-Debian). Issues and pull
> requests are welcome; fixes here are best-effort.

<!-- PROJECT LOGO -->
<br />
<div align="center">
  <a href="https://github.com/dotgibson/">
    <img src="https://raw.githubusercontent.com/dotgibson/.github/main/profile/logo.png" alt="Logo" width="80" height="80">
  </a>

  <h3 align="center">🦎 dotfiles-openSUSE</h3>

  <p align="center">
    The openSUSE OS-native layer — zypper, Tumbleweed + Leap + the transactional edition, over the shared Core.
    <br />
    <a href="https://dotgibson.g3rt.com/docs"><strong>Explore the docs »</strong></a>
    <br />
    <br />
    <a href="https://dotgibson.g3rt.com/playground/">View Demo</a>
    &middot;
    <a href="https://github.com/dotgibson/dotfiles-openSUSE/issues/new?labels=bug">Report Bug</a>
    &middot;
    <a href="https://github.com/dotgibson/dotfiles-openSUSE/issues/new?labels=enhancement">Request Feature</a>
  </p>
</div>

<!-- TABLE OF CONTENTS -->
<details>
  <summary>Table of Contents</summary>
  <ol>
    <li>
      <a href="#about-the-project">About The Project</a>
      <ul>
        <li><a href="#languages">Languages</a></li>
        <li><a href="#tools">Tools</a></li>
      </ul>
    </li>
    <li><a href="#getting-started">Getting Started</a></li>
    <li><a href="#whats-in-this-layer">What's In This Layer</a></li>
    <li><a href="#contributing">Contributing</a></li>
    <li><a href="#license">License</a></li>
    <li><a href="#contact">Contact</a></li>
  </ol>
</details>

<!-- ABOUT THE PROJECT -->
## About The Project

[![dotfiles-openSUSE — terminal demo][product-screenshot]](https://dotgibson.g3rt.com)

**`dotfiles-openSUSE` is the OS-native layer for openSUSE** (Tumbleweed, Leap and the transactional MicroOS / Aeon / Kalpa edition) —
one node in a cross-platform dotfiles system. The shared **Core** (zsh, tmux,
Neovim, git, starship, mise) is authored once in
[`dotfiles-core`](https://github.com/dotgibson/dotfiles-core) and vendored under
`core/` via `git subtree`, so a clone is self-contained. This repo adds only what
is genuinely openSUSE: `zypper`, Packman, AppArmor, Btrfs/snapper, and the
Wayland clipboard shim.

openSUSE is stamped from the [`dotfiles-Fedora`](https://github.com/dotgibson/dotfiles-Fedora)
template per the [porting matrix][porting]. The full docs live on the
[documentation site][docs].

The system is three layers, each building on the one below:

| Layer         | Lives in                                                                                              | Owns                                                  |
| ------------- | ----------------------------------------------------------------------------------------------------- | ----------------------------------------------------- |
| **Core**      | [`dotfiles-core`](https://github.com/dotgibson/dotfiles-core) → vendored into every OS repo's `core/` | zsh, tmux, nvim, git, starship — identical everywhere |
| **OS-native** | `dotfiles-{MacBook,Windows,Fedora,Arch,Debian,openSUSE,Alpine,Gentoo}` (this repo among them)         | package manager, clipboard, paths                     |
| **Role**      | `dotfiles-Offense`, `dotfiles-Defense`                                                                | offensive / defensive tooling                         |

### Languages

No new languages — this layer is shell and package config over
[Core's language stack](https://github.com/dotgibson/dotfiles-core#languages).

### Tools

- [![openSUSE][opensuse-shield]][opensuse-url]
- [![Zypper][zypper-shield]][zypper-url]
- [![Snapper][snapper-shield]][snapper-url]
- [![AppArmor][apparmor-shield]][apparmor-url]

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- GETTING STARTED -->
## Getting Started

### Prerequisites

An openSUSE box (Tumbleweed, Leap or the transactional edition — MicroOS / Aeon / Kalpa;
desktop or a WSL image) or SUSE Linux Enterprise 15 or 16, and **Git**.
Everything else — zsh, tmux, nvim, starship, and the modern-CLI stack — is
provisioned by `bootstrap.sh`.

### Installation

```bash
git clone https://github.com/dotgibson/dotfiles-openSUSE ~/dotfiles-openSUSE
cd ~/dotfiles-openSUSE
./bootstrap.sh
exec zsh
```

`core/` is a vendored copy and is **already present** in a clone — there is no
submodule step. `bootstrap.sh` is idempotent: it refreshes `zypper` metadata,
installs the package list, and symlinks Core + the openSUSE layer into place. It
only refreshes metadata — the `dup`-vs-`up` upgrade choice stays yours.

Not sure what it will touch? Preview the whole plan first — this writes nothing:

```bash
./bootstrap.sh --dry-run
```

| Flag                  | Effect                                                         |
| --------------------- | -------------------------------------------------------------- |
| `--dry-run`           | Print every link/seed/backup that would happen; mutate nothing |
| `--links-only`        | Re-wire symlinks without touching `zypper`                     |
| `--no-flatpak`        | Skip the Flathub remote (already auto-skipped on WSL)          |
| `--desktop`           | Also install the i3 desktop, reached over RDP                  |
| `--only zsh,nvim`     | Wire ONLY these Core module groups                             |
| `--skip tmux`         | Wire everything EXCEPT these groups                            |
| `--tolerate-failures` | Exit 0 even if optional tools failed (for CI)                  |

Module groups: `zsh nvim tmux git prompt tools`. `--only` and `--skip` are mutually
exclusive and affect wiring only, never package provisioning.

**Exit codes:** `0` success · `1` bad arguments or a failed precondition · `2` the run
completed but one or more *optional* tools failed to install — the failure ledger is
printed at the end with a retry command for each, so a lossy install is never silently
reported as a clean one.

Escalation is resolved by Core's `blib_resolve_su`: root runs directly, else `sudo`,
else `doas`. Set `BLIB_SU=""` or `BLIB_SU=doas` to override the probe.
`BOOTSTRAP_TOLERATE_FAILURES=1` is `--tolerate-failures` for a caller that cannot pass a
flag (CI's stubbed run).

**Transactional edition (MicroOS / Aeon / Kalpa).** The root is read-only and `zypper in`
is refused, so `bootstrap.sh` detects the host (`transactional-update` on PATH beside a
read-only `/usr` — not the ID, which says `ID_LIKE=…tumbleweed`), links the
`os/opensuse.microos.capabilities` declaration, and transacts the whole package list into
ONE new snapshot. **A fresh box bootstraps twice:** the first run ends with *"N package(s)
transacted into the next snapshot — reboot to apply, then re-run ./bootstrap.sh once"*, the
reboot makes the snapshot live, and the second run builds the cargo/go tools against it and
finds everything else already in place. Upgrades are `sudo transactional-update dup`, and
Core's `up` and shell-start nudge say "staged — reboot to apply" instead of counting.

**And `/etc` is per-snapshot there.** A file changed in *both* the pending snapshot and the
running `/etc` keeps only the **snapshot's** copy once that snapshot boots — the running
side loses, silently. That lands on the login-shell step, whose two writes (`/etc/shells`
and `chsh`) would otherwise report success and then be discarded by the very reboot the run
just asked for. So while a snapshot is pending, `bootstrap.sh` stages the default-shell
change *inside* it with `transactional-update … --continue run` and tells Core's own step to
stand down; it takes effect at the reboot, for new logins. A run with no snapshot pending
writes the running `/etc` as on any other box.

**SUSE Linux Enterprise (SLES / SLED 15 and 16).** SUSE's own repositories carry few of these
tools, so `bootstrap.sh` installs what the box's repositories have and downloads the rest
into `~/.local/bin`: pinned, SHA-256-checked builds, the same list the `--home-only` install
uses. That also covers a package that is too old (Neovim is 0.9.5 in Package Hub for 15).
Re-run `./bootstrap.sh` to move the downloads to newer pins; `zypper` does not know about
them. A few small tools come only from SUSE's free Package Hub, so turn it on first if you
can: `sudo SUSEConnect -p PackageHub/15.7/x86_64` (use your version). What is still missing
at the end is listed. CI does a full install in SUSE's own 15.7 and 16.0 containers. Not
tried: a registered server, ARM, `--desktop`, and 16's immutable mode, which is refused.

> **Windows / `\\wsl.localhost` checkouts:** run `git config core.fileMode false` in
> your clone. See [CONTRIBUTING.md](CONTRIBUTING.md) — without it, git reports every
> executable as modified and a commit can strip `+x` from `bootstrap.sh`.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- WHAT'S IN THIS LAYER -->
## What's In This Layer

Only what changes with the OS. The heavy lifting — the shell modules, editor, and
prompt — comes from vendored Core; this repo owns the openSUSE specifics:

- `bootstrap.sh` — `zypper` provision + Core/OS symlink wiring (idempotent)
- `install/packages.txt` — the `zypper` package list (modern CLI stack)
- `os/opensuse.zsh` — clipboard + package-manager aliases → `~/.config/zsh/80-os.zsh`
- `os/opensuse.capabilities`, `os/opensuse.leap.capabilities`,
  `os/opensuse.microos.capabilities` — what Core may run here, per edition; `bootstrap.sh`
  links the one this box is
- `test/` — the repo's own suite: is the package list still installable, and do the
  Tumbleweed, Leap and transactional capability declarations still differ in only the
  ways they may?
- `core/` — vendored from `dotfiles-core` (read-only here; edit upstream)

The things that actually bite on openSUSE — the Tumbleweed `dup` vs Leap `up`
split, the excellent solver, AppArmor (not SELinux), Btrfs/snapper rollback, and
the Packman codec repo — are written up on the hub, alongside the per-distro
**[porting matrix][porting]**:

> **[→ dotfiles-openSUSE on the documentation hub][repo-docs]**

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- CONTRIBUTING -->
## Contributing

This is an **OS-native layer**, so the contribution rule is a boundary rule:

1. **Never hand-edit `core/`.** It is a vendored copy of `dotfiles-core` and is
   overwritten on the next sync. Fix shared config **upstream** in
   `dotfiles-core`, run `make audit` there, then `make sync` fans it out here.
2. **Keep changes genuinely openSUSE.** If it would be identical on every distro,
   it belongs in Core; if it changes with the operator, it belongs in a role repo.
3. **Green the lint gate.** This repo's CI runs shellcheck + `bash -n` / `zsh -n`
   on the repo-owned shell (the vendored `core/` is excluded — it is gated
   upstream), plus this repo's own suite in `test/`. Run `make test` before pushing
   to get the same answer locally.

Full details, including the Windows checkout caveat and the local gate, are in
**[CONTRIBUTING.md](CONTRIBUTING.md)**. Security policy: **[SECURITY.md](SECURITY.md)**.

Bugs and ideas: open an
[issue](https://github.com/dotgibson/dotfiles-openSUSE/issues).

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- LICENSE -->
## License

Distributed under the MIT License. See [`LICENSE`](LICENSE) for more information.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- CONTACT -->
## Contact

Garrett Allen - [@gerrrrt](https://x.com/gerrrrt) - [LinkedIn](https://linkedin.com/in/garrettallen2)

Project Link: [dotgibson](https://github.com/dotgibson/)

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- Markdown Links & Images -->
[product-screenshot]: assets/demo.gif
[repo-docs]: https://dotgibson.g3rt.com/docs/repos/dotfiles-openSUSE
[porting]: https://dotgibson.g3rt.com/docs/reference/porting-matrix
[dotgibson-shield]: https://img.shields.io/github/v/release/dotgibson/dotfiles-core?style=plastic&label=dotgibson&labelColor=181717&logo=data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAIAAAD8GO2jAAAF1klEQVR4nLSWbUxT7RnHr9PT09MXSltaoC9QXkqR16Iwhb0Iw8VYYE7jPri5aBaZzpmFZbpolpn4QeMyM%2BM%2B7MVt0Q9LNJIlxCzqxGWS6aKAig51vBQKIi3QltpCS0%2Fbc879pD1N3%2Bnz4fG5Pl2977v%2F331d131f5%2BZrddWQZAgAgy9uCRlefICzT6GeIsP%2FXF15kahmu9JglGmLRQoRQdIQWgu77BuWGe%2Fo%2BOqym8odApaWomTT1%2Bl2HqirahaTuJ9kQMggkgYhDRGfRiQDZBi9fuf52%2BD7l1b3ZhRcmq%2FMnBHmibuO7fvWoTalVoDjQRwL8RGgEOtzB0MbtBDnkRjGR0AgTK%2BQfNukr1LKXlhXKZpJSxTKGoFSq9vf16tQ8%2FiEh094Vu0L449mLGMup20DRWuFYVCiFm%2BvU36nTbOlMB%2BnCDxIOBzhvv6nFpc3TS0dUKDRHzh1Jk9O8wlPYN326Oa%2FJobnN8shAOxqKjrdXa8WSnGKWPewR%2FuHLG5P8oKUFJHi%2FH19F6UKEQ%2BnbJap27%2B%2BtWR15VAHgLkV%2F%2F0xW6OuQCfNE4PgmyX6f0xZKYbJDuj43lmtoYqHU%2FaZdwNXr4eoUG51zqgw%2B%2FCtrbm0UCeRynBhqVj2YC4RNC%2FuqStbKkydAODzeO7%2B6QYTpnOIYgB729R729RY9DAGafb0wDOHLwAA5vKK1mJNFoCpsxeLLn%2Fy91uU359719%2FfVXL%2BSM35IzU9rcXciCcQujz0imOfbGhOB0jkGo2hFQBW7Quzr0Zzq6vyBT%2FuKY%2BHErfBmQWLK1Lhr6l1OkleCqC0poPb%2FuTwv3OrA8DPDhgkokgLmLX77o86kqcGJmaj5xjr1JWlAAr1Js75MDEGAAI%2B1mvWX%2F1JY29XmYDPS5ZoNsrM24si1xSh3%2FRbGBYlz%2F73g41ztqliqYv1onyVHgDocMjjXASAKycavlqnZBHa2ajcasjv%2B8MbAPhRV9nI5MezB41crIPPHWOW9Gtl9XhDDCMCokIqSwGQ4shvyucFhEQCnqlSdm9k%2BdKt6XM%2FqO7aof7t8YbIIW5SHdpVIhUTAOAP0L8bmM3MHgJwByidQCgnhSmAqOEYnQ8AgRBr%2FuUzKsgggIs3pyVCfkeTCgAmFtaNOgm39C%2F3511r2W8JYvIAJbIaAwQ3vKAEoVgRaTQIBYKxqxgMs6euvdUXiQDgeHd5rV7K1fb2kC2rOgaYghQBMJ5grI3HUGuuhQiNIOWq8sy%2FLTgCKplgT0ZtCyprWw7%2FvKCyNr6yQqYg8cim59a9KQDnwv84R1%2F99UwAzsMya4vxeOYLN7YePGG%2BcAPjxXS%2BoavknFfOlRTAh8nHKNqLa1v2ZwK6dxQZtHk5ahu3%2FcYmLsoh%2B%2FsUgN%2BztDQzEvkYFBurGnan%2FS1%2B1P98L1FbxLIPzh193X%2FtwbmjiGUBYHd5nVFRCABPlxdtfh%2B3LHGKxof%2Bqo90C6yj58yi9Tm1kWjr94ZXsGhTuDuynAx2z0245yY4X06Kf9HWFd0N%2BuPbsUR64%2B3a57Erig2qIoOIlJSUNE69GWTZRFufXvRNL%2Fo2ywyJE1fMP6xWqHBEP5yfvP7%2FbAAAsFufG01mkVCqkGvLyrbNTD2mw9kfDckmE0oudx9rUZfhiF5Zd%2F%2F00QDF0NkBTJhanB3e0riHJIRKhXarqWfdu%2Bx0WnOot1ftuNR90lhQzEO0L7B2YvCm3b%2BWNI%2ByffSLq757%2BPcquYaIvBtgdcXycuzO9MzTFdccd9IwDNMVlDaXbzPXtxsVhQRDEQzl8i6d%2Buf12Y%2BONDVMo6vOfHWJxHLz3l811u8WAEZABCNAAHSI8n8k2HABKRJjLJ8JECxFMAE%2BHXhiGb7yn35vcCNDKVsEcSuv%2BEpn%2B7Etla0CwAQIOBLBhrkt85kAnwm8mX95e%2FTOa9vUZiIxQI43r0Kura9uN5SYNMoyuVDGZ2nK73C65iy28Rezo44152bSKYAvz3ifVA1lDn0WAAD%2F%2F%2FWvXexgMwqgAAAAAElFTkSuQmCC
[dotgibson-url]: https://github.com/dotgibson/dotfiles-core/releases/latest
[ci-shield]: https://img.shields.io/github/check-runs/dotgibson/dotfiles-openSUSE/main?style=plastic&logo=githubactions&logoColor=white&label=CI
[ci-url]: https://github.com/dotgibson/dotfiles-openSUSE/actions/workflows/lint.yml
[lastcommit-shield]: https://img.shields.io/github/last-commit/dotgibson/dotfiles-openSUSE?branch=main&style=plastic&logo=git&logoColor=white
[contributors-shield]: https://img.shields.io/github/contributors/dotgibson/dotfiles-openSUSE.svg?style=plastic&logo=github
[contributors-url]: https://github.com/dotgibson/dotfiles-openSUSE/graphs/contributors
[forks-shield]: https://img.shields.io/github/forks/dotgibson/dotfiles-openSUSE.svg?style=plastic&logo=github
[forks-url]: https://github.com/dotgibson/dotfiles-openSUSE/network/members
[stars-shield]: https://img.shields.io/github/stars/dotgibson/dotfiles-openSUSE.svg?style=plastic&logo=github
[stars-url]: https://github.com/dotgibson/dotfiles-openSUSE/stargazers
[issues-shield]: https://img.shields.io/github/issues/dotgibson/dotfiles-openSUSE?style=plastic&logo=github
[issues-url]: https://github.com/dotgibson/dotfiles-openSUSE/issues
[license-shield]: https://img.shields.io/github/license/dotgibson/dotfiles-openSUSE.svg?style=plastic
[license-url]: https://github.com/dotgibson/dotfiles-openSUSE/blob/main/LICENSE
[docs]: https://dotgibson.g3rt.com/docs
[opensuse-shield]: https://img.shields.io/badge/openSUSE-73BA25?style=plastic&logo=opensuse&logoColor=white
[opensuse-url]: https://www.opensuse.org
[zypper-shield]: https://img.shields.io/github/v/tag/openSUSE/zypper?sort=semver&style=plastic&logo=gnometerminal&logoColor=24283B&label=Zypper&labelColor=BB9AF7&color=3D59A1
[zypper-url]: https://github.com/openSUSE/zypper
[snapper-shield]: https://img.shields.io/github/v/release/openSUSE/snapper?style=plastic&logo=gnometerminal&logoColor=24283B&label=Snapper&labelColor=BB9AF7&color=3D59A1
[snapper-url]: https://github.com/openSUSE/snapper
[apparmor-shield]: https://img.shields.io/badge/AppArmor-425265?style=plastic
[apparmor-url]: https://apparmor.net
