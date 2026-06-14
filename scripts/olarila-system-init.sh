#!/bin/bash
# OlarilaOS System Initialization
# Runs at system boot to set up the complete OlarilaOS environment

set -e

CONFIG_DIR="$HOME/.config/olarila"
CACHE_DIR="$HOME/.cache/olarila"
LOG_DIR="$HOME/.local/share/olarila/logs"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; CYAN='\033[0;36m'; NC='\033[0m'

init_dirs() {
    mkdir -p "$CONFIG_DIR"/{dock,appstore,control-centre,notifications,settings,code,media-player,music-studio,video-studio,photos,calculator,notes}
    mkdir -p "$CACHE_DIR"/{dock,appstore,control-centre,notifications,settings}
    mkdir -p "$LOG_DIR"
    mkdir -p "$HOME/.local/share/applications"
    mkdir -p "$HOME/.local/bin"
    mkdir -p "$HOME/Documents/Olarila Notes"
    mkdir -p "$HOME/Music/Olarila Studio"
    mkdir -p "$HOME/Videos/Olarila Studio"
    mkdir -p "$HOME/Projects"
}

link_binaries() {
    echo -e "${YELLOW}Linking OlarilaOS binaries...${NC}"
    
    local script_dir="/usr/local/share/olarila/scripts"
    local bin_dir="/usr/local/bin"
    
    if [ -d "$script_dir" ]; then
        # Link all app scripts to bin
        for script in "$script_dir"/apps/*.sh; do
            if [ -f "$script" ]; then
                local name=$(basename "$script" .sh)
                ln -sf "$script" "$bin_dir/$name" 2>/dev/null || true
            fi
        done
        
        # Link system scripts
        for script in "$script_dir"/olarila-*.sh; do
            if [ -f "$script" ]; then
                local name=$(basename "$script" .sh)
                ln -sf "$script" "$bin_dir/$name" 2>/dev/null || true
            fi
        done
    fi
    
    # Also link from user-specific scripts
    local user_script_dir="$HOME/.local/share/olarila/scripts"
    if [ -d "$user_script_dir" ]; then
        for script in "$user_script_dir"/*.sh; do
            if [ -f "$script" ]; then
                local name=$(basename "$script" .sh)
                ln -sf "$script" "$HOME/.local/bin/$name" 2>/dev/null || true
            fi
        done
    fi
}

setup_desktop_entries() {
    echo -e "${YELLOW}Creating desktop entries...${NC}"
    
    local apps_dir="$HOME/.local/share/applications"
    
    # Create desktop entries for all Olarila apps
    declare -A APP_DESKTOP
    APP_DESKTOP["olarila-browser"]="Olarila Web;Internet;🌐"
    APP_DESKTOP["olarila-music-studio"]="Olarila Music Studio;AudioVideo;🎵"
    APP_DESKTOP["olarila-video-studio"]="Olarila Video Studio;AudioVideo;🎬"
    APP_DESKTOP["olarila-code"]="Olarila Code;Development;</>"
    APP_DESKTOP["olarila-media-player"]="Olarila Media Player;AudioVideo;▶"
    APP_DESKTOP["olarila-photos"]="Olarila Photos;Graphics;🖼"
    APP_DESKTOP["olarila-calculator"]="Olarila Calculator;Utility;+"
    APP_DESKTOP["olarila-notes"]="Olarila Notes;Utility;📝"
    APP_DESKTOP["olarila-files"]="Olarila Files;Utility;📁"
    APP_DESKTOP["olarila-settings-gui"]="Olarila Settings;Settings;⚙"
    APP_DESKTOP["olarila-appstore"]="Olarila App Store;System;📦"
    APP_DESKTOP["olarila-terminal"]="Olarila Terminal;System;>_"
    APP_DESKTOP["olarila-control-centre"]="Control Centre;Utility;🎛"
    APP_DESKTOP["olarila-notifications"]="Notifications;Utility;🔔"
    APP_DESKTOP["olarila-mail"]="Olarila Mail;Network;✉"
    APP_DESKTOP["olarila-calendar"]="Olarila Calendar;Office;📅"
    APP_DESKTOP["olarila-draw"]="Olarila Draw;Graphics;✏"
    APP_DESKTOP["olarila-weather"]="Olarila Weather;Utility;🌤"
    APP_DESKTOP["olarila-game-center"]="Olarila Game Center;Game;🎮"
    APP_DESKTOP["olarila-office"]="Olarila Office;Office;📄"
    
    for exec in "${!APP_DESKTOP[@]}"; local IFS=";" read -r name cat icon <<< "${APP_DESKTOP[$exec]}" && {
        local desktop_file="$apps_dir/$exec.desktop"
        if [ ! -f "$desktop_file" ]; then
            cat > "$desktop_file" << EOF
[Desktop Entry]
Version=1.0
Name=$name
Comment=$name for OlarilaOS
Exec=$exec %F
Icon=olarila-$exec
Terminal=false
Type=Application
Categories=$cat;
StartupNotify=true
EOF
        fi
    } done
}

# Ensure PATH includes our binaries
setup_path() {
    local profile_file="$HOME/.profile"
    local path_line='export PATH="$HOME/.local/bin:/usr/local/bin:$PATH"'
    
    if ! grep -q "olarila" "$profile_file" 2>/dev/null; then
        echo "" >> "$profile_file"
        echo "# OlarilaOS PATH" >> "$profile_file"
        echo "$path_line" >> "$profile_file"
    fi
    
    export PATH="$HOME/.local/bin:/usr/local/bin:$PATH"
}

# Start dock if not running
start_dock() {
    if ! pgrep -f "olarila-dock" > /dev/null 2>&1; then
        olarila-dock start 2>/dev/null &
    fi
}

# Apply configured settings
apply_settings() {
    local settings_file="$CONFIG_DIR/settings/settings.conf"
    if [ -f "$settings_file" ]; then
        source "$settings_file" 2>/dev/null || true
    fi
}

# Setup autostart
setup_autostart() {
    local autostart_dir="$HOME/.config/autostart"
    mkdir -p "$autostart_dir"
    
    # Create autostart entries for essential services
    local services=(
        "olarila-dock:Olarila Dock:Utility"
        "olarila-control-centre:Olarila Control Centre:Utility"
        "olarila-notifications:Olarila Notifications:Utility"
    )
    
    for svc in "${services[@]}"; do
        local IFS=":" read -r exec name cat <<< "$svc"
        local desktop_file="$autostart_dir/$exec.desktop"
        if [ ! -f "$desktop_file" ]; then
            cat > "$desktop_file" << EOF
[Desktop Entry]
Type=Application
Name=$name
Exec=$exec
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
Categories=$cat;
EOF
        fi
    done
}

# Greet the user
show_welcome() {
    if [ ! -f "$CONFIG_DIR/.welcome-shown" ]; then
        touch "$CONFIG_DIR/.welcome-shown"
        notify-send "Welcome to OlarilaOS" "Your system is ready. Check the App Store for apps!" -i dialog-information -t 5000
    fi
}

main() {
    echo -e "${BLUE}═══════════════════════════════════════${NC}"
    echo -e "${CYAN}  OlarilaOS System Initialization${NC}"
    echo -e "${BLUE}═══════════════════════════════════════${NC}"
    echo ""
    
    init_dirs
    setup_path
    link_binaries
    setup_desktop_entries
    setup_autostart
    apply_settings
    start_dock
    show_welcome
    
    echo -e "${GREEN}✓ OlarilaOS initialized${NC}"
    echo ""
    echo "  Dock:       olarila-dock"
    echo "  App Store:  olarila-appstore"
    echo "  Settings:   olarila-settings-gui"
    echo "  Terminal:   olarila-terminal"
    echo "  Files:      olarila-files"
}

main "$@"
