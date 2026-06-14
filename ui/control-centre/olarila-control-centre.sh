#!/bin/bash
# OlarilaOS Control Centre
# Quick toggles panel - inspired by macOS Control Centre + Windows Action Centre

CONFIG_DIR="$HOME/.config/olarila/control-centre"
CACHE_DIR="$HOME/.cache/olarila/control-centre"

init() { mkdir -p "$CONFIG_DIR" "$CACHE_DIR"; }

# Get system state
get_wifi_status() {
    if command -v nmcli &>/dev/null; then
        nmcli radio wifi | grep -q "enabled" && echo "on" || echo "off"
    else
        echo "unknown"
    fi
}

get_bluetooth_status() {
    if command -v bluetoothctl &>/dev/null; then
        bluetoothctl show | grep -q "Powered: yes" && echo "on" || echo "off"
    else
        echo "unknown"
    fi
}

get_volume() {
    if command -v pactl &>/dev/null; then
        pactl get-sink-volume @DEFAULT_SINK@ | awk '{print $5}' | sed 's/%//'
    else
        echo "70"
    fi
}

get_brightness() {
    if command -v brightnessctl &>/dev/null; then
        brightnessctl get 2>/dev/null || echo "50"
    else
        echo "50"
    fi
}

get_battery() {
    if [ -d /sys/class/power_supply/BAT0 ]; then
        cat /sys/class/power_supply/BAT0/capacity 2>/dev/null || echo "100"
    else
        echo "100"
    fi
}

get_power_mode() {
    if command -v powerprofilesctl &>/dev/null; then
        powerprofilesctl get
    else
        cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null || echo "powersave"
    fi
}

# Toggle functions
toggle_wifi() {
    if command -v nmcli &>/dev/null; then
        local state=$(get_wifi_status)
        if [ "$state" = "on" ]; then
            nmcli radio wifi off
            notify-send "WiFi" "Turned off"
        else
            nmcli radio wifi on
            notify-send "WiFi" "Turned on"
        fi
    fi
}

toggle_bluetooth() {
    if command -v bluetoothctl &>/dev/null; then
        local state=$(get_bluetooth_status)
        if [ "$state" = "on" ]; then
            bluetoothctl power off
            notify-send "Bluetooth" "Turned off"
        else
            bluetoothctl power on
            notify-send "Bluetooth" "Turned on"
        fi
    fi
}

toggle_dnd() {
    if [ -f "$CACHE_DIR/dnd" ]; then
        rm -f "$CACHE_DIR/dnd"
        notify-send "Do Not Disturb" "Disabled"
        pkill -USR1 dunst 2>/dev/null || pkill -USR1 mako 2>/dev/null || true
    else
        touch "$CACHE_DIR/dnd"
        notify-send "Do Not Disturb" "Enabled"
        pkill -USR2 dunst 2>/dev/null || pkill -USR2 mako 2>/dev/null || true
    fi
}

toggle_dark_mode() {
    if [ -f "$CACHE_DIR/dark-mode" ]; then
        rm -f "$CACHE_DIR/dark-mode"
        notify-send "Theme" "Light mode"
    else
        touch "$CACHE_DIR/dark-mode"
        notify-send "Theme" "Dark mode"
    fi
}

cycle_power_mode() {
    local current=$(get_power_mode)
    case "$current" in
        performance)
            new="balanced"
            [ -f /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor ] && \
                echo "powersave" | sudo tee /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null || true
            notify-send "Power Mode" "Balanced"
            ;;
        balanced|powersave)
            new="performance"
            [ -f /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor ] && \
                echo "performance" | sudo tee /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null || true
            notify-send "Power Mode" "Performance"
            ;;
        *)
            new="balanced"
            notify-send "Power Mode" "Balanced"
            ;;
    esac
}

