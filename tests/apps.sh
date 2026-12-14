#!/usr/bin/env bash
set -euo pipefail
src=$(cd -- "$(dirname -- "$0")/.." && pwd -P)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export HOME="$tmp/new user"
root="$HOME/portable theme"
mkdir -p "$root"
cp -R "$src/themes" "$root/"
cd "$tmp"
app="$root/themes/app"
export GTK_THEME=original XDG_DATA_DIRS="$tmp/data one:/usr/share"
for mode in MacDark MacLight; do
    bash "$app" "$mode" bash -c '
        [[ $GTK_THEME == "$1" && $XDG_DATA_DIRS == "$2:$3" && $4 == "a b" && $# == 5 && -z $5 ]]
    ' _ "$mode" "$root" "$XDG_DATA_DIRS" "a b" ""
done
[[ $GTK_THEME == original && ! -e "$HOME/.config" ]]
if bash "$app" ../bad true 2>/dev/null; then exit 1; fi
if bash "$app" MacDark 2>/dev/null; then exit 1; fi
cat > kitty <<'KITTY'
#!/usr/bin/env bash
[[ $# == 3 && $1 == --config && $2 == "$HOME/portable theme/themes/MacLight/kitty.conf" && -r $2 && $3 == "a b" ]]
KITTY
chmod +x kitty
bash "$app" MacLight "$tmp/kitty" "a b"
echo 'OK apps'
