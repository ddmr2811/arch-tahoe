#!/usr/bin/env bash
set -euo pipefail
src=$(cd "$(dirname "$0")/.." && pwd)
temp=$(mktemp -d)
trap 'rm -rf -- "$temp"' EXIT
export HOME="$temp/new user"
mkdir -p "$HOME/.config/hypr" "$temp/source copy"
cp -R "$src"/{tahoe,themes,shell,windows.lua,LICENSE} "$temp/source copy/"
cd "$temp"
run() { bash "$temp/source copy/tahoe" "$@"; }
dest="$HOME/.config/arch-tahoe"
echo original > "$HOME/.config/hypr/hyprland.lua"
mkdir "$dest"
if run light || run remove; then exit 1; fi
rmdir "$dest"
ln -s "$HOME/.config/hypr" "$dest"
if run dark || run remove; then exit 1; fi
unlink "$dest"
mkdir bin
printf '#!/bin/sh\nexit 1\n' > bin/cp
chmod +x bin/cp
if PATH="$temp/bin:$PATH" run dark; then exit 1; fi
[[ ! -e "$dest" ]]
for mode in dark light; do
    QSB=/nonexistent run "$mode"
    [[ ! -e "$dest/.effects" ]]
    [[ $(run app printenv GTK_THEME) == Mac${mode^} ]]
    [[ $(<"$dest/mode") == Mac${mode^} ]]
    diff -r "$src/shell" "$dest/shell"
    echo '["kitty"]' > "$dest/shell/pinned.json"
    if run light; then exit 1; fi
    run remove
    [[ ! -e "$dest" ]]
done
copies=("$HOME"/.config/arch-tahoe.backup.*/arch-tahoe/shell/pinned.json)
[[ ${#copies[@]} == 2 ]]
for f in "${copies[@]}"; do [[ $(<"$f") == '["kitty"]' ]]; done
[[ $(<"$HOME/.config/hypr/hyprland.lua") == original ]]
export QSB="$temp/bin/fail"
printf '#!/bin/sh\nexit 1\n' > "$QSB"
chmod +x "$QSB"
run dark
[[ ! -e "$dest/.effects" && -s "$dest/shell/shell.qml" ]]
echo 'OK install'
