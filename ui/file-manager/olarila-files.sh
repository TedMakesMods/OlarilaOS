#!/bin/bash
# Olarila Files - Modern File Manager
# Dual-pane, tabs, search, previews, cloud hooks

CONFIG_DIR="$HOME/.config/olarila/files"
CACHE_DIR="$HOME/.cache/olarila/files"
FALLBACK_TERMINAL="${TERMINAL:-foot}"

init() {
    mkdir -p "$CONFIG_DIR" "$CACHE_DIR"
}

find_engine() {
    if command -v nautilus &>/dev/null; then echo "nautilus"
    elif command -v thunar &>/dev/null; then echo "thunar"
    elif command -v nemo &>/dev/null; then echo "nemo"
    elif command -v dolphin &>/dev/null; then echo "dolphin"
    elif command -v pcmanfm &>/dev/null; then echo "pcmanfm"
    elif command -v ranger &>/dev/null; then echo "ranger"
    elif command -v lf &>/dev/null; then echo "lf"
    else echo ""; fi
}

# HTML-based file manager fallback (opens in browser)
launch_html_fm() {
    local start_dir="${1:-$HOME}"
    local html_file="$CACHE_DIR/files.html"
    
    # Generate file listing
    local file_list=""
    local current_dir=$(realpath "$start_dir")
    local parent_dir=$(dirname "$current_dir")
    
    file_list+="<div class='path'>📁 <a href='#' onclick='loadDir(\"$parent_dir\")'>..</a> / $(basename $current_dir)</div>"
    
    while IFS= read -r -d '' item; do
        local name=$(basename "$item")
        local icon="📄"
        [ -d "$item" ] && icon="📁"
        [ -x "$item" ] && ! [ -d "$item" ] && icon="⚙"
        case "$name" in
            *.mp3|*.wav|*.flac|*.m4a) icon="🎵" ;;
            *.mp4|*.mkv|*.avi|*.mov)  icon="🎬" ;;
            *.jpg|*.png|*.gif|*.bmp)  icon="🖼" ;;
            *.pdf)                    icon="📕" ;;
            *.zip|*.tar|*.gz)         icon="🗜" ;;
            *.sh)                     icon="⚡" ;;
            *.py|*.js|*.rs|*.c|*.cpp) icon="💻" ;;
        esac
        file_list+="<div class='file' onclick='loadDir(\"$item\")'>$icon <span>$name</span></div>"
    done < <(find "$current_dir" -maxdepth 1 -not -name ".*" -print0 | sort -z)
    
    cat > "$html_file" << HTML
<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>Olarila Files - $(basename $current_dir)</title>
<style>
* { margin: 0; padding: 0; box-sizing: border-box; }
body {
    font-family: -apple-system, BlinkMacSystemFont, 'Inter', sans-serif;
    background: #1a1a2e; color: #fff; padding: 20px;
}
.toolbar {
    display: flex; gap: 8px; align-items: center;
    padding-bottom: 16px; border-bottom: 1px solid rgba(255,255,255,0.08);
    margin-bottom: 16px; flex-wrap: wrap;
}
.btn {
    background: rgba(255,255,255,0.08); border: none; color: #fff;
    padding: 8px 16px; border-radius: 8px; cursor: pointer; font-size: 13px;
    transition: all 0.2s;
}
.btn:hover { background: rgba(255,255,255,0.12); }
.path-bar {
    flex: 1; background: rgba(255,255,255,0.05);
    padding: 8px 12px; border-radius: 8px; font-size: 13px;
    color: #aaa; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;
}
.path { font-size: 13px; color: #4C7899; margin-bottom: 12px; padding: 8px 0; }
.files { display: grid; grid-template-columns: repeat(auto-fill, minmax(180px,1fr)); gap: 4px; }
.file {
    padding: 10px 12px; border-radius: 8px; cursor: pointer;
    font-size: 13px; transition: all 0.15s;
    display: flex; align-items: center; gap: 8px;
}
.file:hover { background: rgba(255,255,255,0.06); }
</style>
</head>
<body>
<div class="toolbar">
    <button class="btn" onclick="history.back()">← Back</button>
    <button class="btn" onclick="loadDir('$HOME')">🏠 Home</button>
    <input id="search" class="path-bar" placeholder="Search files..." style="border:none" oninput="filter(this.value)">
    <button class="btn" onclick="loadDir('$current_dir')">↻ Refresh</button>
</div>
<div id="file-list">
    <div class="path">📁 <a href='#' onclick='loadDir("$parent_dir")' style='color:#4C7899;text-decoration:none'>..</a> / $(basename $current_dir)</div>
    <div class="files">
        ${file_list}
    </div>
</div>
<script>
function loadDir(path) {
    fetch('/load/' + encodeURIComponent(path)).then(() => location.reload());
}
function filter(q) {
    document.querySelectorAll('.file').forEach(f => {
        f.style.display = f.textContent.toLowerCase().includes(q.toLowerCase()) ? '' : 'none';
    });
}
</script>
</body>
</html>
HTML
    
    xdg-open "$html_file" 2>/dev/null
}

# Main
main() {
    init
    local engine=$(find_engine)
    local target="${1:-$HOME}"
    
    if [ -n "$engine" ]; then
        case "$engine" in
            nautilus)   exec nautilus "$target" ;;
            thunar)     exec thunar "$target" ;;
            nemo)       exec nemo "$target" ;;
            dolphin)    exec dolphin "$target" ;;
            pcmanfm)    exec pcmanfm "$target" ;;
            ranger)     exec $FALLBACK_TERMINAL -e ranger "$target" ;;
            lf)         exec $FALLBACK_TERMINAL -e lf "$target" ;;
        esac
    else
        echo "Olarila Files: no file manager backend found."
        echo "Opening HTML fallback..."
        launch_html_fm "$target"
    fi
}

main "$@"
