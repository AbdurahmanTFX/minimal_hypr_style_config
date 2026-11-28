#!/bin/bash
# workspaces.nav: вниз со стола — на ленту (воркспейс 100) с запоминанием, вверх с ленты —
# обратно; на ленте влево/вправо листают колонки, окна двигаются сообщениями раскладки.
# Номер воркспейса = (стол - 1) * 3 + профиль.
source "$(dirname "$0")/lib.sh"

ws() { stub_out hyprctl.activeworkspace "{\"id\": $1, \"name\": \"$1\", \"monitor\": \"eDP-1\"}"; }
reset_log() { rm -f /tmp/log/*; }

# Стол 2, профиль 3 = воркспейс (2-1)*3 + 3 = 6
ws 6
"$SCRIPTS/ws-navigate.sh" down
check "down со стола переходит на ленту 100" grep -q 'focus({ workspace = 100 })' /tmp/log/hyprctl
check "запомнено, что пришли с 6" grep -qx 6 /tmp/hypr-ribbon-from
check "профиль стола 2 запомнен как 3" grep -qx 'ws_2=3' /tmp/hypr-profiles

reset_log; ws 100
"$SCRIPTS/ws-navigate.sh" up
check "up с ленты возвращает на 6" grep -q 'focus({ workspace = 6 })' /tmp/log/hyprctl

reset_log; ws 100
"$SCRIPTS/ws-navigate.sh" left
check "left на ленте листает колонку" grep -qF 'hl.dsp.layout("focus l")' /tmp/log/hyprctl
check "left на ленте не меняет воркспейс" bash -c '! grep -q "focus({ workspace" /tmp/log/hyprctl'

reset_log; ws 100
"$SCRIPTS/ws-navigate.sh" down
check "down на ленте ничего не диспатчит" bash -c '! grep -q dispatch /tmp/log/hyprctl 2>/dev/null'
check "down на ленте без уведомлений" bash -c '! test -s /tmp/log/notify-send'

reset_log; ws 100
"$SCRIPTS/ws-navigate.sh" move-right
check "move-right на ленте двигает колонку" grep -qF 'hl.dsp.layout("swapcol r")' /tmp/log/hyprctl

reset_log; ws 100
"$SCRIPTS/ws-navigate.sh" win-left
check "win-left на ленте: consume_or_expel prev" grep -qF 'hl.dsp.layout("consume_or_expel prev")' /tmp/log/hyprctl

reset_log; ws 100
"$SCRIPTS/ws-navigate.sh" move-up
check "move-up с ленты несёт окно на 6" grep -q 'window.move({ workspace = 6 })' /tmp/log/hyprctl

# Без запомненного: вверх — на стол 1 с его сохранённым профилем (стол 1 → профиль 1 → 1)
rm -f /tmp/hypr-ribbon-from; reset_log; ws 100
"$SCRIPTS/ws-navigate.sh" up
check "up без запомненного — на стол 1" grep -q 'focus({ workspace = 1 })' /tmp/log/hyprctl

# Верхний ряд: вверх некуда, стол 3 (воркспейсы 7..9) — правый край
reset_log; ws 3
"$SCRIPTS/ws-navigate.sh" up
check "up на столе — уведомление о крае" grep -q 'некуда' /tmp/log/notify-send
reset_log; ws 7
"$SCRIPTS/ws-navigate.sh" right
check "right со стола 3 не переходит" bash -c '! grep -q "focus({ workspace" /tmp/log/hyprctl'

# Стол 2 профиль 1 = 4 → вправо: стол 3 с профилем 1 = 7, номер больше — сдвиг справа
reset_log; ws 4
"$SCRIPTS/ws-navigate.sh" right
check "right со стола 2 — на стол 3 (профиль 1)" grep -q 'focus({ workspace = 7 })' /tmp/log/hyprctl

# Стол 2 профиль 3 = 6 → влево: стол 1 с профилем 1 = 1, номер меньше — сдвиг слева
reset_log; ws 6
"$SCRIPTS/ws-navigate.sh" left
check "left со стола 2 профиля 3 — на стол 1 (воркспейс 1)" grep -q 'focus({ workspace = 1 })' /tmp/log/hyprctl

finish
