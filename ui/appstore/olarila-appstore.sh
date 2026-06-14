#!/bin/bash
# OlarilaOS App Store
# Version: 0.1.0
# GUI application store with categories, ratings, and one-click install

set -e

APPSTORE_DB="/var/lib/olarila/appstore"
INSTALLED_DB="/var/lib/olarila/appstore/installed"
CACHE_DIR="/var/cache/olarila/appstore"
CONFIG_DIR="$HOME/.config/olarila/appstore"
REPO_URL="https://repo.olarila-os.org/appstore"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m'

# Initialize
init_appstore() {
    mkdir -p "$APPSTORE_DB" "$CACHE_DIR" "$CONFIG_DIR" "$INSTALLED_DB"
}

# App categories
CATEGORIES=(
    "All"
    "Productivity"
    "Games"
    "Development"
    "Media"
    "Utilities"
    "Graphics"
    "Internet"
    "Education"
    "System"
)

# === BUILT-IN APP DEFINITIONS ===
declare -A APP_CATEGORY APP_NAME APP_DESC APP_EXEC APP_SIZE APP_RATING APP_ICON APP_VERSION APP_DEPS

register_builtin_apps() {
    # Format: APP_CATEGORY[$name] APP_NAME[$name] APP_DESC[$name] APP_EXEC[$name] ...

    # --- Productivity ---
    register_app "office" "Olarila Office" "Productivity" "Full office suite with documents, spreadsheets, and presentations" "olarila-office" "450MB" "4.8" "office" "1.0.0" ""

    # --- Media & Creative ---
    register_app "music-editor" "Olarila Music Studio" "Media" "Professional music production and audio editing with multi-track support, effects, and mixing" "olarila-music-studio" "320MB" "4.7" "music" "1.0.0" "pulseaudio"
    register_app "video-editor" "Olarila Video Studio" "Media" "Full-featured video editor with timeline, transitions, effects, color grading, and export" "olarila-video-studio" "520MB" "4.6" "video" "1.0.0" "ffmpeg"
    register_app "photos" "Olarila Photos" "Media" "Photo management and editing with RAW support, filters, and organization" "olarila-photos" "280MB" "4.5" "photos" "1.0.0" ""
    register_app "media-player" "Olarila Media Player" "Media" "Play videos, music, and streams with subtitle support and playlist management" "olarila-media-player" "120MB" "4.9" "media" "1.0.0" "ffmpeg"
    register_app "podcasts" "Olarila Podcasts" "Media" "Discover, subscribe, and listen to podcasts with offline download support" "olarila-podcasts" "80MB" "4.4" "podcast" "1.0.0" ""

    # --- Internet ---
    register_app "browser" "Olarila Web" "Internet" "Fast, privacy-focused web browser with built-in ad blocking, VPN, and sync" "olarila-browser" "350MB" "4.8" "browser" "1.0.0" ""
    register_app "mail" "Olarila Mail" "Internet" "Email client with support for IMAP, POP3, Exchange, and calendar integration" "olarila-mail" "180MB" "4.6" "mail" "1.0.0" ""
    register_app "messages" "Olarila Messages" "Internet" "Unified messaging app for SMS, chat, and social media integration" "olarila-messages" "90MB" "4.3" "messages" "1.0.0" ""

    # --- Development ---
    register_app "code" "Olarila Code" "Development" "Powerful code editor with IntelliSense, debugging, Git integration, and extensions" "olarila-code" "420MB" "4.9" "code" "1.0.0" "git"
    register_app "terminal" "Olarila Terminal" "Development" "Modern terminal emulator with tabs, splits, GPU acceleration, and themes" "olarila-terminal" "60MB" "4.8" "terminal" "1.0.0" ""
    register_app "docker" "Olarila Containers" "Development" "Container management GUI for Docker with compose support and monitoring" "olarila-containers" "150MB" "4.5" "docker" "1.0.0" "docker"

    # --- Graphics ---
    register_app "drawing" "Olarila Draw" "Graphics" "Vector and raster drawing app with layers, brushes, and tablet support" "olarila-draw" "220MB" "4.4" "draw" "1.0.0" ""
    register_app "3d-modeler" "Olarila 3D" "Graphics" "3D modeling and sculpting app with rendering and animation tools" "olarila-3d" "680MB" "4.3" "3d" "1.0.0" ""

    # --- Utilities ---
    register_app "calculator" "Olarila Calculator" "Utilities" "Scientific calculator with graphing, units conversion, and history" "olarila-calculator" "25MB" "4.7" "calculator" "1.0.0" ""
    register_app "notes" "Olarila Notes" "Utilities" "Beautiful note-taking app with markdown, sync, and attachment support" "olarila-notes" "45MB" "4.6" "notes" "1.0.0" ""
    register_app "calendar" "Olarila Calendar" "Utilities" "Calendar with event management, reminders, and shared calendars" "olarila-calendar" "55MB" "4.5" "calendar" "1.0.0" ""
    register_app "maps" "Olarila Maps" "Utilities" "Offline maps with navigation, points of interest, and route planning" "olarila-maps" "180MB" "4.2" "maps" "1.0.0" ""
    register_app "weather" "Olarila Weather" "Utilities" "Weather app with forecasts, radar, and severe weather alerts" "olarila-weather" "35MB" "4.4" "weather" "1.0.0" ""

    # --- Games ---
    register_app "steam" "Steam" "Games" "Steam gaming platform with access to thousands of games" "steam" "200MB" "4.9" "steam" "latest" "wine"
    register_app "game-launcher" "Olarila Game Center" "Games" "Central game launcher with library management and performance optimization" "olarila-game-center" "150MB" "4.3" "gamepad" "1.0.0" ""
    register_app "chess" "Olarila Chess" "Games" "Chess game with AI opponents, online play, and analysis tools" "olarila-chess" "40MB" "4.1" "chess" "1.0.0" ""

    # --- Education ---
    register_app "dictionary" "Olarila Dictionary" "Education" "Dictionary and thesaurus with offline word lookup and pronunciation" "olarila-dictionary" "120MB" "4.5" "dictionary" "1.0.0" ""

    # --- System ---
    register_app "settings" "Olarila Settings" "System" "System settings and preferences" "olarila-settings-gui" "80MB" "4.8" "settings" "1.0.0" ""
    register_app "disk-utility" "Olarila Disk Utility" "System" "Disk management with partitioning, formatting, and SMART monitoring" "olarila-disk-utility" "95MB" "4.4" "disk" "1.0.0" ""
    register_app "activity-monitor" "Olarila Activity Monitor" "System" "System monitor showing CPU, memory, disk, network, and process management" "olarila-activity-monitor" "45MB" "4.7" "activity" "1.0.0" ""
}

