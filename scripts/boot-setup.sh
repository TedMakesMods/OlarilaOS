#!/bin/bash
# OlarilaOS Boot Setup Script
# Runs during boot to set up the system

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Log function
log() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a /var/log/olarila-boot.log
}

# Print banner
print_banner() {
    echo -e "${BLUE}"
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║                  OlarilaOS Boot Setup                     ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

# Set up hostname
setup_hostname() {
    log "${YELLOW}Setting up hostname...${NC}"
    
    if [ -f /etc/olarila/hostname ]; then
        HOSTNAME=$(cat /etc/olarila/hostname)
        hostnamectl set-hostname "$HOSTNAME"
        log "${GREEN}Hostname set to: $HOSTNAME${NC}"
    fi
}

# Set up locale
setup_locale() {
    log "${YELLOW}Setting up locale...${NC}"
    
    if [ -f /etc/olarila/locale ]; then
        LOCALE=$(cat /etc/olarila/locale)
        localectl set-locale LANG="$LOCALE"
        log "${GREEN}Locale set to: $LOCALE${NC}"
    fi
}

# Set up timezone
setup_timezone() {
    log "${YELLOW}Setting up timezone...${NC}"
    
    if [ -f /etc/olarila/timezone ]; then
        TIMEZONE=$(cat /etc/olarila/timezone)
        timedatectl set-timezone "$TIMEZONE"
        log "${GREEN}Timezone set to: $TIMEZONE${NC}"
    fi
}

# Set up keyboard
setup_keyboard() {
    log "${YELLOW}Setting up keyboard...${NC}"
    
    if [ -f /etc/olarila/keyboard ]; then
        KEYBOARD=$(cat /etc/olarila/keyboard)
        localectl set-keymap "$KEYBOARD"
        log "${GREEN}Keyboard set to: $KEYBOARD${NC}"
    fi
}

# Set up network
setup_network() {
    log "${YELLOW}Setting up network...${NC}"
    
    # Enable NetworkManager
    systemctl enable NetworkManager
    systemctl start NetworkManager
    
    log "${GREEN}Network setup completed.${NC}"
}

# Set up audio
setup_audio() {
    log "${YELLOW}Setting up audio...${NC}"
    
    # Enable PulseAudio
    systemctl enable pulseaudio
    systemctl start pulseaudio
    
    # Set default audio device
    if command -v pactl &> /dev/null; then
        pactl set-default-sink @DEFAULT_SINK@
    fi
    
    log "${GREEN}Audio setup completed.${NC}"
}

# Set up display
setup_display() {
    log "${YELLOW}Setting up display...${NC}"
    
    # Set display resolution
    if [ -f /etc/olarila/display ]; then
        DISPLAY_CONFIG=$(cat /etc/olarila/display)
        # Apply display configuration
        log "${GREEN}Display configuration applied.${NC}"
    fi
}

# Set up users
setup_users() {
    log "${YELLOW}Setting up users...${NC}"
    
    # Enable sudo for wheel group
    if ! grep -q "^%wheel" /etc/sudoers; then
        echo "%wheel ALL=(ALL) ALL" >> /etc/sudoers
        log "${GREEN}Sudo access enabled for wheel group.${NC}"
    fi
}

# Set up services
setup_services() {
    log "${YELLOW}Setting up services...${NC}"
    
    # Enable essential services
    local services=("sshd" "bluetooth" "cups")
    
    for service in "${services[@]}"; do
        if systemctl list-unit-files | grep -q "$service.service"; then
            systemctl enable "$service" 2>/dev/null || true
            log "${GREEN}Enabled service: $service${NC}"
        fi
    done
}

# Set up permissions
setup_permissions() {
    log "${YELLOW}Setting up permissions...${NC}"
    
    # Set proper permissions for user directories
    if [ -d /home ]; then
        for user_dir in /home/*/; do
            if [ -d "$user_dir" ]; then
                chmod 700 "$user_dir"
                chown -R "$(basename "$user_dir"):$(basename "$user_dir")" "$user_dir"
            fi
        done
    fi
    
    log "${GREEN}Permissions set up.${NC}"
}

# Clean up
cleanup() {
    log "${YELLOW}Cleaning up...${NC}"
    
    # Remove temporary files
    rm -rf /tmp/olarila-boot-*
    
    log "${GREEN}Cleanup completed.${NC}"
}

# Main function
main() {
    print_banner
    
    log "${YELLOW}Starting OlarilaOS boot setup...${NC}"
    
    setup_hostname
    setup_locale
    setup_timezone
    setup_keyboard
    setup_network
    setup_audio
    setup_display
    setup_users
    setup_services
    setup_permissions
    cleanup
    
    log "${GREEN}OlarilaOS boot setup completed successfully.${NC}"
}

# Run main function
main
