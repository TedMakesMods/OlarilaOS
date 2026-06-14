#!/bin/bash
# Olarila Settings - GUI Settings Application
# Central control hub with macOS-style preferences

CONFIG_DIR="$HOME/.config/olarila/settings"
CACHE_DIR="$HOME/.cache/olarila/settings"

init() { mkdir -p "$CONFIG_DIR" "$CACHE_DIR"; }

generate_settings_ui() {
    local html_file="$CACHE_DIR/settings.html"
    local section="${1:-general}"
    
    # Get current system info
    local hostname=$(hostname 2>/dev/null || echo "olarila-os")
    local kernel=$(uname -r 2>/dev/null || echo "N/A")
    local mem=$(free -h 2>/dev/null | awk '/^Mem:/{print $2}' || echo "N/A")
    local cpu=$(cat /proc/cpuinfo 2>/dev/null | grep "model name" | head -1 | cut -d: -f2 | sed 's/^ //' || echo "Unknown CPU")
    local disk=$(df -h / 2>/dev/null | awk 'NR==2{print $2}' || echo "N/A")
    local os_version="OlarilaOS 0.1.0 Genesis"
    
    # Build the HTML application
    cat > "$html_file" << 'HTMLMAIN'
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Olarila Settings</title>
<style>
* { margin: 0; padding: 0; box-sizing: border-box; }
:root {
    --bg: #1a1a2e;
    --bg2: #16213e;
    --surface: rgba(255,255,255,0.04);
    --surface-hover: rgba(255,255,255,0.07);
    --accent: #4C7899;
    --accent-hover: #5a8ab0;
    --text: #fff;
    --text2: #aaa;
    --text3: #666;
    --danger: #ff5e57;
    --success: #2d8a4e;
    --radius: 12px;
}
body {
    font-family: -apple-system, BlinkMacSystemFont, 'Inter', 'Segoe UI', sans-serif;
    background: var(--bg);
    color: var(--text);
    margin: 0; padding: 0;
    display: flex;
    height: 100vh;
    overflow: hidden;
}
/* Sidebar */
.sidebar {
    width: 240px;
    background: var(--bg2);
    padding: 20px 0;
    border-right: 1px solid rgba(255,255,255,0.06);
    overflow-y: auto;
    flex-shrink: 0;
}
.sidebar-header {
    padding: 0 20px 20px;
    border-bottom: 1px solid rgba(255,255,255,0.06);
    margin-bottom: 8px;
}
.sidebar-header h1 { font-size: 18px; font-weight: 700; }
.sidebar-header p { font-size: 11px; color: var(--text3); margin-top: 4px; }
.sidebar-item {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 10px 20px;
    cursor: pointer;
    font-size: 14px;
    color: var(--text2);
    transition: all 0.15s;
    border-left: 3px solid transparent;
}
.sidebar-item:hover { background: var(--surface-hover); color: var(--text); }
.sidebar-item.active {
    background: var(--surface);
    color: var(--text);
    border-left-color: var(--accent);
}
.sidebar-item .icon { font-size: 18px; width: 24px; text-align: center; }
/* Main content */
.main {
    flex: 1;
    padding: 30px 40px;
    overflow-y: auto;
}
.main h2 { font-size: 22px; margin-bottom: 24px; font-weight: 600; }
.section { display: none; }
.section.active { display: block; }
/* Cards */
.card {
    background: var(--surface);
    border-radius: var(--radius);
    padding: 20px;
    margin-bottom: 16px;
    border: 1px solid rgba(255,255,255,0.04);
}
.card h3 { font-size: 15px; margin-bottom: 16px; font-weight: 500; }
.row {
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 12px 0;
    border-bottom: 1px solid rgba(255,255,255,0.04);
}
.row:last-child { border-bottom: none; }
.row-label { font-size: 14px; }
.row-desc { font-size: 12px; color: var(--text3); margin-top: 2px; }
.row-value { font-size: 14px; color: var(--text2); }
/* Toggle */
.toggle {
    width: 44px; height: 24px;
    background: rgba(255,255,255,0.15);
    border-radius: 12px;
    cursor: pointer;
    position: relative;
    transition: all 0.3s;
    flex-shrink: 0;
}
.toggle.active { background: var(--accent); }
.toggle::after {
    content: '';
    position: absolute;
    top: 2px; left: 2px;
    width: 20px; height: 20px;
    border-radius: 50%;
    background: white;
    transition: all 0.3s;
    box-shadow: 0 1px 3px rgba(0,0,0,0.2);
}
.toggle.active::after { left: 22px; }
/* Button */
button {
    background: var(--accent);
    color: white;
    border: none;
    padding: 10px 20px;
    border-radius: 8px;
    cursor: pointer;
    font-size: 14px;
    transition: all 0.2s;
}
button:hover { background: var(--accent-hover); }
button.danger { background: var(--danger); }
button.success { background: var(--success); }
button.outline {
    background: transparent;
    border: 1px solid rgba(255,255,255,0.15);
    color: var(--text);
}
button.outline:hover { border-color: var(--accent); color: var(--accent); }
/* Select */
select {
    background: var(--surface);
    color: var(--text);
    border: 1px solid rgba(255,255,255,0.1);
    padding: 6px 12px;
    border-radius: 6px;
    font-size: 13px;
    outline: none;
}
select:focus { border-color: var(--accent); }
/* Input */
input[type=text], input[type=password] {
    background: var(--surface);
    color: var(--text);
    border: 1px solid rgba(255,255,255,0.1);
    padding: 8px 12px;
    border-radius: 6px;
    font-size: 13px;
    outline: none;
    width: 200px;
}
input[type=text]:focus, input[type=password]:focus { border-color: var(--accent); }
/* Info Grid */
.info-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(200px,1fr)); gap: 12px; }
.info-item {
    background: var(--surface);
    border-radius: 8px;
    padding: 16px;
    text-align: center;
}
.info-item .value { font-size: 20px; font-weight: 600; margin-bottom: 4px; }
.info-item .label { font-size: 11px; color: var(--text3); }
/* Slider */
input[type=range] {
    width: 200px; height: 4px;
    -webkit-appearance: none; appearance: none;
    background: rgba(255,255,255,0.15);
    border-radius: 2px; outline: none;
}
input[type=range]::-webkit-slider-thumb {
    -webkit-appearance: none; width: 16px; height: 16px;
    border-radius: 50%; background: var(--accent); cursor: pointer;
}
/* Scrollbar */
::-webkit-scrollbar { width: 6px; }
::-webkit-scrollbar-track { background: transparent; }
::-webkit-scrollbar-thumb { background: rgba(255,255,255,0.1); border-radius: 3px; }
::-webkit-scrollbar-thumb:hover { background: rgba(255,255,255,0.2); }
</style>
</head>
<body>