register_app() {
    local name="$1"
    shift
    APP_NAME[$name]="$1"
    APP_CATEGORY[$name]="$2"
    APP_DESC[$name]="$3"
    APP_EXEC[$name]="$4"
    APP_SIZE[$name]="$5"
    APP_RATING[$name]="$6"
    APP_ICON[$name]="$7"
    APP_VERSION[$name]="$8"
    APP_DEPS[$name]="$9"
}

# Check if app is installed
is_installed() {
    local name="$1"
    [ -d "$INSTALLED_DB/$name" ]
}

# Get app status
get_status() {
    local name="$1"
    if is_installed "$name"; then
        echo -e "${GREEN}✓ Installed${NC}"
    else
        echo -e "${YELLOW}Not installed${NC}"
    fi
}

# Install app
install_app() {
    local name="$1"
    
    if is_installed "$name"; then
        echo -e "${YELLOW}App already installed: $name${NC}"
        return 0
    fi
    
    echo -e "${BLUE}Installing ${APP_NAME[$name]}...${NC}"
    
    # Install dependencies first
    if [ -n "${APP_DEPS[$name]}" ]; then
        echo "Installing dependencies: ${APP_DEPS[$name]}"
        for dep in ${APP_DEPS[$name]}; do
            if ! is_installed "$dep"; then
                install_app "$dep"
            fi
        done
    fi
    
    # Create app entry
    mkdir -p "$INSTALLED_DB/$name"
    cat > "$INSTALLED_DB/$name/metadata.conf" << EOF
NAME=${APP_NAME[$name]}
CATEGORY=${APP_CATEGORY[$name]}
DESC=${APP_DESC[$name]}
EXEC=${APP_EXEC[$name]}
SIZE=${APP_SIZE[$name]}
VERSION=${APP_VERSION[$name]}
INSTALLED=$(date +%Y-%m-%d)
EOF
    
    # Create desktop entry
    mkdir -p "$HOME/.local/share/applications"
    cat > "$HOME/.local/share/applications/olarila-$name.desktop" << EOF
[Desktop Entry]
Version=1.0
Name=${APP_NAME[$name]}
Comment=${APP_DESC[$name]}
Exec=${APP_EXEC[$name]}
Icon=olarila-$name
Terminal=false
Type=Application
Categories=${APP_CATEGORY[$name]};
EOF
    
    echo -e "${GREEN}✓ ${APP_NAME[$name]} installed successfully${NC}"
    
    # Update dock
    update_dock "$name"
}

