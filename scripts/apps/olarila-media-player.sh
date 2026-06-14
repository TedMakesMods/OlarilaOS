#!/bin/bash
# Olarila Media Player
# Modern media player for audio and video

CONFIG_DIR="$HOME/.config/olarila/media-player"

find_engine() {
    if command -v mpv &> /dev/null; then
        echo "mpv"
    elif command -v vlc &> /dev/null; then
        echo "vlc"
    elif command -v celluloid &> /dev/null; then
        echo "celluloid"
    elif command -v parole &> /dev/null; then
        echo "parole"
    elif command -v totem &> /dev/null; then
        echo "totem"
    else
        echo ""
    fi
}

ENGINE=$(find_engine)

mkdir -p "$CONFIG_DIR"

# Create mpv config for optimal experience
if [ "$ENGINE" = "mpv" ]; then
    MPV_CONFIG="$CONFIG_DIR/mpv.conf"
    if [ ! -f "$MPV_CONFIG" ]; then
        cat > "$MPV_CONFIG" << EOF
# Olarila Media Player - MPV Configuration
profile=gpu-hq
hwdec=auto
vo=gpu-next
gpu-context=wayland
scale=ewa_lanczossharp
cscale=ewa_lanczossharp
video-sync=display-resample
interpolation
tscale=oversample
audio-device=auto
volume=70
volume-max=200
save-position-on-quit=yes
keep-open=yes
EOF
    fi
    
    exec mpv --config-dir="$CONFIG_DIR" "$@"
elif [ "$ENGINE" = "vlc" ]; then
    exec vlc "$@"
elif [ "$ENGINE" = "celluloid" ]; then
    exec celluloid "$@"
elif [ "$ENGINE" = "parole" ]; then
    exec parole "$@"
elif [ "$ENGINE" = "totem" ]; then
    exec totem "$@"
else
    echo "Olarila Media Player requires MPV, VLC, or another player."
    echo "Install via: olarila-appstore install media-player"
    exit 1
fi