<div class="sidebar">
    <div class="sidebar-header">
        <h1>⚙ Settings</h1>
        <p>OlarilaOS 0.1.0</p>
    </div>
    <div class="sidebar-item active" onclick="showSection('general')">
        <span class="icon">ℹ</span> General
    </div>
    <div class="sidebar-item" onclick="showSection('display')">
        <span class="icon">🖥</span> Display
    </div>
    <div class="sidebar-item" onclick="showSection('sound')">
        <span class="icon">🔊</span> Sound
    </div>
    <div class="sidebar-item" onclick="showSection('network')">
        <span class="icon">📶</span> Network
    </div>
    <div class="sidebar-item" onclick="showSection('privacy')">
        <span class="icon">🔒</span> Privacy & Security
    </div>
    <div class="sidebar-item" onclick="showSection('power')">
        <span class="icon">🔋</span> Power
    </div>
    <div class="sidebar-item" onclick="showSection('users')">
        <span class="icon">👤</span> Users & Accounts
    </div>
    <div class="sidebar-item" onclick="showSection('storage')">
        <span class="icon">💾</span> Storage
    </div>
    <div class="sidebar-item" onclick="showSection('updates')">
        <span class="icon">🔄</span> Updates
    </div>
    <div class="sidebar-item" onclick="showSection('apps')">
        <span class="icon">📦</span> Apps
    </div>
    <div class="sidebar-item" onclick="showSection('about')">
        <span class="icon">📋</span> About
    </div>
</div>