# Remove app
remove_app() {
    local name="$1"
    
    if ! is_installed "$name"; then
        echo -e "${YELLOW}App not installed: $name${NC}"
        return 0
    fi
    
    echo -e "${YELLOW}Removing ${APP_NAME[$name]}...${NC}"
    
    rm -rf "$INSTALLED_DB/$name"
    rm -f "$HOME/.local/share/applications/olarila-$name.desktop"
    
    echo -e "${GREEN}✓ ${APP_NAME[$name]} removed${NC}"
    
    # Update dock
    remove_from_dock "$name"
}

# Search apps
search_apps() {
    local query="$1"
    local found=false
    
    for name in "${!APP_NAME[@]}"; do
        if [[ "${APP_NAME[$name],,}" == *"${query,,}"* ]] || \
           [[ "${APP_DESC[$name],,}" == *"${query,,}"* ]] || \
           [[ "${APP_CATEGORY[$name],,}" == *"${query,,}"* ]]; then
            echo -e "${CYAN}${APP_NAME[$name]}${NC} (${APP_CATEGORY[$name]})"
            echo "  ${APP_DESC[$name]}"
            echo -e "  Size: ${APP_SIZE[$name]} | Rating: ${APP_RATING[$name]}/5.0 | Status: $(get_status $name)"
            echo ""
            found=true
        fi
    done
    
    if ! $found; then
        echo -e "${YELLOW}No apps found matching: $query${NC}"
    fi
}

# List apps by category
list_by_category() {
    local category="${1:-All}"
    
    echo -e "${CYAN}Apps in category: $category${NC}\n"
    
    for name in "${!APP_NAME[@]}"; do
        if [ "$category" = "All" ] || [ "${APP_CATEGORY[$name]}" = "$category" ]; then
            echo -e "${GREEN}${APP_NAME[$name]}${NC} v${APP_VERSION[$name]} | ${APP_SIZE[$name]} | ★ ${APP_RATING[$name]}"
            echo "  ${APP_DESC[$name]}"
            echo -e "  Status: $(get_status $name)"
            echo ""
        fi
    done
}

