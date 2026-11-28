#!/bin/bash
# ws-navigate.sh — навигация по воркспейсам: три стола в ряд сверху (по 3 профиля)
# и лента под ними (воркспейс RIBBON_WS = 100, раскладка scrolling, колонки вправо).
# Номер стола Hyprland = (стол - 1) * 3 + профиль, то есть 1..9 по порядку на экране.
# Лента — не стол: её номер 100 нельзя пропускать через формулу столов.

source ~/.config/hypr/MyScripts/config.sh
init_storage

# Hyprland 0.55+: "hyprctl dispatch <cmd> <args>" не работает под hyprland.lua.
_dispatch() {
    hyprctl dispatch "$1"
}

# Стиль перехода на один раз: скорость и кривую листьев workspaces/workspacesIn/workspacesOut
# берём из hyprctl animations (их задаёт hyprland.lua) и ставим их же с другим style.
# Номера столов идут по порядку на экране, поэтому Hyprland сам выбирает верную сторону сдвига.
anim() {
    local lua
    lua=$(hyprctl animations -j 2>/dev/null | jq -r --arg s "$1" '
        .[0][] | select(.name == "workspaces" or .name == "workspacesIn" or .name == "workspacesOut")
        | "hl.animation({ leaf = \"\(.name)\", enabled = true, speed = \(.speed), bezier = \"\(.bezier)\", style = \"\($s)\" })"' 2>/dev/null | tr '\n' ' ')
    [ -n "$lua" ] && hyprctl eval "$lua" >/dev/null 2>&1
}
# После перехода — снова затухание (стиль читается при старте анимации).
anim_back() { ( sleep 0.15; anim fade ) >/dev/null 2>&1 & }

ACTION=$1

RAW_ID=$(current_ws_id)

# Сначала проверяем ленту; формулы столов считаем только не на ней.
ON_RIBBON=0
BASE=0
COL=0
if is_ribbon "$RAW_ID"; then
    ON_RIBBON=1
else
    BASE=$(base_ws_of $RAW_ID)
    COL=$(( (BASE - 1) % WS_COLS ))
fi

save_cache_profile() {
    local ws=$1 prof=$2
    mkdir -p "$WS_CACHE_DIR"
    echo "$prof" > "$WS_CACHE_DIR/ws_${ws}.profile"
}

goto_ws() {
    local target_base=$1
    # Восстанавливаем сохранённый профиль целевого ws
    local target_prof
    target_prof=$(saved_profile $target_base)
    [ "$target_prof" -lt 1 ] || [ "$target_prof" -gt "$PROFILE_COUNT" ] && target_prof=1
    # Сохранить текущий профиль перед уходом (с ленты сохранять нечего)
    if [ $ON_RIBBON -eq 0 ]; then
        local cur_prof
        cur_prof=$(profile_of $RAW_ID)
        save_profile $BASE $cur_prof
        save_cache_profile $BASE $cur_prof
        capture_ws $BASE $cur_prof
    fi
    # Перейти
    local target_id
    target_id=$(hypr_id_of $target_base $target_prof)
    anim slide
    _dispatch "hl.dsp.focus({ workspace = $target_id })"
    anim_back
    touch "$OV_RELOAD_FLAG" 2>/dev/null || true
}

# Со стола на ленту (down): сохранить профиль стола, запомнить, с какого пришли.
ribbon_enter() {
    local cur_prof
    cur_prof=$(profile_of $RAW_ID)
    save_profile $BASE $cur_prof
    save_cache_profile $BASE $cur_prof
    capture_ws $BASE $cur_prof
    save_ribbon_from $RAW_ID
    anim slidevert
    _dispatch "hl.dsp.focus({ workspace = $RIBBON_WS })"
    anim_back
    touch "$OV_RELOAD_FLAG" 2>/dev/null || true
}

edge_notify() {
    notify-send -t 400 -h string:x-dunst-stack-tag:ws-indicator "Край" "$1"
}

move_win_to_ws() {
    local target_base=$1
    local cur_prof
    cur_prof=$(profile_of $RAW_ID)
    save_profile $BASE $cur_prof
    save_cache_profile $BASE $cur_prof
    local target_prof
    target_prof=$(saved_profile $target_base)
    [ "$target_prof" -lt 1 ] || [ "$target_prof" -gt "$PROFILE_COUNT" ] && target_prof=1
    local target_id
    target_id=$(hypr_id_of $target_base $target_prof)
    anim slide
    _dispatch "hl.dsp.window.move({ workspace = $target_id })"
    anim_back
    touch "$OV_RELOAD_FLAG" 2>/dev/null || true
}

# Окно со стола на ленту (move-down): как move_win_to_ws, но на RIBBON_WS.
move_win_to_ribbon() {
    local cur_prof
    cur_prof=$(profile_of $RAW_ID)
    save_profile $BASE $cur_prof
    save_cache_profile $BASE $cur_prof
    save_ribbon_from $RAW_ID
    anim slidevert
    _dispatch "hl.dsp.window.move({ workspace = $RIBBON_WS })"
    anim_back
    touch "$OV_RELOAD_FLAG" 2>/dev/null || true
}

case "$ACTION" in
    left)
        if [ $ON_RIBBON -eq 1 ]; then
            _dispatch 'hl.dsp.layout("focus l")'
        elif [ $COL -gt 0 ]; then
            goto_ws $((BASE - 1))
        else
            edge_notify "◀ некуда"
        fi ;;
    right)
        if [ $ON_RIBBON -eq 1 ]; then
            _dispatch 'hl.dsp.layout("focus r")'
        elif [ $COL -lt $((WS_COLS - 1)) ]; then
            goto_ws $((BASE + 1))
        else
            edge_notify "▶ некуда"
        fi ;;
    up)
        if [ $ON_RIBBON -eq 1 ]; then
            TARGET=$(ribbon_from)
            anim slidevert
            _dispatch "hl.dsp.focus({ workspace = $TARGET })"
            anim_back
            touch "$OV_RELOAD_FLAG" 2>/dev/null || true
        else
            edge_notify "▲ некуда"
        fi ;;
    down)
        if [ $ON_RIBBON -eq 0 ]; then
            ribbon_enter
        fi ;;

    move-left)
        if [ $ON_RIBBON -eq 1 ]; then
            _dispatch 'hl.dsp.layout("swapcol l")'
        elif [ $COL -gt 0 ]; then
            move_win_to_ws $((BASE - 1))
        fi ;;
    move-right)
        if [ $ON_RIBBON -eq 1 ]; then
            _dispatch 'hl.dsp.layout("swapcol r")'
        elif [ $COL -lt $((WS_COLS - 1)) ]; then
            move_win_to_ws $((BASE + 1))
        fi ;;
    move-up)
        if [ $ON_RIBBON -eq 1 ]; then
            TARGET=$(ribbon_from)
            anim slidevert
            _dispatch "hl.dsp.window.move({ workspace = $TARGET })"
            anim_back
            touch "$OV_RELOAD_FLAG" 2>/dev/null || true
        fi ;;
    move-down)
        if [ $ON_RIBBON -eq 0 ]; then
            move_win_to_ribbon
        fi ;;

    win-left)
        if [ $ON_RIBBON -eq 1 ]; then
            _dispatch 'hl.dsp.layout("consume_or_expel prev")'
        else
            _dispatch "hl.dsp.window.move({ direction = \"left\" })"
        fi ;;
    win-right)
        if [ $ON_RIBBON -eq 1 ]; then
            _dispatch 'hl.dsp.layout("consume_or_expel next")'
        else
            _dispatch "hl.dsp.window.move({ direction = \"right\" })"
        fi ;;
    win-up)
        _dispatch "hl.dsp.window.move({ direction = \"up\" })" ;;
    win-down)
        _dispatch "hl.dsp.window.move({ direction = \"down\" })" ;;

    goto)
        # goto <1-3|100> — перейти к столу или на ленту
        TARGET_BASE="${2:-1}"
        if [ "$TARGET_BASE" -eq "$RIBBON_WS" ]; then
            if [ $ON_RIBBON -eq 0 ]; then
                ribbon_enter
            fi
        elif [ "$TARGET_BASE" -ge 1 ] && [ "$TARGET_BASE" -le "$WS_COUNT" ]; then
            goto_ws "$TARGET_BASE"
        fi
        ;;

    *)
        echo "usage: ws-navigate.sh left|right|up|down|move-left|move-right|move-up|move-down|win-left|win-right|win-up|win-down|goto <1-3|100>" >&2
        exit 1 ;;
esac