# Generate HTML panel
generate_panel() {
    local wifi=$(get_wifi_status)
    local bt=$(get_bluetooth_status)
    local vol=$(get_volume)
    local bright=$(get_brightness)
    local batt=$(get_battery)
    local power_mode=$(get_power_mode)
    local dnd=$([ -f "$CACHE_DIR/dnd" ] && echo "active" || echo "inactive")
    local dark=$([ -f "$CACHE_DIR/dark-mode" ] && echo "active" || echo "inactive")
    local date_str=$(date '+%a %b %d  %H:%M')
    
    cat > "$CACHE_DIR/panel.html" << HTML
<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>Control Centre</title>
<style>
* { margin: 0; padding: 0; box-sizing: border-box; }
body {
    font-family: -apple-system, BlinkMacSystemFont, 'Inter', sans-serif;
    background: rgba(26,26,46,0.95);
    color: #fff; overflow: hidden;
    backdrop-filter: blur(30px);
    -webkit-backdrop-filter: blur(30px);
}
.panel { padding: 16px; }
.header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 16px; }
.header .date { font-size: 13px; color: #aaa; }
.header h2 { font-size: 16px; font-weight: 600; }
.toggles { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; margin-bottom: 16px; }
.toggle-btn {
    background: rgba(255,255,255,0.06); border: none; color: #fff;
    padding: 12px; border-radius: 12px; cursor: pointer;
    display: flex; flex-direction: column; align-items: center; gap: 4px;
    font-size: 12px; transition: all 0.2s;
}
.toggle-btn:hover { background: rgba(255,255,255,0.1); }
.toggle-btn .icon { font-size: 20px; }
.toggle-btn.active { background: #4C7899; }
.sliders { margin-bottom: 16px; }
.slider-group { margin-bottom: 12px; }
.slider-group label { display: flex; justify-content: space-between; font-size: 12px; color: #aaa; margin-bottom: 4px; }
input[type=range] {
    width: 100%; height: 4px;
    -webkit-appearance: none; appearance: none;
    background: rgba(255,255,255,0.15);
    border-radius: 2px; outline: none;
}
input[type=range]::-webkit-slider-thumb {
    -webkit-appearance: none; width: 16px; height: 16px;
    border-radius: 50%; background: #4C7899; cursor: pointer;
}
.system-info { font-size: 11px; color: #666; text-align: center; padding-top: 12px; border-top: 1px solid rgba(255,255,255,0.06); }
.battery-widget { display: flex; align-items: center; gap: 6px; }
.battery-level { height: 6px; background: rgba(255,255,255,0.1); border-radius: 3px; flex: 1; overflow: hidden; }
.battery-fill { height: 100%; background: ${batt}30 ? '#f5a623' : '#4C7899'; width: ${batt}%; border-radius: 3px; transition: width 0.3s; }
</style>
</head>
<body>
<div class="panel">
    <div class="header">
        <h2>Control Centre</h2>
        <span class="date">${date_str}</span>
    </div>
    <div class="toggles">
        <button class="toggle-btn ${wifi}" onclick="fetch('/toggle/wifi')">📶 WiFi</button>
        <button class="toggle-btn ${bt}" onclick="fetch('/toggle/bluetooth')">🅱️ Bluetooth</button>
        <button class="toggle-btn ${dnd}" onclick="fetch('/toggle/dnd')">🔕 DND</button>
        <button class="toggle-btn ${dark}" onclick="fetch('/toggle/dark')">🌙 Dark</button>
        <button class="toggle-btn" onclick="fetch('/toggle/power')">⚡ ${power_mode}</button>
        <button class="toggle-btn" onclick="fetch('/toggle/airplane')">✈️ Airplane</button>
    </div>
    <div class="sliders">
        <div class="slider-group">
            <label>🔊 Volume <span>${vol}%</span></label>
            <input type="range" min="0" max="100" value="${vol}" onchange="fetch('/volume/'+this.value)">
        </div>
        <div class="slider-group">
            <label>☀️ Brightness <span>${bright}%</span></label>
            <input type="range" min="0" max="100" value="${bright}" onchange="fetch('/brightness/'+this.value)">
        </div>
    </div>
    <div class="system-info">
        <div class="battery-widget">🔋 ${batt}% <div class="battery-level"><div class="battery-fill"></div></div></div>
        Mode: ${power_mode}
    </div>
</div>
</body>
</html>
HTML
    echo "Panel generated at $CACHE_DIR/panel.html"
}

# Serve simple HTTP API for control centre
serve_api() {
    local port="${1:-9877}"
    echo "Starting Olarila Control Centre API on port $port..."
    
    while true; do
        nc -l -p "$port" -e /bin/bash -c '
            read req
            path=$(echo "$req" | awk "{print \$2}")
            case "$path" in
                /toggle/wifi)    toggle_wifi ;;
                /toggle/bluetooth) toggle_bluetooth ;;
                /toggle/dnd)     toggle_dnd ;;
                /toggle/dark)    toggle_dark_mode ;;
                /toggle/power)   cycle_power_mode ;;
                /volume/*)       vol=$(echo "$path" | cut -d/ -f3); pactl set-sink-volume @DEFAULT_SINK@ ${vol}% 2>/dev/null ;;
                /brightness/*)   bright=$(echo "$path" | cut -d/ -f3); brightnessctl s ${bright}% 2>/dev/null ;;
            esac
            generate_panel
            echo -e "HTTP/1.1 200 OK\r\nContent-Type: text/html\r\n\r\n$(cat $CACHE_DIR/panel.html)"
        ' 2>/dev/null
    done
}

main() {
    init
    case "${1:-}" in
        show|panel)
            generate_panel
            xdg-open "$CACHE_DIR/panel.html" 2>/dev/null
            ;;
        serve|api)
            serve_api "${2:-9877}"
            ;;
        toggle-wifi)
            toggle_wifi
            ;;
        toggle-bt)
            toggle_bluetooth
            ;;
        toggle-dnd)
            toggle_dnd
            ;;
        toggle-dark)
            toggle_dark_mode
            ;;
        cycle-power)
            cycle_power_mode
            ;;
        *)
            echo "Olarila Control Centre"
            echo "Usage: olarila-control-centre [command]"
            echo "  show          Display control panel"
            echo "  serve [port]  Start API server"
            echo "  toggle-wifi   Toggle WiFi"
            echo "  toggle-bt     Toggle Bluetooth"
            echo "  toggle-dnd    Toggle Do Not Disturb"
            echo "  toggle-dark   Toggle Dark Mode"
            echo "  cycle-power   Cycle power mode"
            ;;
    esac
}

main "$@"
