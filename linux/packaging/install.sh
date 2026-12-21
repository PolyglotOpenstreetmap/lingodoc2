#!/bin/sh
# Installs LingoDoc for the current user: the app under ~/.local/opt, a
# launcher in ~/.local/bin and a menu entry. Run from the unpacked folder.
# Remove again with: ./install.sh --uninstall
set -eu

APP_ID=io.github.lingodoc.lingodoc
SRC="$(cd "$(dirname "$0")" && pwd)"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
DEST="$HOME/.local/opt/lingodoc"
BIN="$HOME/.local/bin"
ICON="$DATA/icons/hicolor/256x256/apps/$APP_ID.png"
DESKTOP="$DATA/applications/$APP_ID.desktop"

if [ "${1:-}" = "--uninstall" ]; then
  rm -rf "$DEST"
  rm -f "$BIN/lingodoc" "$ICON" "$DESKTOP"
  echo "LingoDoc removed. Settings remain in $DATA/$APP_ID."
  exit 0
fi

rm -rf "$DEST"
mkdir -p "$DEST" "$BIN" "$(dirname "$ICON")" "$(dirname "$DESKTOP")"
cp -r "$SRC/data" "$SRC/lib" "$SRC/lingodoc" "$DEST/"
ln -sf "$DEST/lingodoc" "$BIN/lingodoc"
cp "$SRC/$APP_ID.png" "$ICON"
sed "s|^Exec=.*|Exec=$DEST/lingodoc|" "$SRC/$APP_ID.desktop" > "$DESKTOP"

echo "LingoDoc installed to $DEST."
echo "Start it from the application menu or with: $BIN/lingodoc"
