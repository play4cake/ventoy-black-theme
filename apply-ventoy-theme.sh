#!/usr/bin/env bash
# EN: Puts a black theme on a Ventoy USB stick.
#   ./apply-ventoy-theme.sh                      find the stick and install the theme
#   ./apply-ventoy-theme.sh --all                all connected Ventoy sticks, no questions
#   ./apply-ventoy-theme.sh /media/user/Ventoy   a folder you name
#   ./apply-ventoy-theme.sh --theme NAME ...     another theme folder next to this script
#   ./apply-ventoy-theme.sh --shortcut           add an entry to the applications menu
#   No root. A stick is recognised by the VTOYEFI partition, so other disks are left alone.
#   ISO files are not touched. In ventoy.json only the "theme" section changes.
# RU: Ставит чёрную тему на флешку Ventoy.
#   ./apply-ventoy-theme.sh                      найти флешку и поставить тему
#   ./apply-ventoy-theme.sh --all                все подключённые флешки Ventoy, без вопросов
#   ./apply-ventoy-theme.sh /media/user/Ventoy   папка, которую вы указали
#   ./apply-ventoy-theme.sh --theme ИМЯ ...      другая папка с темой рядом со скриптом
#   ./apply-ventoy-theme.sh --shortcut           добавить ярлык в меню приложений
#   Без root. Флешка узнаётся по разделу VTOYEFI, поэтому другие диски не трогаются.
#   ISO не трогаются. В ventoy.json меняется только раздел "theme".
set -euo pipefail

HERE=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
THEME=p4c-black

case "${THEME_LANG:-${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}}" in ru*) RU=1 ;; *) RU=0 ;; esac
tr_() { if [ $RU = 1 ]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }   # usage: tr_ ENGLISH RUSSIAN · вызов: tr_ АНГЛИЙСКИЙ РУССКИЙ
TITLE=$(tr_ "Ventoy theme" "Тема Ventoy")

GUI=0
[ -t 1 ] || { [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ] && command -v zenity >/dev/null && GUI=1; }

finish() {   # usage: finish info|error TEXT · вызов: finish info|error ТЕКСТ
    echo "$2"
    [ $GUI = 0 ] || zenity "--$1" --no-markup --title="$TITLE" --width=420 --text="$2" 2>/dev/null || true
}
die() { finish error "$*" >&2; exit 1; }

# EN: one line per stick: partition<TAB>mount point<TAB>description
#   NAME is required: without it lsblk prints a flat list with no nested partitions
# RU: одна строка на флешку: раздел<TAB>точка подключения<TAB>описание
#   NAME обязателен: без него lsblk выводит плоский список без вложенных разделов
find_sticks() {
    lsblk -J -o NAME,PATH,TYPE,LABEL,SIZE,MODEL,MOUNTPOINT | python3 -c '
import json, sys
def walk(d):
    kids = d.get("children") or []
    if any((k.get("label") or "") == "VTOYEFI" for k in kids):
        data = [k for k in kids if (k.get("label") or "") != "VTOYEFI"]
        if data:
            p = data[0]   # the partition with ISO files always comes first · раздел с ISO всегда первый
            name = " ".join(((d.get("model") or d["path"]) + ", " + d["size"]).split())
            print(p["path"], p.get("mountpoint") or "-", name, sep="\t")
    else:
        for k in kids:
            walk(k)
for d in json.load(sys.stdin)["blockdevices"]:
    walk(d)'
}

apply_to() {   # usage: apply_to ROOT_OF_THE_STICK · вызов: apply_to КОРЕНЬ_ФЛЕШКИ
    local root=$1 dst="$1/ventoy"
    [ -w "$root" ] || { echo "$(tr_ "no write access" "нет прав на запись"): $root" >&2; return 1; }
    mkdir -p "$dst"
    # EN: settings first: if ventoy.json on the stick is damaged, nothing is changed
    # RU: сначала настройки: если ventoy.json на флешке повреждён, ничего не меняется
    RU=$RU python3 - "$HERE/$THEME" "$dst/ventoy.json" <<'PYEOF' || return 1
import json, os, sys
src, dst = sys.argv[1:]
with open(os.path.join(src, "ventoy.json"), encoding="utf-8-sig") as f:
    theme = json.load(f)["theme"]
cfg = {}
if os.path.exists(dst) and os.path.getsize(dst):
    try:
        with open(dst, encoding="utf-8-sig") as f:
            cfg = json.load(f)
        if not isinstance(cfg, dict):
            raise ValueError
    except ValueError:
        sys.exit(("ventoy.json на флешке повреждён, исправьте или удалите его: " if os.environ["RU"] == "1"
                  else "ventoy.json on the stick is damaged, fix or delete it: ") + dst)
cfg["theme"] = theme
with open(dst + ".new", "w", encoding="utf-8") as f:
    json.dump(cfg, f, ensure_ascii=False, indent=4)
    f.write("\n")
PYEOF
    rm -rf "${dst:?}/$THEME.new"
    cp -R --no-preserve=all "$HERE/$THEME" "$dst/$THEME.new"
    diff -r "$HERE/$THEME" "$dst/$THEME.new" >/dev/null || { tr_ "the copy differs from the theme" "копия темы не совпала" >&2; return 1; }
    rm -rf "${dst:?}/$THEME"
    mv "$dst/$THEME.new" "$dst/$THEME"
    mv -f "$dst/ventoy.json.new" "$dst/ventoy.json"
    sync -f "$dst"
}

