#!/bin/bash
# OlarilaOS Dock - macOS-style dock for Sway
# Version: 0.1.0
# A beautiful, animated application dock

CONFIG_DIR="$HOME/.config/olarila/dock"
CONFIG_FILE="$CONFIG_DIR/config.conf"
APPS_DIR="$CONFIG_DIR/apps"
CACHE_DIR="$HOME/.cache/olarila/dock"

# Dock configuration
DOCK_POSITION="bottom"
DOCK_SIZE=48
DOCK_MAGNIFICATION=1.5
DOCK_OPACITY=0.9
DOCK_BLUR=true
DOCK_AUTOHIDE=false
DOCK_AUTOHIDE_DELAY=0.5

# Colors
DOCK_BG_COLOR="rgba(30, 30, 30, 0.85)"
DOCK_HOVER_COLOR="rgba(255, 255, 255, 0.15)"
DOCK_ACTIVE_COLOR="#4C7899"
DOCK_TEXT_COLOR="#ffffff"

# Default apps (left side - apps, right side - downloads/trash)
DEFAULT_DOCK_APPS=(
    "terminal"
    "browser"
    "files"
    "music"
    "video"
    "photos"
    "code"
    "settings"
    "appstore"
)

# Initialize dock
init_dock() {
    mkdir -p "$CONFIG_DIR" "$APPS_DIR" "$CACHE_DIR"
    
    # Create default config if not exists
    if [ ! -f "$CONFIG_FILE" ]; then
        cat > "$CONFIG_FILE" << EOF
# OlarilaOS Dock Configuration
POSITION=$DOCK_POSITION
SIZE=$DOCK_SIZE
MAGNIFICATION=$DOCK_MAGNIFICATION
OPACITY=$DOCK_OPACITY
BLUR=$DOCK_BLUR
AUTOHIDE=$DOCK_AUTOHIDE
AUTOHIDE_DELAY=$DOCK_AUTOHIDE_DELAY
EOF
    fi
    
    # Create default app entries
    for app in "${DEFAULT_DOCK_APPS[@]}"; do
        if [ ! -f "$APPS_DIR/$app.conf" ]; then
            create_app_entry "$app"
        fi
    done
}

# Create app entry
create_app_entry() {
    local app="$1"
    local entry_file="$APPS_DIR/$app.conf"
    
    case "$app" in
        terminal)
            cat > "$entry_file" << EOF
NAME=Terminal
EXEC=foot
ICON=terminal
CATEGORY=Utilities
EOF
            ;;
        browser)
            cat > "$entry_file" << EOF
NAME=Olarila Web
EXEC=olarila-browser
ICON=browser
CATEGORY=Internet
EOF
            ;;
        files)
            cat > "$entry_file" << EOF
NAME=Files
EXEC=olarila-files
ICON=folder
CATEGORY=Utilities
EOF
            ;;
        music)
            cat > "$entry_file" << EOF
NAME=Olarila Music
EXEC=olarila-music
ICON=music
CATEGORY=Media
EOF
            ;;
        video)
            cat > "$entry_file" << EOF
NAME=Olarila Video
EXEC=olarila-video
ICON=video
CATEGORY=Media
EOF
            ;;
        photos)
            cat > "$entry_file" << EOF
NAME=Olarila Photos
EXEC=olarila-photos
ICON=photos
CATEGORY=Media
EOF
            ;;
        code)
            cat > "$entry_file" << EOF
NAME=Olarila Code
EXEC=olarila-code
ICON=code
CATEGORY=Development
EOF
            ;;
        settings)
            cat > "$entry_file" << EOF
NAME=Settings
EXEC=olarila-settings
ICON=settings
CATEGORY=System
EOF
            ;;
        appstore)
            cat > "$entry_file" << EOF
NAME=App Store
EXEC=olarila-appstore
ICON=appstore
CATEGORY=System
EOF
            ;;
    esac
}