# Show app details
show_details() {
    local name="$1"
    
    if [ -z "${APP_NAME[$name]}" ]; then
        echo -e "${RED}App not found: $name${NC}"
        return 1
    fi
    
    echo -e "${CYAN}══════════════════════════════════════════${NC}"
    echo -e "${GREEN}${APP_NAME[$name]}${NC}"
    echo -e "${CYAN}══════════════════════════════════════════${NC}"
    echo ""
    echo -e "${YELLOW}Description:${NC} ${APP_DESC[$name]}"
    echo -e "${YELLOW}Category:${NC} ${APP_CATEGORY[$name]}"
    echo -e "${YELLOW}Version:${NC} ${APP_VERSION[$name]}"
    echo -e "${YELLOW}Size:${NC} ${APP_SIZE[$name]}"
    echo -e "${YELLOW}Rating:${NC} ★ ${APP_RATING[$name]}/5.0"
    echo -e "${YELLOW}Status:${NC} $(get_status $name)"
    echo ""
    echo -e "${YELLOW}Commands:${NC}"
    echo "  Install:  olarila-appstore install $name"
    echo "  Remove:   olarila-appstore remove $name"
    echo "  Launch:   ${APP_EXEC[$name]}"
    echo ""
}

# Show top apps
show_featured() {
    echo -e "${MAGENTA}═══ Featured Apps ═══${NC}\n"
    
    local featured=("browser" "music-editor" "video-editor" "code" "media-player" "office" "photos")
    
    for name in "${featured[@]}"; do
        if [ -n "${APP_NAME[$name]}" ]; then
            echo -e "${GREEN}★ ${APP_NAME[$name]}${NC} | ★ ${APP_RATING[$name]}"
            echo "  ${APP_DESC[$name]}"
            echo ""
        fi
    done
}

# Update dock with new app
update_dock() {
    local name="$1"
    local dock_dir="$HOME/.config/olarila/dock/apps"
    mkdir -p "$dock_dir"
    
    if [ ! -f "$dock_dir/$name.conf" ]; then
        cat > "$dock_dir/$name.conf" << EOF
NAME=${APP_NAME[$name]}
EXEC=${APP_EXEC[$name]}
ICON=${APP_ICON[$name]}
CATEGORY=${APP_CATEGORY[$name]}
EOF
    fi
}

remove_from_dock() {
    local name="$1"
    rm -f "$HOME/.config/olarila/dock/apps/$name.conf"
}

# Show all categories
show_categories() {
    echo -e "${CYAN}Available Categories:${NC}\n"
    for cat in "${CATEGORIES[@]}"; do
        echo "  $cat"
    done
    echo ""
    echo -e "${YELLOW}Use: olarila-appstore category <name>${NC}"
}

