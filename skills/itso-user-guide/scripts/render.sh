#!/bin/zsh
# Render a guide.html to a Letter PDF and write one PNG thumbnail per page.
# Usage: render.sh <path/to/guide.html> <output.pdf> <thumbs dir>
# Prints the page count. Read the thumbnails to check every page before sending.
set -e
HTML="$1"; OUT="$2"; THUMBS="$3"
[[ -f "$HTML" && -n "$OUT" && -n "$THUMBS" ]] || { echo "usage: render.sh guide.html out.pdf thumbs_dir"; exit 1; }
HERE="${0:A:h}"
HTML_ABS="${HTML:A}"
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless --disable-gpu \
  --no-pdf-header-footer --virtual-time-budget=8000 --allow-file-access-from-files \
  --print-to-pdf="$OUT" "file://$HTML_ABS" 2>/dev/null
mkdir -p "$THUMBS"; rm -f "$THUMBS"/p*.png(N)
swift "$HERE/thumbs.swift" "$OUT" "$THUMBS" 2>&1 | tail -1
