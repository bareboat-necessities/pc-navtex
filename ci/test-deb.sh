#!/bin/bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

suite=${1:?Debian suite required}
arch=${2:?Debian architecture required}
directory=$(realpath "${3:?artifact directory required}")
. /etc/os-release
test "$ID" = debian
test "$VERSION_CODENAME" = "$suite"
test "$(dpkg --print-architecture)" = "$arch"

shopt -s nullglob
packages=("$directory"/pc-navtex_*_"$arch".deb)
test "${#packages[@]}" -eq 1
runtime=${packages[0]}
test "$(dpkg-deb -f "$runtime" Package)" = pc-navtex
test "$(dpkg-deb -f "$runtime" Architecture)" = "$arch"
version=$(dpkg-deb -f "$runtime" Version)

apt-get update
apt-get install -y --no-install-recommends "$runtime" desktop-file-utils sqlite3
test "$(dpkg-query -W -f='${Version}' pc-navtex)" = "$version"
desktop-file-validate /usr/share/applications/pc-navtex.desktop
test -s /usr/share/icons/hicolor/32x32/apps/pc-navtex.png
test -s /usr/share/pc-navtex/translations/pc-navtex_en.qm

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export HOME="$work" XDG_CONFIG_HOME="$work/config" XDG_DATA_HOME="$work/data"
export XDG_RUNTIME_DIR="$work/run" QT_QPA_PLATFORM=offscreen
install -d -m 0700 "$XDG_RUNTIME_DIR"
status=0
timeout 10 pc-navtex > "$work/pc-navtex.log" 2>&1 || status=$?
if [[ "$status" != 124 ]]; then
    cat "$work/pc-navtex.log" >&2
    printf 'The offscreen application exited during startup with status %s\n' "$status" >&2
    exit 1
fi
database="$XDG_DATA_HOME/JR/pc-navtex.db"
if [[ ! -s "$database" ]]; then
    cat "$work/pc-navtex.log" >&2
    echo 'PC NAVTEX did not create its SQLite message database' >&2
    exit 1
fi
test "$(sqlite3 "$database" 'PRAGMA quick_check; SELECT count(*) FROM MESSAGES;')" = $'ok\n0'

if [[ "$arch" = amd64 ]]; then
    apt-get install -y --no-install-recommends dpkg-dev "$directory/pc-navtex-src_${version}_all.deb"
    test "$(dpkg-query -W -f='${Architecture} ${Version}' pc-navtex-src)" = "all $version"
    source_dir=/usr/src/pc-navtex
    cmp "$source_dir/pc-navtex_$version.dsc" "$directory/pc-navtex_$version.dsc"
    cmp "$source_dir/pc-navtex_$version.tar.xz" "$directory/pc-navtex_$version.tar.xz"
    dpkg-source --require-strong-checksums -x "$source_dir/pc-navtex_$version.dsc" "$work/source"
    test -s "$work/source/pc-navtex/pc-navtex.pro"
    test "$(dpkg-parsechangelog -l "$work/source/debian/changelog" -S Version)" = "$version"
fi