# Generate dock HTML/CSS for rendering
generate_dock_html() {
    local apps=()
    for f in "$APPS_DIR"/*.conf; do
        [ -f "$f" ] && apps+=("$(basename "$f" .conf)")
    done
    
    cat > "$CACHE_DIR/dock.html" << EOF
<!DOCTYPE html>
<html>
<head>
<style>
* { margin: 0; padding: 0; box-sizing: border-box; }
body {
    font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
    background: transparent;
    color: $DOCK_TEXT_COLOR;
    overflow: hidden;
    user-select: none;
    -webkit-user-select: none;
}
#dock {
    position: fixed;
    bottom: 8px;
    left: 50%;
    transform: translateX(-50%);
    display: flex;
    align-items: flex-end;
    gap: 4px;
    padding: 8px 12px;
    background: $DOCK_BG_COLOR;
    border-radius: 20px;
    backdrop-filter: blur(20px);
    -webkit-backdrop-filter: blur(20px);
    border: 1px solid rgba(255,255,255,0.1);
    box-shadow: 0 8px 32px rgba(0,0,0,0.3);
    transition: all 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
}
#dock.hidden {
    transform: translateX(-50%) translateY(120%);
    opacity: 0;
}
.dock-item {
    position: relative;
    display: flex;
    flex-direction: column;
    align-items: center;
    cursor: pointer;
    transition: all 0.2s cubic-bezier(0.34, 1.56, 0.64, 1);
    padding: 2px;
    border-radius: 12px;
}
.dock-item:hover {
    transform: translateY(-10px) scale(1.1);
}
.dock-item.active::after {
    content: '';
    position: absolute;
    bottom: -4px;
    width: 4px;
    height: 4px;
    background: $DOCK_ACTIVE_COLOR;
    border-radius: 50%;
}
.dock-item.running::after {
    content: '';
    position: absolute;
    bottom: -4px;
    width: 4px;
    height: 4px;
    background: rgba(255,255,255,0.4);
    border-radius: 50%;
}
.dock-icon {
    width: ${DOCK_SIZE}px;
    height: ${DOCK_SIZE}px;
    border-radius: 12px;
    background: rgba(255,255,255,0.1);
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 24px;
    transition: all 0.2s ease;
}
.dock-item:hover .dock-icon {
    width: ${DOCK_SIZE}px;
    height: ${DOCK_SIZE}px;
}
.dock-label {
    position: absolute;
    bottom: calc(100% + 8px);
    background: rgba(0,0,0,0.8);
    color: white;
    padding: 4px 8px;
    border-radius: 6px;
    font-size: 11px;
    white-space: nowrap;
    opacity: 0;
    transform: translateY(4px);
    transition: all 0.2s ease;
    pointer-events: none;
}
.dock-item:hover .dock-label {
    opacity: 1;
    transform: translateY(0);
}
.dock-separator {
    width: 1px;
    height: 40px;
    background: rgba(255,255,255,0.15);
    margin: 0 4px;
}
.dock-trash {
    opacity: 0.6;
}
#dock-bg {
    position: fixed;
    bottom: 0;
    left: 0;
    right: 0;
    height: 100px;
    background: transparent;
    pointer-events: none;
}
</style>
</head>
<body>
<div id="dock-bg"></div>
<div id="dock">
EOF
    
    # Add app items
    local i=0
    for app in "${apps[@]}"; do
        local name=$(grep "^NAME=" "$APPS_DIR/$app.conf" | cut -d= -f2)
        local icon=$(grep "^ICON=" "$APPS_DIR/$app.conf" | cut -d= -f2)
        
        # Map icon names to emoji (placeholder until real icons)
        local icon_char=""
        case "$icon" in
            terminal) icon_char=">" ;;
            browser) icon_char="🌐" ;;
            folder) icon_char="📁" ;;
            music) icon_char="🎵" ;;
            video) icon_char="🎬" ;;
            photos) icon_char="🖼" ;;
            code) icon_char="</>" ;;
            settings) icon_char="⚙" ;;
            appstore) icon_char="A" ;;
            calculator) icon_char="+" ;;
            calendar) icon_char="📅" ;;
            notes) icon_char="📝" ;;
            *) icon_char="•" ;;
        esac
        
        cat >> "$CACHE_DIR/dock.html" << EOF
    <div class="dock-item" data-app="$app" onclick="launchApp('$app')">
        <div class="dock-icon">$icon_char</div>
        <div class="dock-label">$name</div>
    </div>
EOF
        i=$((i+1))
    done
    
    # Add separator and trash
    cat >> "$CACHE_DIR/dock.html" << EOF
    <div class="dock-separator"></div>
    <div class="dock-item dock-trash" onclick="launchApp('trash')">
        <div class="dock-icon">🗑</div>
        <div class="dock-label">Trash</div>
    </div>
</div>
<script>
function launchApp(app) {
    // Send command to the dock manager
    fetch('http://localhost:9876/launch/' + app);
}
// Detect active windows (placeholder)
setInterval(() => {
    // Poll for active windows
}, 1000);
</script>
</body>
</html>
EOF
}

# Launch app function
launch_app() {
    local app="$1"
    local exec_cmd=$(grep "^EXEC=" "$APPS_DIR/$app.conf" | cut -d= -f2)
    
    if [ -n "$exec_cmd" ]; then
        # Launch the app
        if command -v "$exec_cmd" &> /dev/null; then
            "$exec_cmd" &
        else
            # Fallback to checking if it's a script
            if [ -f "/usr/local/bin/$exec_cmd" ]; then
                "/usr/local/bin/$exec_cmd" &
            elif [ -f "$HOME/.local/bin/$exec_cmd" ]; then
                "$HOME/.local/bin/$exec_cmd" &
            else
                notify-send "Olarila Dock" "Application $app not found" -i dialog-error
            fi
        fi
    fi
}

# Show dock
show_dock() {
    # Use nwg-dock if available, otherwise use the HTML version
    if command -v nwg-dock &> /dev/null; then
        nwg-dock -d &
    else
        # Fall back to simple notification-based dock
        generate_dock_html
        # Could use a webview to display the dock
        echo "Dock HTML generated at $CACHE_DIR/dock.html"
    fi
}

# Hide dock
hide_dock() {
    pkill -f nwg-dock 2>/dev/null || true
}

# Toggle autohide
toggle_autohide() {
    if grep -q "AUTOHIDE=true" "$CONFIG_FILE"; then
        sed -i 's/AUTOHIDE=true/AUTOHIDE=false/' "$CONFIG_FILE"
        notify-send "Dock" "Auto-hide disabled"
    else
        sed -i 's/AUTOHIDE=false/AUTOHIDE=true/' "$CONFIG_FILE"
        notify-send "Dock" "Auto-hide enabled"
    fi
}

# Main function
main() {
    init_dock
    
    case "${1:-}" in
        start)
            show_dock
            ;;
        stop)
            hide_dock
            ;;
        toggle)
            toggle_autohide
            ;;
        launch)
            launch_app "${2:-}"
            ;;
        *)
            show_dock
            ;;
    esac
}

main "$@"
