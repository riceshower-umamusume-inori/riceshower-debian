#!/bin/sh
set -eu

python3 - <<'PY'
import tomllib
from pathlib import Path

noctalia = tomllib.loads(Path("dotfiles/files/noctalia/config.toml").read_text())
umbriel = tomllib.loads(Path("dotfiles/files/umbriel/config.toml").read_text())
display = tomllib.loads(Path("dotfiles/files/umbriel/display.toml").read_text())

keybinds = noctalia.get("keybinds", {})
required = {
    "validate": ["return", "kp_enter"],
    "cancel": ["escape"],
    "tab_next": ["tab"],
    "tab_previous": ["shift+tab", "iso_left_tab"],
    "category_next": ["ctrl+tab"],
}
for key, value in required.items():
    if keybinds.get(key) != value:
        raise SystemExit(f"Noctalia keybind {key} missing or changed")

if not umbriel.get("keybinds"):
    raise SystemExit("Umbriel global keybinds are missing")
if not display.get("output"):
    raise SystemExit("Umbriel display output configuration is missing")

print("Noctalia, Umbriel keybind and display TOML checks passed")
PY
