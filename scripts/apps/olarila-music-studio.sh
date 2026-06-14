#!/bin/bash
# Olarila Music Studio
# Professional audio/music production app

CONFIG_DIR="$HOME/.config/olarila/music-studio"
PROJECTS_DIR="$HOME/Music/Olarila Studio"

# Dependencies: checks for Daw plugins/backends
find_engine() {
    if command -v audacity &> /dev/null; then
        echo "audacity"
    elif command -v reaper &> /dev/null; then
        echo "reaper"
    elif command -v lmms &> /dev/null; then
        echo "lmms"
    elif command -v ardour &> /dev/null; then
        echo "ardour"
    elif command -v musescore &> /dev/null; then
        echo "musescore"
    else
        echo ""
    fi
}

ENGINE=$(find_engine)

if [ -z "$ENGINE" ]; then
    echo "Olarila Music Studio requires a DAW backend."
    echo ""
    echo "Install one of:"
    echo "  olarila-appstore install audacity   (Audio editing)"
    echo "  olarila-appstore install lmms       (Music production)"
    echo "  olarila-appstore install ardour     (Professional DAW)"
    echo "  olarila-appstore install musescore  (Score writing)"
    echo ""
    echo "Starting mini music player instead..."
    
    # Launch a simple audio player as fallback
    exec olarila-media-player "$@"
fi

mkdir -p "$CONFIG_DIR" "$PROJECTS_DIR"

# Launch the appropriate engine
case "$ENGINE" in
    audacity)
        exec audacity "$@"
        ;;
    reaper)
        exec reaper "$@"
        ;;
    lmms)
        exec lmms "$@"
        ;;
    ardour)
        exec ardour "$@"
        ;;
    musescore)
        exec musescore "$@"
        ;;
esac
