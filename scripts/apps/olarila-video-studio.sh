#!/bin/bash
# Olarila Video Studio
# Full-featured video editing suite

CONFIG_DIR="$HOME/.config/olarila/video-studio"
PROJECTS_DIR="$HOME/Videos/Olarila Studio"

find_engine() {
    if command -v kdenlive &> /dev/null; then
        echo "kdenlive"
    elif command -v olive-editor &> /dev/null; then
        echo "olive"
    elif command -v openshot &> /dev/null; then
        echo "openshot"
    elif command -v shotcut &> /dev/null; then
        echo "shotcut"
    elif command -v davinci-resolve &> /dev/null; then
        echo "davinci"
    else
        echo ""
    fi
}

ENGINE=$(find_engine)

if [ -z "$ENGINE" ]; then
    echo "Olarila Video Studio requires a video editor backend."
    echo ""
    echo "Install one of:"
    echo "  olarila-appstore install kdenlive      (Recommended)"
    echo "  olarila-appstore install olive-editor  (Lightweight)"
    echo "  olarila-appstore install openshot      (Beginner-friendly)"
    echo "  olarila-appstore install shotcut       (Versatile)"
    echo "  olarila-appstore install davinci-resolve (Professional)"
    exit 1
fi

mkdir -p "$CONFIG_DIR" "$PROJECTS_DIR"

case "$ENGINE" in
    kdenlive)
        exec kdenlive "$@"
        ;;
    olive)
        exec olive-editor "$@"
        ;;
    openshot)
        exec openshot "$@"
        ;;
    shotcut)
        exec shotcut "$@"
        ;;
    davinci)
        exec davinci-resolve "$@"
        ;;
esac
