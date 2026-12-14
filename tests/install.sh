#!/usr/bin/env bash
set -euo pipefail
src=$(cd "$(dirname "$0")/.." && pwd)
temp=$(mktemp -d)
trap 'rm -rf -- "$temp"' EXIT
export HOME="$temp/new user"
mkdir -p "$HOME/.config/hypr" "$temp/source copy"
cp -R "$src"/{tahoe,themes,shell,windows.lua,LICENSE} "$temp/source copy/"
cd "$temp"
chmod -x "$temp/source copy/tahoe" "$temp/source copy/themes/app"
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
if compgen -G "$HOME/.config/.arch-tahoe.*" >/dev/null; then exit 1; fi
umask 022
for mode in dark light; do
    QSB=/nonexistent run "$mode"
    [[ ! -e "$dest/.effects" ]]
    [[ $(stat -c %a "$dest") == 700 && -x "$dest/tahoe" && -x "$dest/themes/app" ]]
    [[ $(run app bash -c umask) == 0022 ]]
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
cat > bin/qs <<'QS'
#!/usr/bin/env bash
[[ $# == 3 && $1 == --no-duplicate && $2 == -p && $3 == "$HOME/.config/arch-tahoe/shell" ]] || exit 1
echo "$TAHOE_MODE $TAHOE_EFFECTS"
QS
chmod +x bin/qs
[[ $(PATH="$temp/bin:$PATH" run run) == "MacDark 0" ]]
run remove
QSB=/bin/true run light
[[ ! -e "$dest/.effects" ]]
run remove
export QSB="$temp/bin/mock qsb"
printf '%s\n' '#!/bin/sh' 'test -s "$5" && echo compiled > "$4"' > "$QSB"
chmod +x "$QSB"
run light
[[ $(PATH="$temp/bin:$PATH" run run) == "MacLight 1" ]]
for shader in "$dest"/shell/shaders/*.{vert,frag}; do [[ -s "$shader.qsb" ]]; done
echo 'OK install'
