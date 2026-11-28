#!/bin/bash
# desktop: воркспейс 100 — лента с раскладкой scrolling; Ctrl+Super+H/J/K/L шлют win-left/down/up/right
# (проверка по тексту hyprland.lua: сам Hyprland в песочнице не запускается).
source "$(dirname "$0")/lib.sh"

CFG="$REPO/hyprland.lua"

check "правило воркспейса 100 с раскладкой scrolling" \
    grep -Eq 'hl\.workspace_rule\(\{ *workspace = "100",[^}]*layout = "scrolling"' "$CFG"
check "лента въезжает вертикально (slidevert)" \
    grep -Eq 'hl\.workspace_rule\(\{ *workspace = "100",[^}]*animation = "slidevert"' "$CFG"
check "ширина колонки ленты 0.5" grep -Eq 'column_width +=  *0\.5' "$CFG"
check "Ctrl+Super+H шлёт win-left" \
    grep -Fq 'hl.bind("CTRL + " .. mainMod .. " + H", hl.dsp.exec_cmd(navigate .. " win-left"))' "$CFG"
check "Ctrl+Super+J шлёт win-down" \
    grep -Fq 'hl.bind("CTRL + " .. mainMod .. " + J", hl.dsp.exec_cmd(navigate .. " win-down"))' "$CFG"
check "Ctrl+Super+K шлёт win-up" \
    grep -Fq 'hl.bind("CTRL + " .. mainMod .. " + K", hl.dsp.exec_cmd(navigate .. " win-up"))' "$CFG"
check "Ctrl+Super+L шлёт win-right" \
    grep -Fq 'hl.bind("CTRL + " .. mainMod .. " + L", hl.dsp.exec_cmd(navigate .. " win-right"))' "$CFG"

finish
