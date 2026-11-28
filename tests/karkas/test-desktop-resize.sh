#!/bin/bash
# desktop: Super+Shift+стрелки меняют размер окна на 50 px (relative = true),
# а не ставят абсолютный размер 50×0 (в Hyprland 0.57 relative по умолчанию false).
source "$(dirname "$0")/lib.sh"

lua="$REPO/hyprland.lua"
for key in right left up down; do
    check "Super+Shift+$key: resize с relative = true" \
        grep -qE "\"SHIFT \+ \" \.\. mainMod \.\. \" \+ $key\".*window\.resize\(\{[^}]*relative = true" "$lua"
done

finish