<div class="main">
    <!-- General -->
    <div id="section-general" class="section active">
        <h2>General</h2>
        <div class="card">
            <h3>System Info</h3>
            <div class="info-grid" id="sysinfo"></div>
        </div>
        <div class="card">
            <h3>Appearance</h3>
            <div class="row">
                <div><div class="row-label">Theme</div><div class="row-desc">Choose light or dark appearance</div></div>
                <select onchange="fetch('/setting/theme/'+this.value)">
                    <option>Dark</option>
                    <option>Light</option>
                    <option>Auto</option>
                </select>
            </div>
            <div class="row">
                <div><div class="row-label">Accent Color</div><div class="row-desc">Choose your accent color</div></div>
                <input type="color" value="#4C7899" onchange="fetch('/setting/accent/'+this.value.replace('#',''))">
            </div>
            <div class="row">
                <div><div class="row-label">Language</div><div class="row-desc">System language</div></div>
                <select>
                    <option>English (US)</option>
                    <option>Español</option>
                    <option>Português</option>
                    <option>Français</option>
                    <option>Deutsch</option>
                </select>
            </div>
        </div>
    </div>

    <!-- Display -->
    <div id="section-display" class="section">
        <h2>Display</h2>
        <div class="card">
            <h3>Resolution</h3>
            <div class="row">
                <div><div class="row-label">Current Resolution</div></div>
                <span class="row-value">1920 × 1080</span>
            </div>
            <div class="row">
                <div><div class="row-label">Refresh Rate</div></div>
                <select><option>60 Hz</option><option>120 Hz</option><option>144 Hz</option><option>240 Hz</option></select>
            </div>
            <div class="row">
                <div><div class="row-label">Scale</div></div>
                <select><option>100%</option><option>125%</option><option>150%</option><option>200%</option></select>
            </div>
        </div>
        <div class="card">
            <h3>Night Mode</h3>
            <div class="row">
                <div><div class="row-label">Night Shift</div><div class="row-desc">Reduce blue light at night</div></div>
                <div class="toggle" onclick="this.classList.toggle('active')"></div>
            </div>
            <div class="row">
                <div><div class="row-label">Schedule</div></div>
                <select><option>Sunset to Sunrise</option><option>Custom</option><option>Off</option></select>
            </div>
        </div>
    </div>

    <!-- Sound -->
    <div id="section-sound" class="section">
        <h2>Sound</h2>
        <div class="card">
            <h3>Output</h3>
            <div class="row">
                <div><div class="row-label">Output Device</div></div>
                <select><option>Built-in Speakers</option><option>Headphones</option><option>HDMI</option></select>
            </div>
            <div class="row">
                <div><div class="row-label">Volume</div></div>
                <input type="range" value="70">
            </div>
        </div>
        <div class="card">
            <h3>Input</h3>
            <div class="row">
                <div><div class="row-label">Input Device</div></div>
                <select><option>Built-in Microphone</option><option>External Mic</option></select>
            </div>
            <div class="row">
                <div><div class="row-label">Microphone Volume</div></div>
                <input type="range" value="80">
            </div>
        </div>
        <div class="card">
            <h3>System Sounds</h3>
            <div class="row">
                <div><div class="row-label">Play user interface sound effects</div></div>
                <div class="toggle active" onclick="this.classList.toggle('active')"></div>
            </div>
            <div class="row">
                <div><div class="row-label">Play sound on startup</div></div>
                <div class="toggle active" onclick="this.classList.toggle('active')"></div>
            </div>
        </div>
    </div>

    <!-- Network -->
    <div id="section-network" class="section">
        <h2>Network</h2>
        <div class="card">
            <h3>WiFi</h3>
            <div class="row">
                <div><div class="row-label">WiFi</div></div>
                <div class="toggle active" onclick="this.classList.toggle('active'); fetch('/toggle/wifi')"></div>
            </div>
            <div class="row">
                <div><div class="row-label">Connected to</div></div>
                <span class="row-value" id="wifi-ssid">Home Network</span>
            </div>
            <button class="outline" style="margin-top:8px">Join Other Network...</button>
        </div>
        <div class="card">
            <h3>Bluetooth</h3>
            <div class="row">
                <div><div class="row-label">Bluetooth</div></div>
                <div class="toggle" onclick="this.classList.toggle('active'); fetch('/toggle/bluetooth')"></div>
            </div>
        </div>
        <div class="card">
            <h3>VPN</h3>
            <div class="row">
                <div><div class="row-label">VPN Status</div><div class="row-desc">Not connected</div></div>
                <button class="outline">Add VPN</button>
            </div>
        </div>
        <div class="card">
            <h3>Firewall</h3>
            <div class="row">
                <div><div class="row-label">Firewall</div><div class="row-desc">Protect your system from network threats</div></div>
                <div class="toggle active" onclick="this.classList.toggle('active')"></div>
            </div>
        </div>
    </div>

    <!-- Privacy -->
    <div id="section-privacy" class="section">
        <h2>Privacy & Security</h2>
        <div class="card">
            <h3>Permissions</h3>
            <div class="row">
                <div><div class="row-label">Camera</div><div class="row-desc">Allow apps to use your camera</div></div>
                <div class="toggle" onclick="this.classList.toggle('active')"></div>
            </div>
            <div class="row">
                <div><div class="row-label">Microphone</div><div class="row-desc">Allow apps to use your microphone</div></div>
                <div class="toggle active" onclick="this.classList.toggle('active')"></div>
            </div>
            <div class="row">
                <div><div class="row-label">Files</div><div class="row-desc">Control file access for apps</div></div>
                <div class="toggle active" onclick="this.classList.toggle('active')"></div>
            </div>
            <div class="row">
                <div><div class="row-label">Notifications</div><div class="row-desc">Allow apps to send notifications</div></div>
                <div class="toggle active" onclick="this.classList.toggle('active')"></div>
            </div>
            <div class="row">
                <div><div class="row-label">Location</div><div class="row-desc">Allow apps to access your location</div></div>
                <div class="toggle" onclick="this.classList.toggle('active')"></div>
            </div>
        </div>
        <div class="card">
            <h3>Security</h3>
            <div class="row">
                <div><div class="row-label">Encryption</div><div class="row-desc">Encrypt your home directory</div></div>
                <button class="outline">Enable Encryption</button>
            </div>
            <div class="row">
                <div><div class="row-label">Lock Screen</div><div class="row-desc">Require password after sleep or screensaver</div></div>
                <div class="toggle active" onclick="this.classList.toggle('active')"></div>
            </div>
            <div class="row">
                <div><div class="row-label">Guest Mode</div><div class="row-desc">Allow guest users to log in</div></div>
                <div class="toggle" onclick="this.classList.toggle('active')"></div>
            </div>
        </div>
    </div>

    <!-- Power -->
    <div id="section-power" class="section">
        <h2>Power</h2>
        <div class="card">
            <h3>Power Mode</h3>
            <div class="row">
                <div><div class="row-label">Performance</div><div class="row-desc">Maximum performance, higher power usage</div></div>
                <div class="toggle" onclick="selectPowerMode('performance',this)"></div>
            </div>
            <div class="row">
                <div><div class="row-label">Balanced</div><div class="row-desc">Best balance of performance and power</div></div>
                <div class="toggle active" onclick="selectPowerMode('balanced',this)"></div>
            </div>
            <div class="row">
                <div><div class="row-label">Battery Saver</div><div class="row-desc">Extend battery life, reduce performance</div></div>
                <div class="toggle" onclick="selectPowerMode('battery',this)"></div>
            </div>
        </div>
        <div class="card">
            <h3>Battery</h3>
            <div class="row">
                <div><div class="row-label">Battery Percentage</div><div class="row-desc" id="battery-status">N/A</div></div>
            </div>
            <div class="row">
                <div><div class="row-label">Low Battery Warning</div><div class="row-desc">Alert when battery is low</div></div>
                <div class="toggle active" onclick="this.classList.toggle('active')"></div>
            </div>
        </div>
    </div>

    <!-- Users -->
    <div id="section-users" class="section">
        <h2>Users & Accounts</h2>
        <div class="card">
            <h3>Current User</h3>
            <div class="row">
                <div><div class="row-label">Username</div></div>
                <span class="row-value" id="current-user"></span>
            </div>
            <div class="row">
                <div><div class="row-label">Change Password</div></div>
                <button class="outline">Change</button>
            </div>
            <div class="row">
                <div><div class="row-label">Profile Picture</div></div>
                <button class="outline">Edit</button>
            </div>
        </div>
        <div class="card">
            <h3>Other Users</h3>
            <div class="row">
                <div><div class="row-label">Guest User</div><div class="row-desc">Allow guest access without password</div></div>
                <div class="toggle" onclick="this.classList.toggle('active')"></div>
            </div>
            <button class="outline" style="margin-top:8px">+ Add User</button>
        </div>
    </div>

    <!-- Storage -->
    <div id="section-storage" class="section">
        <h2>Storage</h2>
        <div class="card">
            <div class="info-grid" id="storage-info"></div>
        </div>
        <div class="card">
            <h3>Disk Usage</h3>
            <div style="height:8px;background:rgba(255,255,255,0.1);border-radius:4px;overflow:hidden">
                <div style="height:100%;width:45%;background:var(--accent);border-radius:4px;transition:width 0.3s"></div>
            </div>
            <div style="display:flex;justify-content:space-between;margin-top:8px;font-size:12px;color:var(--text3)">
                <span>Used: 45%</span>
                <span>Free: 55%</span>
            </div>
        </div>
        <div class="card">
            <h3>Snapshots</h3>
            <div class="row">
                <div><div class="row-label">Automatic Snapshots</div><div class="row-desc">Regularly snapshot your system for rollback</div></div>
                <div class="toggle active" onclick="this.classList.toggle('active')"></div>
            </div>
            <button class="outline" style="margin-top:8px">Create Snapshot</button>
            <button class="outline" style="margin-left:8px">Browse Snapshots</button>
        </div>
    </div>

    <!-- Updates -->
    <div id="section-updates" class="section">
        <h2>Updates</h2>
        <div class="card">
            <h3>System Updates</h3>
            <div class="row">
                <div><div class="row-label">Automatic Updates</div><div class="row-desc">Download and install updates automatically</div></div>
                <div class="toggle active" onclick="this.classList.toggle('active')"></div>
            </div>
            <div class="row">
                <div><div class="row-label">Update Channel</div></div>
                <select><option>Stable (Recommended)</option><option>Beta</option><option>Developer (Unstable)</option></select>
            </div>
            <div class="row">
                <div><div class="row-label">Last checked</div></div>
                <span class="row-value">Today at 09:00</span>
            </div>
            <button style="margin-top:8px;width:100%">Check for Updates</button>
        </div>
        <div class="card">
            <h3>Rollback</h3>
            <div class="row">
                <div><div class="row-label">System Rollback</div><div class="row-desc">Revert to a previous system state</div></div>
                <button class="danger">Rollback</button>
            </div>
        </div>
    </div>

    <!-- Apps -->
    <div id="section-apps" class="section">
        <h2>Apps</h2>
        <div class="card">
            <h3>Default Apps</h3>
            <div class="row">
                <div><div class="row-label">Web Browser</div></div>
                <select><option>Olarila Web</option><option>Firefox</option><option>Chromium</option></select>
            </div>
            <div class="row">
                <div><div class="row-label">Email Client</div></div>
                <select><option>Olarila Mail</option><option>Thunderbird</option></select>
            </div>
            <div class="row">
                <div><div class="row-label">Music Player</div></div>
                <select><option>Olarila Media Player</option><option>Rhythmbox</option></select>
            </div>
            <div class="row">
                <div><div class="row-label">Video Player</div></div>
                <select><option>Olarila Media Player</option><option>VLC</option></select>
            </div>
        </div>
        <div class="card">
            <h3>Installed Apps</h3>
            <p style="color:var(--text3);font-size:13px">Manage your installed applications</p>
            <button class="outline" style="margin-top:8px" onclick="fetch('/appstore')">Open App Store</button>
        </div>
    </div>

    <!-- About -->
    <div id="section-about" class="section">
        <h2>About</h2>
        <div class="card" style="text-align:center;padding:40px">
            <div style="font-size:48px;margin-bottom:16px">⬡</div>
            <h3>OlarilaOS</h3>
            <p style="color:var(--text3);margin:8px 0">Version 0.1.0 (Genesis)</p>
            <p style="color:var(--text3);font-size:13px">A modern operating system for everyone</p>
            <div class="info-grid" style="margin-top:24px;text-align:left" id="about-info"></div>
        </div>
    </div>
