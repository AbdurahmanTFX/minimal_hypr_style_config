#!/bin/bash
# workspaces.profiles: номер профиля вне 1-9 ничего не меняет;
# goto N переходит на воркспейс (base - 1) * 3 + N и запоминает профиль стола.
source "$(dirname "$0")/lib.sh"

stub_out hyprctl.activeworkspace '{"id": 5, "name": "5", "monitor": "eDP-1"}'   # стол 2, профиль 2

"$SCRIPTS/profile-switch.sh" goto 12
rc=$?
check "goto 12 завершается с ошибкой" test "$rc" -ne 0
check "goto 12 ничего не диспатчит" bash -c '! grep -q dispatch /tmp/log/hyprctl 2>/dev/null'

"$SCRIPTS/profile-switch.sh" goto 3
check "goto 3 переходит на воркспейс 6" grep -q 'focus({ workspace = 6 })' /tmp/log/hyprctl
check "профиль стола 2 запомнен как 3" grep -qx 'ws_2=3' /tmp/hypr-profiles
check "снимок сделан до перехода" before 'grim ' 'hyprctl dispatch'

finish
