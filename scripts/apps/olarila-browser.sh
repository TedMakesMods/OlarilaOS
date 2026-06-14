#!/bin/bash
# Olarila Web Browser
# Privacy-focused browser with custom OlarilaOS integration

CONFIG_DIR="$HOME/.config/olarila/browser"
PROFILE_DIR="$HOME/.olarila/browser"

# Check if Firefox/Librewolf is installed and use it as engine
if command -v librewolf &> /dev/null; then
    ENGINE="librewolf"
elif command -v firefox &> /dev/null; then
    ENGINE="firefox"
elif command -v chromium &> /dev/null; then
    ENGINE="chromium"
elif command -v brave-browser &> /dev/null; then
    ENGINE="brave-browser"
else
    echo "Olarila Web requires Firefox, Chromium, or Brave."
    echo "Install via: olarila-appstore install browser"
    exit 1
fi

# Ensure config directory
mkdir -p "$CONFIG_DIR" "$PROFILE_DIR"

# Launch browser with OlarilaOS branding
case "$ENGINE" in
    librewolf)
        librewolf --profile "$PROFILE_DIR" \
            --new-window "https://olarila-os.org/start" \
            "$@"
        ;;
    firefox)
        firefox --profile "$PROFILE_DIR" \
            --new-window "about:home" \
            "$@"
        ;;
    chromium)
        chromium --user-data-dir="$PROFILE_DIR" \
            "https://olarila-os.org/start" \
            "$@"
        ;;
    brave-browser)
        brave-browser --user-data-dir="$PROFILE_DIR" \
            "https://olarila-os.org/start" \
            "$@"
        ;;
esac
