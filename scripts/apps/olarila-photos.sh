#!/bin/bash
# Olarila Photos - Photo management and editing

CONFIG_DIR="$HOME/.config/olarila/photos"

find_engine() {
    if command -v gimp &> /dev/null; then echo "gimp"
    elif command -v darktable &> /dev/null; then echo "darktable"
    elif command -v rawtherapee &> /dev/null; then echo "rawtherapee"
    elif command -v geeqie &> /dev/null; then echo "geeqie"
    elif command -v eog &> /dev/null; then echo "eog"
    elif command -v shotwell &> /dev/null; then echo "shotwell"
    elif command -v krita &> /dev/null; then echo "krita"
    else echo ""; fi
}

ENGINE=$(find_engine)
mkdir -p "$CONFIG_DIR"

if [ -n "$ENGINE" ]; then
    exec "$ENGINE" "$@"
else
    echo "Olarila Photos requires an image editor."
    echo "Install: olarila-appstore install gimp"
    echo "     or: olarila-appstore install darktable"
    exit 1
fi
