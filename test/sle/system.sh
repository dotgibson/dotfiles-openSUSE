#!/bin/bash
# test/sle/system.sh <backports repo|none> — turn SUSE's small base container into something
# like an installed server, then run the install as an ordinary user. Root, in a throwaway
# container only; .github/workflows/sle.yml runs it.
set -euo pipefail
[[ -e /.dockerenv && "${CI:-}" == true ]] || { echo "throwaway containers only" >&2; exit 1; }
hub="$1"
retry() { for i in 1 2 3 4 5; do "$@" && return 0; sleep $((i * 10)); done; return 1; }
retry zypper -n --gpg-auto-import-keys refresh
retry zypper -n install sudo git-core gawk findutils tar gzip util-linux shadow glibc-locale-base
if [[ "$hub" != none ]]; then
  # Package Hub needs a registration; its packages are built in openSUSE's public Backports
  # project, so use that. Several mirrors, because the main one is often down. Packages are
  # not signature-checked here: nothing in this container outlives the test.
  for m in https://cdn.opensuse.org https://ftp.gwdg.de/pub/opensuse https://mirrorcache-us.opensuse.org https://provo-mirror.opensuse.org; do
    url="$m/repositories/openSUSE:/Backports:/$hub/standard"
    zypper -n removerepo hub >/dev/null 2>&1 || true
    zypper -n addrepo -G "$url" hub
    if zypper -n refresh hub; then break; fi
    url=""
  done
  [[ -n "$url" ]] || { echo "no mirror served the Backports repository" >&2; exit 1; }
fi
useradd -m -s /bin/bash tester
echo 'tester ALL=(ALL:ALL) NOPASSWD: ALL' >/etc/sudoers.d/tester
chmod 0440 /etc/sudoers.d/tester
cp -R /repo /home/tester/dotfiles-openSUSE
chown -R tester /home/tester/dotfiles-openSUSE
exec su -l tester -c "bash ~/dotfiles-openSUSE/test/sle/user.sh $hub"