shortcut() {
    local dir="${XDG_DATA_HOME:-$HOME/.local/share}/applications" path
    path=$(printf '%s' "$HERE/apply-ventoy-theme.sh" | sed 's/[\\"`$]/\\&/g; s/\\/\\\\/g; s/%/%%/g')
    mkdir -p "$dir"
    cat > "$dir/ventoy-theme.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Ventoy: black theme
Name[ru]=Ventoy: чёрная тема
Comment=Put the $THEME theme on a connected Ventoy stick
Comment[ru]=Поставить тему $THEME на подключённую флешку Ventoy
Exec="$path" --theme $THEME
Icon=drive-removable-media-usb
Terminal=false
Categories=System;Utility;
DESKTOP
    finish info "$(tr_ "Shortcut added" "Ярлык добавлен"): $dir/ventoy-theme.desktop"
}

ALL=0; TARGET=; SHORTCUT=0
while [ $# -gt 0 ]; do
    case "$1" in
        --all) ALL=1 ;;
        --theme) [ $# -gt 1 ] || die "$(tr_ "--theme needs a name" "--theme: нужно имя темы")"; THEME=$2; shift ;;
        --shortcut) SHORTCUT=1 ;;
        -h|--help)
            l=EN; [ $RU = 0 ] || l=RU
            awk -v l="$l:" 'NR > 1 && !/^#/ {exit} /^# (EN|RU): / {on = $2 == l; sub(/(EN|RU): /, "")} on {sub(/^# ?/, ""); print}' "$0"
            exit 0 ;;
        -*) die "$(tr_ "Unknown option" "Неизвестный ключ"): $1" ;;
        *) TARGET=$1 ;;
    esac
    shift
done

command -v python3 >/dev/null || die "$(tr_ "python3 is needed." "Нужен python3.")"
[[ $THEME =~ ^[A-Za-z0-9._-]+$ && $THEME != .* ]] || die "$(tr_ "Wrong theme name" "Неверное имя темы"): $THEME"
[ -f "$HERE/$THEME/ventoy.json" ] || die "$(tr_ "No such theme next to the script" "Рядом со скриптом нет темы"): $THEME"
[ $SHORTCUT = 0 ] || { shortcut; exit 0; }

if [ -n "$TARGET" ]; then
    [ -d "$TARGET" ] || die "$(tr_ "No such folder" "Нет такой папки"): $TARGET"
    err=$(apply_to "${TARGET%/}" 2>&1) || die "$(tr_ "Failed" "Не получилось"): $err"
    finish info "$(tr_ "Done, the theme is installed in" "Готово, тема установлена в") $TARGET"
    exit 0
fi

mapfile -t sticks < <(find_sticks)
[ ${#sticks[@]} -gt 0 ] || die "$(tr_ "No Ventoy stick found. Plug it in and try again. If it has no Ventoy yet, install Ventoy first." \
    "Флешка Ventoy не найдена. Вставьте её и запустите ещё раз. Если Ventoy на ней ещё нет, сначала установите его.")"

if [ ${#sticks[@]} -gt 1 ] && [ $ALL = 0 ]; then
    if [ $GUI = 1 ]; then
        rows=()
        for s in "${sticks[@]}"; do IFS=$'\t' read -r p _ n <<<"$s"; rows+=(TRUE "$p" "$n"); done
        pick=$(zenity --list --checklist --title="$TITLE" --width=520 --height=300 \
            --text="$(tr_ "Which sticks should get the theme?" "На какие флешки поставить тему?")" \
            --column="" --column="$(tr_ Partition Раздел)" --column="$(tr_ Stick Флешка)" --separator=$'\n' "${rows[@]}" 2>/dev/null) || exit 0
    else
        tr_ "Several Ventoy sticks found:" "Найдено несколько флешек Ventoy:"; echo
        for i in "${!sticks[@]}"; do IFS=$'\t' read -r p _ n <<<"${sticks[$i]}"; echo "  $((i + 1))) $p  $n"; done
        read -r -p "$(tr_ "Number (Enter for all): " "Номер (Enter — все): ")" num
        if [ -z "$num" ]; then pick=$(printf '%s\n' "${sticks[@]}" | cut -f1)
        elif [[ $num =~ ^[1-9][0-9]*$ ]] && [ "$num" -le ${#sticks[@]} ]; then pick=$(cut -f1 <<<"${sticks[$((num - 1))]}")
        else die "$(tr_ "No such number" "Нет такого номера"): $num"; fi
    fi
    [ -n "$pick" ] || exit 0
    chosen=()
    for s in "${sticks[@]}"; do if grep -qxF "$(cut -f1 <<<"$s")" <<<"$pick"; then chosen+=("$s"); fi; done
    sticks=("${chosen[@]}")
fi

report=; bad=0
for s in "${sticks[@]}"; do
    IFS=$'\t' read -r part mnt name <<<"$s"
    mounted=0
    if [ "$mnt" = - ]; then
        if ! out=$(udisksctl mount -b "$part" 2>&1); then
            report+="✗ $name: $(tr_ "could not be mounted" "не подключилась") ($out)"$'\n'; bad=1; continue
        fi
        mounted=1
        mnt=$(lsblk -no MOUNTPOINT "$part" | head -1)
    fi
    if err=$(apply_to "$mnt" 2>&1); then report+="✓ $name: $(tr_ "theme installed" "тема установлена")"$'\n'
    else report+="✗ $name: $err"$'\n'; bad=1; fi
    [ $mounted = 0 ] || udisksctl unmount -b "$part" >/dev/null 2>&1 || true   # undo only our own mount · отключаем только то, что подключили сами
done
[ $bad = 0 ] || die "${report%$'\n'}"
finish info "${report%$'\n'}

$(tr_ "Eject the stick before you pull it out." "Перед тем как вынуть флешку, нажмите «Извлечь».")"