</div>

<script>
// Show section
function showSection(name) {
    document.querySelectorAll('.section').forEach(s => s.classList.remove('active'));
    document.querySelectorAll('.sidebar-item').forEach(i => i.classList.remove('active'));
    document.getElementById('section-' + name).classList.add('active');
    event.currentTarget.classList.add('active');
}

// Select power mode
function selectPowerMode(mode, el) {
    document.querySelectorAll('#section-power .toggle').forEach(t => t.classList.remove('active'));
    el.classList.add('active');
    fetch('/power/' + mode);
}

// Populate system info
fetch('/api/sysinfo')
    .then(r => r.json())
    .catch(() => ({
        hostname: 'olarila-os',
        kernel: 'Linux 6.6.x',
        os: 'OlarilaOS 0.1.0 Genesis',
        cpu: 'Loading...',
        mem: 'N/A',
        disk: 'N/A'
    }))
    .then(data => {
        document.getElementById('sysinfo').innerHTML = [
            { label: 'OS', value: data.os },
            { label: 'Kernel', value: data.kernel },
            { label: 'CPU', value: data.cpu },
            { label: 'Memory', value: data.mem },
            { label: 'Disk', value: data.disk },
            { label: 'Hostname', value: data.hostname }
        ].map(i => '<div class="info-item"><div class="value">' + i.value + '</div><div class="label">' + i.label + '</div></div>').join('');
    });

