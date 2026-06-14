#!/bin/bash
# Build OlarilaOS GRUB Theme
# Creates a modern, clean GRUB boot menu

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Configuration
THEME_DIR="/boot/grub/themes/olarila"
THEME_NAME="OlarilaOS"
THEME_VERSION="0.1.0"

print_banner() {
    echo -e "${GREEN}"
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║              OlarilaOS GRUB Theme Builder                 ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

check_dependencies() {
    echo -e "${YELLOW}Checking dependencies...${NC}"
    
    local deps=("convert" "grub-mkfont" "grub-mkstandalone")
    local missing=()
    
    for dep in "${deps[@]}"; do
        if ! command -v "$dep" &> /dev/null; then
            missing+=("$dep")
        fi
    done
    
    if [ ${#missing[@]} -ne 0 ]; then
        echo -e "${RED}Missing dependencies: ${missing[*]}${NC}"
        echo "Please install them before continuing."
        echo "Ubuntu/Debian: sudo apt-get install imagemagick grub2-common"
        exit 1
    fi
    
    echo -e "${GREEN}All dependencies found.${NC}"
}

create_theme_directory() {
    echo -e "${YELLOW}Creating theme directory...${NC}"
    
    mkdir -p "$THEME_DIR"
    
    echo -e "${GREEN}Theme directory created: $THEME_DIR${NC}"
}

create_theme_background() {
    echo -e "${YELLOW}Creating theme background...${NC}"
    
    # Create a simple gradient background
    convert -size 1920x1080 \
        -define gradient:angle=135 \
        gradient:'#1a1a2e-#16213e' \
        "$THEME_DIR/background.png"
    
    # Add logo text
    convert "$THEME_DIR/background.png" \
        -font "Inter-Bold" \
        -pointsize 72 \
        -fill white \
        -gravity center \
        -annotate +0-100 "OlarilaOS" \
        -pointsize 36 \
        -fill '#cccccc' \
        -annotate +0+50 "Version $THEME_VERSION" \
        "$THEME_DIR/background.png"
    
    echo -e "${GREEN}Background created.${NC}"
}

create_theme_configuration() {
    echo -e "${YELLOW}Creating theme configuration...${NC}"
    
    cat > "$THEME_DIR/theme.txt" << EOF
# OlarilaOS GRUB Theme Configuration

# Colors
title-color: "white"
title-text-color: "white"
desktop-color: "black"

# Desktop image
desktop-image: "background.png"

# Menu box
menu-box-color: "black"
menu-box-margin: 5
menu-box-padding: 5
menu-box-width: 500
menu-box-height: 300

# Menu items
menu-item-color: "white"
menu-item-font: "Inter 14"
menu-item-margin: 5
menu-item-padding: 10
menu-item-spacing: 10
menu-item-highlight-color: "light-cyan"
menu-item-highlight-bg-color: "dark-gray"

# Selected menu item
menu-selected-item-color: "light-cyan"
menu-selected-item-font: "Inter 14 bold"
menu-selected-item-highlight-color: "light-cyan"
menu-selected-item-highlight-bg-color: "dark-gray"

# Boot menu
boot-menu-color: "white"
boot-menu-font: "Inter 12"
boot-menu-label-color: "light-gray"

# Progress bar
progress-bar-color: "light-cyan"
progress-bar-height: 10
progress-bar-width: 400
progress-bar-x: 100
progress-bar-y: 400

# Timeout
timeout-color: "light-gray"
timeout-font: "Inter 12"
timeout-x: 100
timeout-y: 450

# Help text
help-color: "light-gray"
help-font: "Inter 10"
help-x: 100
help-y: 500

# Wallpaper
wallpaper-mode: "center"
wallpaper-color: "black"
EOF
    
    echo -e "${GREEN}Theme configuration created.${NC}"
}

create_theme_fonts() {
    echo -e "${YELLOW}Creating theme fonts...${NC}"
    
    # Create GRUB font
    grub-mkfont \
        --output="$THEME_DIR/font.pf2" \
        --size=14 \
        --name=Inter \
        /usr/share/fonts/truetype/inter/Inter-Regular.ttf
    
    grub-mkfont \
        --output="$THEME_DIR/font-bold.pf2" \
        --size=14 \
        --name=Inter-Bold \
        /usr/share/fonts/truetype/inter/Inter-Bold.ttf
    
    echo -e "${GREEN}Fonts created.${NC}"
}

install_theme() {
    echo -e "${YELLOW}Installing GRUB theme...${NC}"
    
    # Update GRUB configuration
    echo "GRUB_THEME=\"$THEME_DIR/theme.txt\"" >> /etc/default/grub
    echo "GRUB_GFXMODE=auto" >> /etc/default/grub
    echo "GRUB_GFX_PAYLOAD=keep" >> /etc/default/grub
    
    # Update GRUB
    update-grub
    
    echo -e "${GREEN}Theme installed successfully.${NC}"
}

main() {
    print_banner
    
    check_dependencies
    create_theme_directory
    create_theme_background
    create_theme_configuration
    create_theme_fonts
    install_theme
    
    echo -e "${GREEN}"
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║              GRUB Theme Build Completed!                  ║"
    echo "║                                                          ║"
    echo "║  Theme installed to: $THEME_DIR                          ║"
    echo "║                                                          ║"
    echo "║  Restart your computer to see the new theme.             ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

# Run main function
main
