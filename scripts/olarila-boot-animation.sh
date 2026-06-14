#!/bin/bash
# OlarilaOS Boot Animation
# Beautiful modern boot screen with logo, spinner, and status messages

set -e

# Framebuffer device
FBDEV="/dev/fb0"
TTY="/dev/tty1"
BOOT_LOG="/var/log/olarila-boot.log"

# Colors for framebuffer
COLOR_BG="\033[48;2;26;26;46m"
COLOR_ACCENT="\033[38;2;76;120;153m"
COLOR_WHITE="\033[38;2;255;255;255m"
COLOR_GRAY="\033[38;2;170;170;170m"
COLOR_GREEN="\033[38;2;45;138;78m"
COLOR_RESET="\033[0m"

# Boot stages
STAGES=(
    "Loading kernel..."
    "Initializing hardware..."
    "Mounting filesystems..."
    "Starting services..."
    "Loading desktop..."
    "Ready!"
)

STAGE_ICONS=(
    "▸"
    "▸"
    "▸"
    "▸"
    "▸"
    "✓"
)

# Clear screen
clear_screen() {
    printf "\033[2J\033[H" > "$TTY" 2>/dev/null || true
}

# Hide cursor
hide_cursor() {
    printf "\033[?25l" > "$TTY" 2>/dev/null || true
}

# Show cursor
show_cursor() {
    printf "\033[?25h" > "$TTY" 2>/dev/null || true
}

# Draw centered text
draw_center() {
    local text="$1"
    local y="$2"
    local color="${3:-$COLOR_WHITE}"
    local cols=$(tput cols 2>/dev/null || echo 80)
    local x=$(( (cols - ${#text}) / 2 ))
    printf "\033[%d;%dH${color}%s${COLOR_RESET}" "$y" "$((x+1))" "$text" > "$TTY" 2>/dev/null || true
}

# Draw logo
draw_logo() {
    local y="$1"
    local logo=(
        "   ██████╗ ██╗     █████╗ ██████╗ ██╗██╗     █████╗     ██████╗ ███████╗"
        "  ██╔═══██╗██║    ██╔══██╗██╔══██╗██║██║    ██╔══██╗   ██╔═══██╗██╔════╝"
        "  ██║   ██║██║    ███████║██████╔╝██║██║    ███████║   ██║   ██║███████╗"
        "  ██║   ██║██║    ██╔══██║██╔══██╗██║██║    ██╔══██║   ██║   ██║╚════██║"
        "  ╚██████╔╝███████╗██║  ██║██║  ██║██║██║    ██║  ██║   ╚██████╔╝███████║"
        "   ╚═════╝ ╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝╚═╝    ╚═╝  ╚═╝    ╚═════╝ ╚══════╝"
    )
    
    local i=0
    for line in "${logo[@]}"; do
        printf "\033[%d;1H${COLOR_ACCENT}%s${COLOR_RESET}" "$((y+i))" "$line" > "$TTY" 2>/dev/null || true
        i=$((i+1))
    done
}

# Draw spinner
SPINNER_FRAMES=("⠋" "⠙" "⠹" "⠸" "⠼" "⠴" "⠦" "⠧" "⠇" "⠏")

draw_spinner() {
    local y="$1"
    local x="$2"
    local frame="${SPINNER_FRAMES[$3]}"
    printf "\033[%d;%dH${COLOR_ACCENT}%s${COLOR_RESET}" "$y" "$x" "$frame" > "$TTY" 2>/dev/null || true
}

# Draw progress bar
draw_progress_bar() {
    local y="$1"
    local percent="$2"
    local width=50
    local filled=$(( percent * width / 100 ))
    local empty=$(( width - filled ))
    
    local bar=""
    for ((i=0; i<filled; i++)); do bar+="█"; done
    for ((i=0; i<empty; i++)); do bar+="░"; done
    
    local cols=$(tput cols 2>/dev/null || echo 80)
    local x=$(( (cols - width) / 2 ))
    
    printf "\033[%d;%dH${COLOR_ACCENT}%s${COLOR_RESET} ${COLOR_WHITE}%d%%${COLOR_RESET}" \
        "$y" "$((x+1))" "$bar" "$percent" > "$TTY" 2>/dev/null || true
}

# Draw status message
draw_status() {
    local y="$1"
    local stage="$2"
    local icon="$3"
    
    local cols=$(tput cols 2>/dev/null || echo 80)
    local msg="${icon} ${stage}"
    local x=$(( (cols - ${#msg}) / 2 ))
    
    printf "\033[%d;%dH${COLOR_WHITE}%s${COLOR_RESET}" "$y" "$((x+1))" "$msg" > "$TTY" 2>/dev/null || true
}

# Draw version info
draw_version() {
    local y="$1"
    draw_center "OlarilaOS 0.1.0 Genesis — x86_64" "$y" "$COLOR_GRAY"
}

# Main boot animation loop
boot_animation() {
    # Redirect to TTY1
    exec > "$TTY" 2>&1
    
    hide_cursor
    clear_screen
    
    local logo_y=3
    local spinner_y=14
    local progress_y=16
    local status_y=18
    local version_y=22
    
    # Draw static elements
    draw_logo "$logo_y"
    draw_version "$version_y"
    
    local total_stages=${#STAGES[@]}
    local frame=0
    
    for ((i=0; i<total_stages; i++)); do
        local progress=$(( (i + 1) * 100 / total_stages ))
        
        # Simulate stage progress
        for ((p=0; p<=100; p+=2)); do
            # Update spinner
            draw_spinner "$spinner_y" 3 "$frame"
            frame=$(( (frame + 1) % ${#SPINNER_FRAMES[@]} ))
            
            # Update progress bar
            draw_progress_bar "$progress_y" "$(( (i * 100 / total_stages) + (p / total_stages) ))"
            
            # Update status
            draw_status "$status_y" "${STAGES[$i]}" "${STAGE_ICONS[$i]}"
            
            # Check if we should stop early (boot complete)
            [ -f /tmp/olarila-boot-complete ] && break 2
            
            sleep 0.05
        done
    done
    
    # Boot complete!
    clear_screen
    draw_logo "$logo_y"
    draw_status "$status_y" "Welcome to OlarilaOS" "✓"
    draw_center "Starting desktop..." "$((status_y+2))" "$COLOR_GRAY"
    
    sleep 1
    show_cursor
    
    # Clear the TTY for display manager
    clear_screen
}

# Clean exit
cleanup() {
    show_cursor
    clear_screen
    exit 0
}

trap cleanup SIGINT SIGTERM

# Run boot animation
boot_animation

# Signal that boot is complete
touch /tmp/olarila-boot-complete
