# Cubescape v2 (Godot)

Godot 4.8 rewrite of Cubescape (the Zig version lives in `..`; design notes in `../README.md`).

## Godot install
- Binary: `~/.local/opt/godot/Godot_v4.8-stable_linux.x86_64`, symlinked as `godot` in `~/.local/bin`
- Export templates: `~/.local/share/godot/export_templates/4.8.stable/`
- No sudo on this machine; everything is user-local.

## Commands (run from v2/)
- Import / reimport assets (after adding files): `godot --headless --path . --import`
- Screenshot a scene (needs the real display, not --headless):
  `timeout 60 godot --path . --windowed --script res://tools/screenshot.gd -- res://scenes/main.tscn /abs/path/out.png [frames]`
- Run the game: `godot --path .`  ·  open editor: `godot -e --path .`
- Export Linux build: `godot --headless --path . --export-release Linux build/linux/cubescape.x86_64`

## Layout
- `scenes/` .tscn, `scripts/` .gd, `tools/` (dev-only scripts); `build/` and `.godot/` are gitignored.
