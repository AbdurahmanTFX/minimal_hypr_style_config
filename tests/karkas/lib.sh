# lib.sh — песочница для тестов конфига (см. HOWTO.md). Тест подключает её первой строкой:
#   source "$(dirname "$0")/lib.sh"
#
# Тест перезапускается в своём пространстве имён: /tmp — пустой tmpfs, HOME и
# XDG_RUNTIME_DIR лежат в нём, Hyprland, Wayland, D-Bus сессии и звук недоступны,
# внешние команды подменены заглушками. Живое состояние сессии (/tmp/hypr-profiles,
# /tmp/hypr-hidden-apps, флаги панелей) тест не видит и не портит.

REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)

if [[ -z ${KK_SANDBOX:-} ]]; then
    self=$(realpath "$0")
    exec unshare --user --map-root-user --mount \
        env KK_SANDBOX=1 bash -c 'mount -t tmpfs tmpfs /tmp && exec bash "$@"' _ "$self" "$@"
fi

export HOME=/tmp/home XDG_RUNTIME_DIR=/tmp/run
unset HYPRLAND_INSTANCE_SIGNATURE WAYLAND_DISPLAY DISPLAY DBUS_SESSION_BUS_ADDRESS PULSE_SERVER
mkdir -p "$HOME/.config/hypr" "$XDG_RUNTIME_DIR" /tmp/stubs /tmp/stub-out /tmp/log
# Скрипты зовут друг друга и config.sh по пути ~/.config/hypr/MyScripts.
ln -s "$REPO/MyScripts" "$HOME/.config/hypr/MyScripts"

# Каждая заглушка дописывает свои аргументы в /tmp/log/<команда> (и «команда аргументы»
# в общий /tmp/log/all, чтобы проверять порядок вызовов) и печатает
# /tmp/stub-out/<команда>.<первый аргумент>, а если такого нет — /tmp/stub-out/<команда>.
STUBS=(hyprctl notify-send grim pactl wpctl paplay brightnessctl systemd-inhibit loginctl
       kitty playerctl awww dunstctl nmcli bluetoothctl swappy hyprshot rofi)
for c in "${STUBS[@]}"; do
    cat > "/tmp/stubs/$c" <<'EOS'
#!/bin/bash
n=${0##*/}
printf '%s\n' "$*" >> "/tmp/log/$n"
printf '%s %s\n' "$n" "$*" >> /tmp/log/all
if   [[ -f /tmp/stub-out/$n.$1 ]]; then cat "/tmp/stub-out/$n.$1"
elif [[ -f /tmp/stub-out/$n ]];    then cat "/tmp/stub-out/$n"
fi
exit 0
EOS
    chmod +x "/tmp/stubs/$c"
done
export PATH="/tmp/stubs:$PATH"

SCRIPTS="$HOME/.config/hypr/MyScripts"

# stub_out hyprctl.activeworkspace '{"id": 8}'  — что заглушка ответит
stub_out() { printf '%s\n' "$2" > "/tmp/stub-out/$1"; }
# calls hyprctl  — все вызовы заглушки, по строке на вызов
calls() { cat "/tmp/log/$1" 2>/dev/null; }
# before 'grim' 'hyprctl dispatch'  — первый вызов, начинающийся с первой строки, был раньше второго
before() {
    awk -v a="$1" -v b="$2" 'index($0, a) == 1 && !ia { ia = NR } index($0, b) == 1 && !ib { ib = NR }
                             END { exit !(ia && ib && ia < ib) }' /tmp/log/all
}

_kk_fail=0
# check "что проверяем" команда арг...  — ok/FAIL и итог в finish
check() {
    local what=$1; shift
    if "$@"; then printf 'ok    %s\n' "$what"
    else printf 'FAIL  %s\n' "$what"; _kk_fail=1
    fi
}
finish() { exit "$_kk_fail"; }
