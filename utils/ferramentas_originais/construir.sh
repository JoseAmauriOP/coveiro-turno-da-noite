#!/usr/bin/env bash
# Atualiza a arte do jogo.
#   ./ferramentas/construir.sh                 -> processa arte/bruto, refaz atlas do tileset e reimporta
#   ./ferramentas/construir.sh --refazer-arena -> idem + remonta cenas/arena.tscn a partir do mapa em texto
#                                                 (APAGA edições feitas na arena pelo editor!)
set -e
cd "$(dirname "$0")/.."
GODOT="${GODOT:-$HOME/Downloads/Godot_v4.7.1-stable_linux.x86_64}"

"$GODOT" --headless --path . -s ferramentas/gerar_placeholders.gd   # só cria o que estiver faltando
"$GODOT" --headless --path . -s ferramentas/processar_arte.gd       # arte/bruto/*.png -> arte/*.png
"$GODOT" --headless --path . -s ferramentas/gerar_tileset.gd -- --atlas
"$GODOT" --headless --path . --import
if [ ! -f tileset/tileset.tres ]; then
  "$GODOT" --headless --path . -s ferramentas/gerar_tileset.gd -- --tres
fi
if [ "$1" = "--refazer-arena" ] || [ ! -f cenas/arena.tscn ]; then
  "$GODOT" --headless --path . --import
  "$GODOT" --headless --path . res://ferramentas/montar_arena.tscn
fi
echo "Pronto! Abra o projeto no Godot."
