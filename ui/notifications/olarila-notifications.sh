#!/bin/bash
# OlarilaOS Notification Centre
# Unified notification management with history, grouping, and action buttons

CONFIG_DIR="$HOME/.config/olarila/notifications"
HISTORY_FILE="$CONFIG_DIR/history.json"
CACHE_DIR="$HOME/.cache/olarila/notifications"

init() {
    mkdir -p "$CONFIG_DIR" "$CACHE_DIR"
    [ ! -f "$HISTORY_FILE" ] && echo '{"notifications":[]}' > "$HISTORY_FILE"
}

# Store notification
notify() {
    local title="$1"
    local message="$2"
    local icon="${3:-info}"
    local app="${4:-System}"
    local id=$(date +%s%N)
    
    # Use system notification daemon
    notify-send "$title" "$message" -i "$icon" -a "$app"
    
    # Log to history
    local entry=$(cat << EOF
{
    "id": "$id",
    "app": "$app",
    "title": "$title",
    "message": "$message",
    "icon": "$icon",
    "time": "$(date '+%H:%M')",
    "date": "$(date '+%Y-%m-%d')",
    "read": false
}
EOF
)
    
    if command -v jq &>/dev/null; then
        local tmp=$(mktemp)
        jq ".notifications = [${entry}] + .notifications" "$HISTORY_FILE" > "$tmp" && mv "$tmp" "$HISTORY_FILE"
    fi
}

# Show notification centre
show_centre() {
    local html_file="$CACHE_DIR/notifications.html"
    
    # Build notifications list
    local notif_list=""
    if [ -f "$HISTORY_FILE" ]; then
        notif_list=$(python3 -c "
import json,sys
with open('$HISTORY_FILE') as f:
    data = json.load(f)
for n in data.get('notifications',[])[:20]:
    sys.stdout.write(f\"<div class='notif {'unread' if not n.get('read') else ''}'>\")
    sys.stdout.write(f\"<div class='notif-header'><span class='app'>{n.get('app')}</span><span class='time'>{n.get('time')}</span></div>\")
    sys.stdout.write(f\"<div class='title'>{n.get('title')}</div>\")
    sys.stdout.write(f\"<div class='msg'>{n.get('message')}</div></div>\")
" 2>/dev/null) || notif_list="<div class='empty'>No notifications</div>"
    fi
    
    cat > "$html_file" << HTML
<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>Notification Centre</title>
<style>
* { margin: 0; padding: 0; box-sizing: border-box; }
body {
    font-family: -apple-system, BlinkMacSystemFont, 'Inter', sans-serif;
    background: rgba(26,26,46,0.95);
    color: #fff; padding: 16px;
    backdrop-filter: blur(30px);
    -webkit-backdrop-filter: blur(30px);
}
.header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 16px; }
.header h2 { font-size: 16px; }
.header .clear { font-size: 12px; color: #4C7899; cursor: pointer; }
.notif {
    background: rgba(255,255,255,0.04);
    border-radius: 12px; padding: 12px;
    margin-bottom: 8px; border: 1px solid rgba(255,255,255,0.05);
    transition: all 0.2s;
}
.notif:hover { background: rgba(255,255,255,0.07); }
.notif.unread { border-left: 3px solid #4C7899; }
.notif-header { display: flex; justify-content: space-between; font-size: 11px; color: #888; margin-bottom: 4px; }
.title { font-size: 14px; font-weight: 500; margin-bottom: 4px; }
.msg { font-size: 13px; color: #aaa; line-height: 1.4; }
.empty { text-align: center; color: #666; padding: 40px; font-size: 14px; }
</style>
</head>
<body>
<div class="header">
    <h2>🔔 Notification Centre</h2>
    <span class="clear" onclick="fetch('/clear')">Clear All</span>
</div>
${notif_list}
</body>
</html>
HTML
    
    xdg-open "$html_file" 2>/dev/null || echo "Notification Centre: $html_file"
}

# Clear notifications
clear_all() {
    echo '{"notifications":[]}' > "$HISTORY_FILE"
    notify-send "Notification Centre" "All notifications cleared"
}

# Main
main() {
    init
    case "${1:-}" in
        show|centre)
            show_centre
            ;;
        clear)
            clear_all
            ;;
        send)
            shift
            notify "$1" "$2" "${3:-info}" "${4:-System}"
            ;;
        history)
            if command -v jq &>/dev/null; then
                jq -r '.notifications[] | "\(.time) [\(.app)] \(.title): \(.message)"' "$HISTORY_FILE" 2>/dev/null
            else
                cat "$HISTORY_FILE"
            fi
            ;;
        *)
            echo "Olarila Notification Centre"
            echo "Usage: olarila-notifications [command]"
            echo "  show              Open notification centre"
            echo "  clear             Clear all notifications"
            echo "  send <t> <m> [i]  Send notification"
            echo "  history           View notification history"
            ;;
    esac
}

main "$@"