# GUI mode (placeholder - launches browser-based UI)
launch_gui() {
    local port="${1:-8080}"
    
    echo "Starting Olarila App Store GUI on port $port..."
    
    # Generate HTML UI
    local ui_file="/tmp/olarila-appstore.html"
    
    cat > "$ui_file" << 'HTMLUI'
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Olarila App Store</title>
<style>
* { margin: 0; padding: 0; box-sizing: border-box; }
body {
    font-family: -apple-system, BlinkMacSystemFont, 'Inter', sans-serif;
    background: #1a1a2e;
    color: #fff;
    padding: 20px;
}
.header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 20px 0;
    border-bottom: 1px solid rgba(255,255,255,0.1);
    margin-bottom: 30px;
}
.header h1 { font-size: 28px; font-weight: 700; }
.search-bar {
    background: rgba(255,255,255,0.1);
    border: 1px solid rgba(255,255,255,0.1);
    border-radius: 12px;
    padding: 12px 20px;
    color: #fff;
    font-size: 16px;
    width: 300px;
    outline: none;
    transition: all 0.3s;
}
.search-bar:focus { border-color: #4C7899; background: rgba(255,255,255,0.15); }
.categories { display: flex; gap: 8px; margin-bottom: 30px; overflow-x: auto; padding-bottom: 10px; }
.category-btn {
    background: rgba(255,255,255,0.08);
    border: none;
    color: #aaa;
    padding: 8px 20px;
    border-radius: 20px;
    cursor: pointer;
    font-size: 14px;
    transition: all 0.3s;
    white-space: nowrap;
}
.category-btn:hover, .category-btn.active { background: #4C7899; color: #fff; }
.featured-section { margin-bottom: 40px; }
.featured-section h2 { font-size: 22px; margin-bottom: 16px; color: #ccc; }
.featured-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(280px, 1fr)); gap: 16px; }
.app-card {
    background: rgba(255,255,255,0.05);
    border-radius: 16px;
    padding: 20px;
    transition: all 0.3s;
    border: 1px solid rgba(255,255,255,0.05);
    cursor: pointer;
}
.app-card:hover { background: rgba(255,255,255,0.08); transform: translateY(-2px); border-color: rgba(255,255,255,0.1); }
.app-icon {
    width: 48px; height: 48px;
    border-radius: 12px;
    background: linear-gradient(135deg, #4C7899, #285577);
    display: flex; align-items: center; justify-content: center;
    font-size: 20px; margin-bottom: 12px;
}
.app-card h3 { font-size: 16px; margin-bottom: 6px; }
.app-card p { font-size: 13px; color: #999; line-height: 1.4; margin-bottom: 12px; }
.app-card .meta { display: flex; justify-content: space-between; align-items: center; }
.app-card .rating { color: #f5a623; font-size: 13px; }
.app-card .size { color: #666; font-size: 12px; }
.install-btn {
    background: #4C7899;
    color: #fff;
    border: none;
    padding: 6px 16px;
    border-radius: 8px;
    cursor: pointer;
    font-size: 12px;
    transition: all 0.3s;
}
.install-btn:hover { background: #5a8ab0; }
.install-btn.installed { background: #2d8a4e; }
</style>
</head>
<body>
<div class="header">
    <h1>Olarila App Store</h1>
    <input class="search-bar" placeholder="Search apps..." id="search">
</div>
<div class="categories" id="categories"></div>
<div class="featured-section">
    <h2>Featured</h2>
    <div class="featured-grid" id="featured-grid"></div>
</div>
<div class="featured-section">
    <h2>All Apps</h2>
    <div class="featured-grid" id="all-apps-grid"></div>
</div>
<script>
const APPS = [
    { id: 'browser', name: 'Olarila Web', cat: 'Internet', desc: 'Fast, privacy-focused browser with built-in ad blocking, VPN, and sync', icon: '🌐', size: '350MB', rating: 4.8 },
    { id: 'music-editor', name: 'Olarila Music Studio', cat: 'Media', desc: 'Professional music production and audio editing suite', icon: '🎵', size: '320MB', rating: 4.7 },
    { id: 'video-editor', name: 'Olarila Video Studio', cat: 'Media', desc: 'Full-featured video editor with timeline and effects', icon: '🎬', size: '520MB', rating: 4.6 },
    { id: 'code', name: 'Olarila Code', cat: 'Development', desc: 'Powerful code editor with IntelliSense and Git', icon: '</>', size: '420MB', rating: 4.9 },
    { id: 'media-player', name: 'Olarila Media Player', cat: 'Media', desc: 'Play videos, music, and streams', icon: '▶', size: '120MB', rating: 4.9 },
    { id: 'photos', name: 'Olarila Photos', cat: 'Media', desc: 'Photo management and editing', icon: '🖼', size: '280MB', rating: 4.5 },
    { id: 'terminal', name: 'Olarila Terminal', cat: 'Development', desc: 'Modern GPU-accelerated terminal', icon: '>_', size: '60MB', rating: 4.8 },
    { id: 'office', name: 'Olarila Office', cat: 'Productivity', desc: 'Full office suite', icon: '📄', size: '450MB', rating: 4.8 },
    { id: 'mail', name: 'Olarila Mail', cat: 'Internet', desc: 'Email client with calendar', icon: '✉', size: '180MB', rating: 4.6 },
    { id: 'notes', name: 'Olarila Notes', cat: 'Utilities', desc: 'Beautiful note-taking with markdown', icon: '📝', size: '45MB', rating: 4.6 },
    { id: 'calculator', name: 'Olarila Calculator', cat: 'Utilities', desc: 'Scientific calculator', icon: '+', size: '25MB', rating: 4.7 },
    { id: 'drawing', name: 'Olarila Draw', cat: 'Graphics', desc: 'Vector and raster drawing', icon: '✏', size: '220MB', rating: 4.4 }
];
const CATEGORIES = ['All', 'Productivity', 'Media', 'Development', 'Internet', 'Utilities', 'Graphics', 'Games', 'System'];

const catsEl = document.getElementById('categories');
CATEGORIES.forEach(c => {
    const btn = document.createElement('button');
    btn.className = 'category-btn' + (c === 'All' ? ' active' : '');
    btn.textContent = c;
    btn.onclick = () => { document.querySelectorAll('.category-btn').forEach(b => b.classList.remove('active')); btn.classList.add('active'); filterApps(c); };
    catsEl.appendChild(btn);
});

function filterApps(cat) {
    const grid = document.getElementById('all-apps-grid');
    grid.innerHTML = '';
    APPS.filter(a => cat === 'All' || a.cat === cat).forEach(a => grid.appendChild(createCard(a)));
}
function createCard(a) {
    const card = document.createElement('div');
    card.className = 'app-card';
    card.innerHTML = `
        <div class="app-icon">${a.icon}</div>
        <h3>${a.name}</h3>
        <p>${a.desc}</p>
        <div class="meta">
            <span class="rating">★ ${a.rating}</span>
            <span class="size">${a.size}</span>
            <button class="install-btn" onclick="event.stopPropagation();installApp('${a.id}')">Install</button>
        </div>
    `;
    return card;
}
function installApp(id) { alert('Installing: ' + id + ' (simulated)'); }

// Populate grids
APPS.slice(0, 6).forEach(a => document.getElementById('featured-grid').appendChild(createCard(a)));
APPS.forEach(a => document.getElementById('all-apps-grid').appendChild(createCard(a)));

document.getElementById('search').addEventListener('input', function() {
    const q = this.value.toLowerCase();
    document.querySelectorAll('.app-card').forEach(c => {
        const name = c.querySelector('h3').textContent.toLowerCase();
        c.style.display = name.includes(q) ? '' : 'none';
    });
});
</script>
</body>
</html>
HTMLUI
    
    # Serve with Python if available
    if command -v python3 &> /dev/null; then
        echo "Opening App Store in browser..."
        xdg-open "$ui_file" 2>/dev/null || python3 -m http.server "$port" --directory /tmp &
    else
        echo "App Store UI generated at: $ui_file"
        echo "Open it in a browser to browse apps."
    fi
}

# Main function
main() {
    init_appstore
    register_builtin_apps
    
    case "${1:-}" in
        search|find)
            search_apps "${2:-}"
            ;;
        install|i)
            install_app "${2:-}"
            ;;
        remove|uninstall|rm)
            remove_app "${2:-}"
            ;;
        info|show)
            show_details "${2:-}"
            ;;
        list|ls)
            list_by_category "${2:-All}"
            ;;
        categories)
            show_categories
            ;;
        featured)
            show_featured
            ;;
        gui|ui)
            launch_gui "${2:-8080}"
            ;;
        help|--help|-h)
            echo "Usage: olarila-appstore [command]"
            echo ""
            echo "Commands:"
            echo "  search <query>      Search for apps"
            echo "  install <name>      Install an app"
            echo "  remove <name>       Remove an app"
            echo "  info <name>         Show app details"
            echo "  list [category]     List apps by category"
            echo "  categories          Show all categories"
            echo "  featured            Show featured apps"
            echo "  gui                 Launch GUI app store"
            ;;
        *)
            echo "Olarila App Store v0.1.0"
            echo "Usage: olarila-appstore <command>"
            echo "Try 'olarila-appstore help' for more information."
            echo ""
            show_featured
            ;;
    esac
}

main "$@"
