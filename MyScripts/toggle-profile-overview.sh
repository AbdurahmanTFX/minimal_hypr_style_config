#!/bin/bash
# toggle-profile-overview.sh — profile-overview снова обычное
# toplevel-окно (см. layer_window.cpp: xdg_toplevel), title
# "profile-overview", видно в hyprctl clients -j.

source ~/.config/hypr/MyScripts/config.sh
init_storage

_dispatch() {
    hyprctl dispatch "$1"
}

CUR_WS=$(hyprctl activeworkspace -j 2>/dev/null | jq -r '.id // 1')
BASE=$(base_ws_of $CUR_WS)
PROF=$(profile_of $CUR_WS)

visible=$(panel_state title profile-overview)
# На ленте (RIBBON_WS) профилей нет: панель не открываем, закрыть можно.
if is_ribbon "$CUR_WS" && [ "$visible" != "visible" ]; then exit 0; fi

# Открываем только если нет другой панели; закрывать всегда можно
if [ "$visible" != "visible" ] && other_panel_open "profile-overview"; then
    exit 0
fi

case $visible in
    visible)
        _dispatch 'hl.dsp.window.move({ workspace = "special:profiles", window = "title:profile-overview", follow = false })'
        _dispatch 'hl.dsp.submap("reset")'
        ;;
    hidden)
        # Быстрый путь: процесс жив, просто показываем и обновляем
        capture_ws $BASE $PROF
        _dispatch 'hl.dsp.window.move({ workspace = "e+0", window = "title:profile-overview", follow = false })'
        _dispatch 'hl.dsp.focus({ window = "title:profile-overview" })'
        _dispatch 'hl.dsp.submap("profile-overview")'
        touch "$POV_RELOAD_FLAG" 2>/dev/null
        ;;
    missing)
        # Медленный путь: первый запуск или процесс погиб
        _dispatch 'hl.dsp.window.close({ window = "title:profile-overview" })' 2>/dev/null
        capture_ws $BASE $PROF
        ~/.config/hypr/profile-overview "$CUR_WS" &
        found=0
        for i in $(seq 1 40); do
            sleep 0.05
            if [ "$(panel_state title profile-overview)" != missing ]; then
                found=1
                break
            fi
        done
        if [ "$found" -eq 1 ]; then
            _dispatch 'hl.dsp.window.move({ workspace = "e+0", window = "title:profile-overview", follow = false })'
            _dispatch 'hl.dsp.focus({ window = "title:profile-overview" })'
            _dispatch 'hl.dsp.submap("profile-overview")'
        fi
        ;;
esac
