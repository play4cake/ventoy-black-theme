#!/usr/bin/env bash
# EN: Tests of apply-ventoy-theme.sh on plain folders and a fake lsblk. No real disk is touched.
# RU: Тесты apply-ventoy-theme.sh на обычных папках и поддельном lsblk. Настоящие диски не трогаются.
set -uo pipefail
HERE=$(cd "$(dirname "$0")/.." && pwd)
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
export THEME_LANG=en HOME="$W/home" XDG_DATA_HOME="$W/home/share"
unset DISPLAY WAYLAND_DISPLAY
bad=0
ok() { local name=$1; shift; if "$@" >"$W/log" 2>&1; then echo "ok   $name"; else echo "FAIL $name"; cat "$W/log"; bad=1; fi; }
# shellcheck disable=SC2329
fails() { ! "$@"; }
# shellcheck disable=SC2329  # called through ok · вызывается через ok
says() { local text=$1 out; shift; out=$("$@" 2>&1); [[ $out == *"$text"* ]]; }
RUN="$HERE/apply-ventoy-theme.sh"
mkdir -p "$W/new" "$W/диск с пробелом/ventoy" "$W/broken/ventoy" "$W/one" "$W/two" "$W/bin"
echo '{"control":[{"VTOY_DEFAULT_MENU_MODE":"1"}],"theme":{"file":"/old/theme.txt"},"menu_alias":[{"image":"/a.iso","alias":"Мой & образ"}]}' > "$W/диск с пробелом/ventoy/ventoy.json"
echo '{broken' > "$W/broken/ventoy/ventoy.json"
echo iso > "$W/new/a.iso"

ok "new stick" "$RUN" "$W/new"
ok "theme copied" diff -r "$HERE/p4c-black" "$W/new/ventoy/p4c-black"
ok "every file named in ventoy.json exists" python3 - "$W/new" <<'PYEOF'
import json, os, sys
t = json.load(open(sys.argv[1] + "/ventoy/ventoy.json"))["theme"]
missing = [p for p in [t["file"]] + t["fonts"] if not os.path.isfile(sys.argv[1] + p)]
sys.exit(str(missing) if missing else 0)
PYEOF
ok "ISO untouched" grep -qx iso "$W/new/a.iso"
ok "existing settings" "$RUN" "$W/диск с пробелом"
ok "second run" "$RUN" "$W/диск с пробелом"
ok "other settings kept, theme replaced" python3 - "$W/диск с пробелом/ventoy/ventoy.json" <<'PYEOF'
import json, sys
c = json.load(open(sys.argv[1], encoding="utf-8"))
assert c["control"] == [{"VTOY_DEFAULT_MENU_MODE": "1"}]
assert c["menu_alias"][0]["alias"] == "Мой & образ"
assert "p4c-black" in c["theme"]["file"]
PYEOF
ok "damaged ventoy.json is refused" says "damaged" "$RUN" "$W/broken"
ok "and left as it was" test "$(cat "$W/broken/ventoy/ventoy.json")" = "{broken" -a ! -e "$W/broken/ventoy/p4c-black"
ok "no such folder" says "No such folder" "$RUN" "$W/none"
ok "unknown option" fails "$RUN" --wrong
ok "theme name with a path is refused" says "Wrong theme name" "$RUN" --theme ../x "$W/new"
ok "unknown theme" says "No such theme" "$RUN" --theme nothing "$W/new"
ok "Russian messages" says "Нет такой папки" env THEME_LANG=ru "$RUN" "$W/none"
ok "help in English" says "find the stick" "$RUN" --help
ok "help in Russian" says "найти флешку" env THEME_LANG=ru "$RUN" --help
ok "help has one language" fails says "флешку" "$RUN" --help
ok "help has no code" fails says "set -euo" env THEME_LANG=ru "$RUN" --help
ok "shortcut" "$RUN" --shortcut
ok "shortcut has the path" grep -qF "apply-ventoy-theme.sh\" --theme p4c-black" "$XDG_DATA_HOME/applications/ventoy-theme.desktop"

cat > "$W/bin/lsblk" <<LSBLK
#!/bin/sh
cat "$W/lsblk.json"
LSBLK
chmod +x "$W/bin/lsblk"; export PATH="$W/bin:$PATH"
stick() { printf '{"path":"/dev/%s","type":"disk","label":null,"size":"32G","model":"%s","mountpoint":null,"children":[{"path":"/dev/%s1","label":"%s","size":"32G","mountpoint":"%s"},{"path":"/dev/%s2","label":"%s","size":"32M","mountpoint":null}]}' "$1" "$2" "$1" "$3" "$4" "$1" "$5"; }
printf '{"blockdevices":[%s]}' "$(stick sda "System disk" root / swap)" > "$W/lsblk.json"
ok "ordinary disk is not a stick" says "No Ventoy stick found" "$RUN"
printf '{"blockdevices":[%s,%s,%s]}' "$(stick sda "System disk" root / swap)" "$(stick sdb "Stick One" Ventoy "$W/one" VTOYEFI)" "$(stick sdc "Stick Two" ISO "$W/two" VTOYEFI)" > "$W/lsblk.json"
# shellcheck disable=SC2329
choose() { echo "$1" | "$RUN"; }
ok "wrong number" says "No such number" choose 3
ok "second of two sticks" choose 2
ok "only the second got it" test ! -e "$W/one/ventoy" -a -d "$W/two/ventoy/p4c-black"
ok "--all" "$RUN" --all
ok "both have it" test -d "$W/one/ventoy/p4c-black" -a -d "$W/two/ventoy/p4c-black"
[ $bad = 0 ] && echo "all passed"
exit $bad
