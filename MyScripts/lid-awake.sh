#!/bin/bash
# lid-awake.sh — режим "крышка закрыта, а ноут работает".
#
# Пока режим включён, держится блокировка systemd-inhibit (handle-lid-switch),
# и logind не усыпляет ноут при закрытии крышки. sudo не нужен.
# Экран при закрытии крышки гасит сам Hyprland (бинд "switch:on:Lid Switch").
#
#   lid          переключить
#   lid on|off   включить / выключить
#   lid status   показать состояние

pidfile="${XDG_RUNTIME_DIR:-/tmp}/lid-awake.pid"

is_on() {
    [[ -f $pidfile ]] && kill -0 "$(<"$pidfile")" 2>/dev/null
}

say() {
    echo "$1"
    notify-send -t 3000 "Крышка" "$1" 2>/dev/null
}

turn_on() {
    if is_on; then echo "Уже включено"; return; fi
    # Отдельная группа процессов: выключение гасит и systemd-inhibit, и sleep.
    # setsid отвязывает от терминала, поэтому закрытие терминала режим не сбросит.
    setsid bash -c 'echo $$ > "$1"; exec systemd-inhibit --what=handle-lid-switch \
        --who=lid-awake --why="Работа с закрытой крышкой" --mode=block sleep infinity' \
        _ "$pidfile" </dev/null >/dev/null 2>&1 &
    for _ in 1 2 3 4 5 6 7 8 9 10; do
        systemd-inhibit --list --no-legend 2>/dev/null | grep -qw lid-awake && break
        sleep 0.1
    done
    if systemd-inhibit --list --no-legend 2>/dev/null | grep -qw lid-awake; then
        say "Включено: с закрытой крышкой ноут работает дальше"
    else
        say "Не получилось взять блокировку крышки"
        return 1
    fi
}

turn_off() {
    if ! is_on; then rm -f "$pidfile"; echo "Уже выключено"; return; fi
    kill -- -"$(<"$pidfile")" 2>/dev/null
    rm -f "$pidfile"
    say "Выключено: закрытие крышки снова усыпляет ноут"
}

case "${1:-toggle}" in
    on)     turn_on ;;
    off)    turn_off ;;
    status) if is_on; then echo "Включено (крышка не усыпляет)"; else echo "Выключено (крышка усыпляет)"; fi ;;
    toggle) if is_on; then turn_off; else turn_on; fi ;;
    *)      echo "Использование: lid [on|off|status]"; exit 1 ;;
esac
