#!/bin/bash
# workspaces.profiles, workspaces.hidden, overview.toggles: на ленте (воркспейс 100) профили,
# скрытие окон и их панели молча ничего не делают; на столах всё работает как раньше.
source "$(dirname "$0")/lib.sh"

ws() { stub_out hyprctl.activeworkspace "{\"id\": $1, \"name\": \"$1\", \"monitor\": \"eDP-1\"}"; }
reset_log() { rm -f /tmp/log/*; }
silent() { ! grep -q dispatch /tmp/log/hyprctl 2>/dev/null && ! test -s /tmp/log/notify-send; }

stub_out hyprctl.activewindow '{"address": "0xabc", "class": "kitty", "title": "kitty"}'
stub_out hyprctl.clients '[]'

for cmd in "goto 5" "altab" "set-altab 4" "move-win 2"; do
    reset_log; ws 100
    "$SCRIPTS/profile-switch.sh" $cmd
    check "profile-switch $cmd на ленте молчит" silent
done
check "на ленте не записан профиль стола" bash -c '! grep -q "^ws_" /tmp/hypr-profiles 2>/dev/null'

for cmd in "hide" "restore-last"; do
    reset_log; ws 100
    "$SCRIPTS/hidden-apps.sh" $cmd
    check "hidden-apps $cmd на ленте молчит" silent
done

for t in toggle-profile-overview.sh toggle-hidden-apps.sh; do
    reset_log; ws 100
    "$SCRIPTS/$t"
    check "$t на ленте не открывает панель" silent
done

# На столе profile-switch работает: стол 1 профиль 1 → goto 3 = (1-1)*3 + 3 = 3
reset_log; ws 1
"$SCRIPTS/profile-switch.sh" goto 3
check "на столе goto 3 переходит на 3" grep -q 'focus({ workspace = 3 })' /tmp/log/hyprctl

finish
