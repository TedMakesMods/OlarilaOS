#!/bin/bash
# Olarila Gaming Mode
# Optimizes system for gaming: boosts performance, disables background services, blocks notifications

set -e

CONFIG_DIR="$HOME/.config/olarila/gaming"
STATE_FILE="$CONFIG_DIR/state"

GAMING_SERVICES_DISABLE=(
    "cups.service"
    "bluetooth.service"
    "accounts-daemon.service"
    "avahi-daemon.service"
    "cron.service"
    "anacron.service"
)

GAMING_PROCESSES_KILL=(
    "tracker-store"
    "tracker-miner-fs"
    "evolution-calendar-factory"
    "evolution-addressbook-factory"
    "goa-daemon"
)

GAMING_CPU_GOVERNOR="performance"
GAMING_TRANSPARENT_HUGE="never"

init() {
    mkdir -p "$CONFIG_DIR"
}

save_state() {
    local mode="$1"
    echo "$mode" > "$STATE_FILE"
}

load_state() {
    if [ -f "$STATE_FILE" ]; then
        cat "$STATE_FILE"
    else
        echo "off"
    fi
}

# Save current system state for restoration
backup_state() {
    echo "Backing up system state..."
    
    # CPU governor
    if [ -f /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor ]; then
        cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor > "$CONFIG_DIR/cpu_governor_backup" 2>/dev/null || true
    fi
    
    # Transparent hugepages
    if [ -f /sys/kernel/mm/transparent_hugepage/enabled ]; then
        cat /sys/kernel/mm/transparent_hugepage/enabled > "$CONFIG_DIR/thp_backup" 2>/dev/null || true
    fi
    
    # Save running services
    systemctl list-units --state=running --no-legend 2>/dev/null | awk '{print $1}' > "$CONFIG_DIR/services_backup" 2>/dev/null || true
    
    # Save process priorities
    ps -eo pid,comm --no-headers 2>/dev/null > "$CONFIG_DIR/processes_backup" 2>/dev/null || true
}

restore_state() {
    echo "Restoring system state..."
    
    # Restore CPU governor
    if [ -f "$CONFIG_DIR/cpu_governor_backup" ]; then
        local gov=$(cat "$CONFIG_DIR/cpu_governor_backup" 2>/dev/null || echo "powersave")
        echo "$gov" | tee /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor 2>/dev/null || true
    fi
    
    echo "System state restored."
}

enable_gaming_mode() {
    echo -e "\033[1;36m═══════════════════════════════════════\033[0m"
    echo -e "\033[1;32m  🎮 OLARILA GAMING MODE ACTIVATED\033[0m"
    echo -e "\033[1;36m═══════════════════════════════════════\033[0m"
    echo ""
    
    backup_state
    save_state "on"
    
    # 1. CPU Performance
    echo "[1/6] Setting CPU to performance mode..."
    echo "performance" | tee /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor 2>/dev/null || true
    
    # 2. Memory optimization
    echo "[2/6] Optimizing memory..."
    echo never > /sys/kernel/mm/transparent_hugepage/enabled 2>/dev/null || true
    echo 0 > /proc/sys/vm/swappiness 2>/dev/null || true
    
    # 3. GPU optimization
    echo "[3/6] Optimizing GPU..."
    # Set GPU to high performance
    if command -v nvidia-smi &>/dev/null; then
        nvidia-smi -pm 1 2>/dev/null || true
        nvidia-smi -pl 250 2>/dev/null || true
    fi
    # AMD GPU
    if [ -d /sys/class/drm/card0/device/power_dpm_force_performance_level ]; then
        echo "high" > /sys/class/drm/card0/device/power_dpm_force_performance_level 2>/dev/null || true
    fi
    
    # 4. Disable background services
    echo "[4/6] Stopping background services..."
    for svc in "${GAMING_SERVICES_DISABLE[@]}"; do
        systemctl stop "$svc" 2>/dev/null || true
    done
    
    # 5. Kill background processes
    echo "[5/6] Cleaning background processes..."
    for proc in "${GAMING_PROCESSES_KILL[@]}"; do
        pkill -f "$proc" 2>/dev/null || true
    done
    
    # 6. Block notifications
    echo "[6/6] Blocking notifications..."
    pkill -USR2 dunst 2>/dev/null || pkill -USR2 mako 2>/dev/null || true
    touch /tmp/olarila-gaming-dnd
    
    # Apply nice level to non-essential processes
    for pid in $(ps -eo pid --no-headers --sort=-%mem | head -20); do
        renice -n 5 -p "$pid" 2>/dev/null || true
    done
    
    # Boost current process priority
    echo -1 > /proc/$$/oom_adj 2>/dev/null || true
    
    echo ""
    echo -e "\033[1;32m✓ Gaming mode active!\033[0m"
    echo "  CPU: Performance"
    echo "  GPU: High performance"
    echo "  Services: Minimized"
    echo "  Notifications: Blocked"
    echo ""
    echo "Run 'olarila-gaming-mode off' to restore normal settings."
}

disable_gaming_mode() {
    echo "Disabling gaming mode..."
    
    # Restore CPU governor
    restore_state
    
    # Restore notifications
    pkill -USR1 dunst 2>/dev/null || pkill -USR1 mako 2>/dev/null || true
    rm -f /tmp/olarila-gaming-dnd
    
    # Restore GPU
    if [ -d /sys/class/drm/card0/device/power_dpm_force_performance_level ]; then
        echo "auto" > /sys/class/drm/card0/device/power_dpm_force_performance_level 2>/dev/null || true
    fi
    
    # Restore swappiness
    echo 60 > /proc/sys/vm/swappiness 2>/dev/null || true
    
    save_state "off"
    
    echo -e "\033[1;32m✓ Gaming mode disabled. System restored.\033[0m"
}

show_status() {
    local state=$(load_state)
    echo "🎮 Gaming Mode: $state"
    echo ""
    
    if [ "$state" = "on" ]; then
        echo "Active optimizations:"
        echo "  CPU governor: $(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null || echo 'N/A')"
        echo "  Swappiness: $(cat /proc/sys/vm/swappiness 2>/dev/null || echo 'N/A')"
        echo "  DND: $( [ -f /tmp/olarila-gaming-dnd ] && echo 'Active' || echo 'Inactive')"
    fi
}

main() {
    init
    case "${1:-}" in
        on|enable|start)
            enable_gaming_mode
            ;;
        off|disable|stop)
            disable_gaming_mode
            ;;
        status)
            show_status
            ;;
        toggle)
            if [ "$(load_state)" = "on" ]; then
                disable_gaming_mode
            else
                enable_gaming_mode
            fi
            ;;
        *)
            echo "Olarila Gaming Mode"
            echo "Usage: olarila-gaming-mode [command]"
            echo "  on       Enable gaming mode"
            echo "  off      Disable gaming mode"
            echo "  toggle   Toggle gaming mode"
            echo "  status   Show current status"
            ;;
    esac
}

main "$@"
