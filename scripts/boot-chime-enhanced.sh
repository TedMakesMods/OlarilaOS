#!/bin/bash
# OlarilaOS Enhanced Boot Chime
# Plays a startup sound on boot with advanced configuration

set -e

# Default configuration
DEFAULT_ENABLED=yes
DEFAULT_VOLUME=70
DEFAULT_SOUND_FILE=/usr/share/olarila/boot-chime.wav
DEFAULT_DELAY=1
DEFAULT_FADE_IN=0.5
DEFAULT_FADE_OUT=0.3

# Configuration file
CONFIG_FILE="/etc/olarila/boot-chime.conf"

# Log function
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> /var/log/olarila-boot-chime.log
}

# Load configuration
load_config() {
    # Set defaults
    ENABLED=$DEFAULT_ENABLED
    VOLUME=$DEFAULT_VOLUME
    SOUND_FILE=$DEFAULT_SOUND_FILE
    DELAY=$DEFAULT_DELAY
    FADE_IN=$DEFAULT_FADE_IN
    FADE_OUT=$DEFAULT_FADE_OUT
    
    # Load from config file if exists
    if [ -f "$CONFIG_FILE" ]; then
        source "$CONFIG_FILE"
        log "Configuration loaded from $CONFIG_FILE"
    else
        log "Configuration file not found, using defaults"
    fi
}

# Check if boot chime is enabled
check_enabled() {
    if [ "$ENABLED" != "yes" ]; then
        log "Boot chime is disabled"
        exit 0
    fi
}

# Check dependencies
check_dependencies() {
    if ! command -v aplay &> /dev/null; then
        log "aplay command not found. Installing alsa-utils..."
        apt-get install -y alsa-utils
    fi
    
    if ! command -v amixer &> /dev/null; then
        log "amixer command not found. Installing alsa-utils..."
        apt-get install -y alsa-utils
    fi
}

# Wait for audio system
wait_for_audio() {
    log "Waiting for audio system to initialize..."
    sleep "$DELAY"
    
    # Check if audio device is available
    local retries=5
    local count=0
    
    while [ $count -lt $retries ]; do
        if amixer -c 0 info &> /dev/null; then
            log "Audio device ready"
            return 0
        fi
        
        count=$((count + 1))
        sleep 1
    done
    
    log "Audio device not found after $retries attempts"
    return 1
}

# Set volume
set_volume() {
    log "Setting volume to $VOLUME%"
    
    # Set master volume
    amixer set Master $VOLUME% 2>/dev/null || true
    
    # Set PCM volume
    amixer set PCM $VOLUME% 2>/dev/null || true
}

# Play boot chime
play_chime() {
    if [ ! -f "$SOUND_FILE" ]; then
        log "Boot chime sound file not found: $SOUND_FILE"
        return 1
    fi
    
    log "Playing OlarilaOS boot chime..."
    
    # Play the sound with optional fade effects
    aplay "$SOUND_FILE" 2>/dev/null
    
    log "Boot chime completed"
}

# Main function
main() {
    # Create log directory
    mkdir -p /var/log
    
    log "Starting OlarilaOS boot chime..."
    
    load_config
    check_enabled
    check_dependencies
    
    if wait_for_audio; then
        set_volume
        play_chime
    else
        log "Could not initialize audio system"
        exit 1
    fi
    
    log "Boot chime process completed"
}

# Run main function
main
