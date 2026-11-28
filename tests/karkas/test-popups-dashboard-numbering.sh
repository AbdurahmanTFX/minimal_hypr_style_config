#!/bin/bash
# popups.dashboard: номер воркспейса Hyprland переводится в стол и профиль по порядку на экране
# (стол = (номер-1)/kProfileCount+1, профиль = (номер-1)%kProfileCount+1). Поведение панели на pty
# здесь не проверяется: это формулы в исходнике, их наличие и вид проверяем.
source "$(dirname "$0")/lib.sh"

dash="$REPO/MyScripts/dashboard.cpp"

check "стол из номера воркспейса: ws_id_ = ((ws_raw - 1) / kProfileCount) + 1" \
    grep -qE 'ws_id_ = \(\(ws_raw - 1\) / kProfileCount\) \+ 1;' "$dash"
check "профиль из номера воркспейса: prof = ((ws_raw - 1) % kProfileCount) + 1" \
    grep -qE 'int prof = \(\(ws_raw - 1\) % kProfileCount\) \+ 1;' "$dash"

finish
