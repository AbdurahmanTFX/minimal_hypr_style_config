# Корневой CMakeLists.txt нужен Karkas: по нему он видит, что у проекта своя сборка, и собирает
# его командой build_command из karkas.toml, ничего не генерируя. Всё собирает MyScripts/Makefile;
# установка как раньше: make -C MyScripts install
cmake_minimum_required(VERSION 3.14)
project(hypr-config NONE)

add_custom_target(programs ALL
  COMMAND make -C ${CMAKE_CURRENT_SOURCE_DIR}/MyScripts all
  USES_TERMINAL)
