# Тесты конфига

`tests/karkas/run.sh` — команда тестов Karkas (`[test] command` в `karkas.toml`).
Она проверяет синтаксис скриптов и `hyprland.lua`, пути к скриптам и собранные
программы, а потом запускает каждый `tests/karkas/test-*.sh` и файлы из
`KK_TEST_FILES`.

## Как написать тест фичи

Один файл `tests/karkas/test-<блок>-<что>.sh` на одну проверяемую фичу. Образец:
`test-profiles-goto.sh`.

```bash
#!/bin/bash
# <блок>: <какую гарантию (inv) карточки проверяет тест>
source "$(dirname "$0")/lib.sh"

stub_out hyprctl.activeworkspace '{"id": 8, "name": "8", "monitor": "eDP-1"}'
"$SCRIPTS/profile-switch.sh" goto 3
check "переход на воркспейс 14" grep -q 'focus({ workspace = 14 })' /tmp/log/hyprctl
finish
```

- `source lib.sh` первой строкой. Тест перезапускается в своём пространстве имён:
  `/tmp` пустой, `HOME=/tmp/home`, Hyprland, Wayland, D-Bus сессии и звук
  недоступны. Скрипты лежат в `$SCRIPTS` (это `~/.config/hypr/MyScripts`
  песочницы, ссылка на настоящие).
- Внешние команды (`hyprctl`, `notify-send`, `grim`, `pactl`, `wpctl`, `paplay`,
  `brightnessctl`, `systemd-inhibit`, `loginctl`, `kitty`, `playerctl`, `awww`,
  `dunstctl`, `nmcli`, `bluetoothctl`, `swappy`, `hyprshot`, `rofi`) — заглушки.
  Каждая пишет свои аргументы в `/tmp/log/<команда>` и строку
  «команда аргументы» в `/tmp/log/all`.
- Ответ заглушки: `stub_out <команда>.<первый аргумент> '<текст>'` или
  `stub_out <команда> '<текст>'` для любого вызова.
- Проверки: `check "что проверяем" команда арг...`, порядок вызовов:
  `before 'grim ' 'hyprctl dispatch'`, в конце `finish`.
- Скрипт зовёт команду, которой нет в списке? Добавь её в `STUBS` в `lib.sh`.
  Настоящие `systemd-inhibit` и `loginctl` достают до системной шины даже из
  песочницы, поэтому они в списке обязательно.
- Программы на FTXUI (dashboard, popups) гоняются под Python `pty` с тем же
  `HOME`: FTXUI первые секунды без настоящего терминала теряет клавиши, поэтому
  клавишу повторяют, пока экран не ответит, а байты pty копят до декодирования.
- Панели на Cairo (ws-overview, profile-overview, hidden-apps-view) и сам
  Hyprland в тесте не запускаются: им нужен живой композитор. Их логику проверяют
  через скрипты, которые их зовут, и через файлы состояния.

## Чего тест не делает

- Не трогает настоящий экран, звук, заметки, панели и живое состояние в `/tmp`.
- Не зовёт `hl.dsp.*` с придуманными аргументами: они не проверяются, неверный
  `dpms` однажды выключил экран.
- Не ставит программы (`make install`) и не останавливает панели.
