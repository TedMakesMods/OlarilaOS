#!/bin/bash
# OlarilaOS Boot Chime
# Plays a startup sound on boot

# Check if boot chime is enabled
if [ ! -f /etc/olarila/boot-chime.conf ]; then
    echo "Boot chime configuration not found."
    echo "Creating default configuration..."
    
    mkdir -p /etc/olarila
    cat > /etc/olarila/boot-chime.conf << EOF
# OlarilaOS Boot Chime Configuration
# Set to 'yes' to enable boot chime
ENABLED=yes

# Volume (0-100)
VOLUME=70

# Sound file path
SOUND_FILE=/usr/share/olarila/boot-chime.wav
EOF
fi

# Load configuration
source /etc/olarila/boot-chime.conf

# Check if enabled
if [ "$ENABLED" != "yes" ]; then
    echo "Boot chime is disabled."
    exit 0
fi

# Check if sound file exists
if [ ! -f "$SOUND_FILE" ]; then
    echo "Boot chime sound file not found: $SOUND_FILE"
    exit 1
fi

# Check if audio device is available
if ! command -v aplay &> /dev/null; then
    echo "aplay command not found. Installing alsa-utils..."
    apt-get install -y alsa-utils
fi

# Wait for audio system to initialize
sleep 1

# Set volume
amixer set Master $VOLUME% 2>/dev/null || true

# Play boot chime
echo "Playing OlarilaOS boot chime..."
aplay "$SOUND_FILE" 2>/dev/null

echo "Boot chime completed."
