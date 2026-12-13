#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PLUGIN_DIR="$ROOT_DIR/kindlepet.koplugin"
DIST_DIR="$ROOT_DIR/dist"
ARCHIVE_PATH="$DIST_DIR/kindlepet.koplugin.zip"

if [ ! -f "$PLUGIN_DIR/_meta.lua" ]; then
    echo "Error: missing $PLUGIN_DIR/_meta.lua" >&2
    exit 1
fi

VERSION=$(sed -n 's/.*version[[:space:]]*=[[:space:]]*"\([^"]*\)".*/\1/p' "$PLUGIN_DIR/_meta.lua" | head -n1)
VERSION="${VERSION:-dev}"

mkdir -p "$DIST_DIR"
rm -f "$ARCHIVE_PATH"

(
    cd "$ROOT_DIR"
    if command -v zip >/dev/null 2>&1; then
        zip -r "$ARCHIVE_PATH" kindlepet.koplugin \
            -x "*/__pycache__/*" "*.pyc" "*/.DS_Store" "*~"
    else
        python3 - "$ROOT_DIR" "$ARCHIVE_PATH" <<'PY'
import sys, zipfile
from pathlib import Path

root = Path(sys.argv[1])
out_zip = Path(sys.argv[2])
plugin_root = root / "kindlepet.koplugin"
with zipfile.ZipFile(out_zip, "w", compression=zipfile.ZIP_DEFLATED) as zf:
    for path in sorted(plugin_root.rglob("*")):
        if path.is_dir():
            continue
        if "__pycache__" in path.parts or path.suffix == ".pyc" or path.name == ".DS_Store" or path.name.endswith("~"):
            continue
        zf.write(path, path.relative_to(root).as_posix())
PY
    fi
)

python3 - "$ARCHIVE_PATH" <<'PY'
import sys, zipfile

archive = sys.argv[1]
required = {
    "kindlepet.koplugin/_meta.lua",
    "kindlepet.koplugin/main.lua",
    "kindlepet.koplugin/bookshelf_modules/kindlepet.lua",
    "kindlepet.koplugin/assets/sprites/tamagotchi_shell.png",
}
with zipfile.ZipFile(archive, "r") as zf:
    names = set(zf.namelist())
missing = sorted(required - names)
if missing:
    print("Missing required archive entries:", missing, file=sys.stderr)
    sys.exit(1)
print(f"Verified {archive} ({len(names)} entries)")
PY

echo "Packaged KindlePet v$VERSION -> $ARCHIVE_PATH"
