#!/bin/bash
# desktop: на ленте (scrolling) Shift+Super+→/← меняют ширину колонки через colresize,
# лента сдвигается и окно растёт дальше края экрана; на столах — прежний window.resize.
# (проверка по тексту hyprland.lua: сам Hyprland в песочнице не запускается).
source "$(dirname "$0")/lib.sh"

CFG="$REPO/hyprland.lua"

check "ribbon_resize проверяет раскладку scrolling" \
    grep -Fq 'ws.tiled_layout == "scrolling"' "$CFG"
check "на ленте шлёт colresize" \
    grep -Fq 'hl.dispatch(hl.dsp.layout(string.format("colresize %+.4f"' "$CFG"
check "плавающее окно и столы — прежний resize" \
    grep -Fq 'hl.dispatch(fallback)' "$CFG"
check "Shift+Super+right: ribbon_resize( 50, ...)" \
    grep -Fq 'hl.bind("SHIFT + " .. mainMod .. " + right", ribbon_resize( 50, hl.dsp.window.resize({ x =  50, y =   0, relative = true })))' "$CFG"
check "Shift+Super+left: ribbon_resize(-50, ...)" \
    grep -Fq 'hl.bind("SHIFT + " .. mainMod .. " + left",  ribbon_resize(-50, hl.dsp.window.resize({ x = -50, y =   0, relative = true })))' "$CFG"

finish
