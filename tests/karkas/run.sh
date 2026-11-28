#!/bin/bash
# run.sh — проверки конфига, [test] command в karkas.toml. Karkas запускает его из
# корня после сборки (make -C MyScripts all); можно и руками: tests/karkas/run.sh
#
# 1. Синтаксис: bash -n всех скриптов, luac -p hyprland.lua, разбор audio-parse.py.
# 2. Каждый скрипт, который зовут hyprland.lua, dunstrc, hypridle.conf и программы,
#    существует и исполняемый.
# 3. Все шесть программ собраны.
# 4. Тесты фич: tests/karkas/test-*.sh и файлы из KK_TEST_FILES (тесты тикета).
#    Каждый работает в песочнице lib.sh и ничего не трогает в живой сессии.

cd "$(dirname "$0")/../.." || exit 1
fail=0
ok()  { printf 'ok    %s\n' "$1"; }
bad() { printf 'FAIL  %s\n' "$1"; fail=1; }

# 1. Синтаксис
n=0
for f in MyScripts/*.sh tests/karkas/*.sh; do
    if out=$(bash -n "$f" 2>&1); then n=$((n + 1)); else bad "bash -n $f: $out"; fi
done
ok "bash -n: $n скриптов"
if out=$(luac -p -- hyprland.lua 2>&1); then ok "luac -p hyprland.lua"; else bad "luac: $out"; fi
if out=$(python3 -I -c 'import ast, sys; ast.parse(open(sys.argv[1]).read())' audio-parse.py 2>&1); then
    ok "audio-parse.py разбирается"
else
    bad "audio-parse.py: $out"
fi

# 2. Пути к скриптам
missing=0
while read -r p; do
    f=${p#\~/.config/hypr/}
    if [[ ! -x $f ]]; then bad "нет исполняемого $f (на него ссылается конфиг)"; missing=1; fi
done < <(grep -ohE '~/\.config/hypr/MyScripts/[A-Za-z0-9_.-]+\.sh' \
             hyprland.lua dunst/dunstrc hypridle.conf MyScripts/*.cpp MyScripts/overview/src/*.cpp MyScripts/*.sh |
         sort -u)
[[ $missing == 0 ]] && ok "все скрипты, на которые ссылается конфиг, на месте"

# 3. Программы
built=1
for b in MyScripts/build/dashboard MyScripts/build/bt-popup MyScripts/build/wifi-popup \
         MyScripts/overview/ws-overview MyScripts/overview/profile-overview MyScripts/overview/hidden-apps-view; do
    [[ -x $b ]] || { bad "не собрано: $b (make -C MyScripts all)"; built=0; }
done
[[ $built == 1 ]] && ok "шесть программ собраны"

# 4. Тесты фич
declare -A seen
tests=()
for t in tests/karkas/test-*.sh ${KK_TEST_FILES:-}; do
    [[ -f $t && -z ${seen[$t]:-} ]] || continue
    seen[$t]=1
    tests+=("$t")
done
for t in "${tests[@]}"; do
    echo "--- $t"
    if ! timeout 60 bash "$t"; then bad "$t"; fi
done

echo
if [[ $fail == 0 ]]; then echo "все проверки прошли"; else echo "есть ошибки"; fi
exit "$fail"
