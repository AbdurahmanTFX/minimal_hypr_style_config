#!/bin/bash
# workspaces.nav: перед переходом между столами ставится сдвиг slide, на ленту и с неё — slidevert,
# со скоростями из hyprctl animations; листание ленты стиль не трогает.
# Номер воркспейса = (стол - 1) * 3 + профиль, поэтому Hyprland сам выбирает верную сторону.
source "$(dirname "$0")/lib.sh"

ws() { stub_out hyprctl.activeworkspace "{\"id\": $1, \"name\": \"$1\", \"monitor\": \"eDP-1\"}"; }
reset_log() { sleep 0.3; rm -f /tmp/log/*; }   # 0.3 с: возврат к fade прошлого шага приходит в фоне
stub_out hyprctl.animations '[[
 {"name":"workspacesIn","overridden":true,"bezier":"almostLinear","enabled":true,"speed":1.21,"style":"fade"},
 {"name":"workspaces","overridden":true,"bezier":"almostLinear","enabled":true,"speed":1.94,"style":"fade"},
 {"name":"workspacesOut","overridden":true,"bezier":"almostLinear","enabled":true,"speed":1.94,"style":"fade"},
 {"name":"windows","overridden":true,"bezier":"easeOutQuint","enabled":true,"speed":4.79,"style":""}
], []]'

# Стол 1 профиль 1 = 1 → вправо: стол 2 профиль 1 = 4
ws 1
"$SCRIPTS/ws-navigate.sh" right
check "right: сдвиг slide ставится до перехода" before 'hyprctl eval hl.animation' 'hyprctl dispatch'
check "right: стиль slide у трёх листьев" bash -c '[ "$(grep "^eval" /tmp/log/hyprctl | head -1 | grep -o "style = \"slide\"" | wc -l)" -eq 3 ]'
check "right: скорость workspacesIn взята из hyprctl animations" grep -q 'leaf = "workspacesIn", enabled = true, speed = 1.21, bezier = "almostLinear", style = "slide"' /tmp/log/hyprctl
check "right: окна (windows) не трогаются" bash -c '! grep -q "leaf = \"windows\"" /tmp/log/hyprctl'
sleep 0.3
check "right: после перехода стиль снова fade" grep -q 'style = "fade"' /tmp/log/hyprctl

reset_log; ws 4
"$SCRIPTS/ws-navigate.sh" down
check "down: сдвиг slidevert до перехода на ленту" before 'hyprctl eval hl.animation' 'hyprctl dispatch'
check "down: стиль slidevert" bash -c 'grep "^eval" /tmp/log/hyprctl | head -1 | grep -q "style = \"slidevert\""'

reset_log; ws 100; echo 4 > /tmp/hypr-ribbon-from
"$SCRIPTS/ws-navigate.sh" up
check "up: с ленты тоже slidevert" bash -c 'grep "^eval" /tmp/log/hyprctl | head -1 | grep -q "style = \"slidevert\""'
check "up: возврат на 4" grep -q 'focus({ workspace = 4 })' /tmp/log/hyprctl

reset_log; ws 100
"$SCRIPTS/ws-navigate.sh" right
check "листание ленты не ставит сдвиг" bash -c '! grep -q "style = \"slide" /tmp/log/hyprctl'

reset_log; ws 7
"$SCRIPTS/ws-navigate.sh" right
check "край справа: ни сдвига, ни перехода" bash -c '! grep -q "^eval\|focus({ workspace" /tmp/log/hyprctl'

finish