document.getElementById('current-user').textContent = window.env?.USER || 'user';
document.getElementById('battery-status').textContent = navigator.getBattery ? 'Monitoring...' : 'N/A';
document.getElementById('about-info').innerHTML = [
    { label: 'OS', value: 'OlarilaOS 0.1.0' },
    { label: 'Kernel', value: 'Linux 6.6.x' },
    { label: 'Architecture', value: 'x86_64' },
    { label: 'Desktop', value: 'Olarila Desktop (Wayland)' },
    { label: 'Display Server', value: 'Wayland' },
    { label: 'Init System', value: 'systemd' }
].map(i => '<div class="row"><div class="row-label">' + i.label + '</div><span class="row-value">' + i.value + '</span></div>').join('');
document.getElementById('storage-info').innerHTML = [
    { label: 'Total', value: '256 GB' },
    { label: 'Used', value: '115 GB' },
    { label: 'Available', value: '141 GB' },
    { label: 'Filesystem', value: 'Btrfs' }
].map(i => '<div class="info-item"><div class="value">' + i.value + '</div><div class="label">' + i.label + '</div></div>').join('');
</script>
</body>
</html>
HTMLMAIN

    xdg-open "$html_file" 2>/dev/null || echo "Settings UI: $html_file"
}

# Serve settings API
serve_api() {
    local port="${1:-9878}"
    echo "Starting Olarila Settings API on port $port..."
    python3 -c "
import http.server, json, os, subprocess, sys

class SettingsAPI(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        path = self.path
        if path == '/api/sysinfo':
            data = {
                'hostname': os.uname().nodename,
                'kernel': os.uname().release,
                'os': 'OlarilaOS 0.1.0 Genesis',
                'cpu': 'Loading...',
                'mem': 'N/A',
                'disk': 'N/A'
            }
            try:
                with open('/proc/cpuinfo') as f:
                    for line in f:
                        if line.startswith('model name'):
                            data['cpu'] = line.split(':')[1].strip()
                            break
            except: pass
            try:
                r = subprocess.run(['free', '-h'], capture_output=True, text=True)
                data['mem'] = r.stdout.split()[7] if r.stdout else 'N/A'
            except: pass
            try:
                r = subprocess.run(['df', '-h', '/'], capture_output=True, text=True)
                data['disk'] = r.stdout.split()[1] if r.stdout else 'N/A'
            except: pass
            self.send_json(data)
        else:
            self.send_json({'status': 'ok', 'message': 'Settings API'})
    
    def send_json(self, data):
        self.send_response(200)
        self.send_header('Content-Type', 'application/json')
        self.end_headers()
        self.wfile.write(json.dumps(data).encode())
    
    def log_message(self, format, *args):
        pass

server = http.server.HTTPServer(('localhost', $port), SettingsAPI)
print(f'Settings API on port $port')
server.serve_forever()
" &
}

main() {
    init
    case "${1:-}" in
        gui|ui|open)
            generate_settings_ui "${2:-general}"
            ;;
        serve|api)
            serve_api "${2:-9878}"
            ;;
        *)
            generate_settings_ui "general"
            ;;
    esac
}

main "$@"
