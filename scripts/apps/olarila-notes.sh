#!/bin/bash
# Olarila Notes - Beautiful note-taking app

NOTES_DIR="$HOME/Documents/Olarila Notes"
CONFIG_DIR="$HOME/.config/olarila/notes"

mkdir -p "$NOTES_DIR" "$CONFIG_DIR"

# Check for markdown editors
if command -v marktext &> /dev/null; then
    exec marktext "$NOTES_DIR" "$@"
elif command -v ghostwriter &> /dev/null; then
    exec ghostwriter "$@"
elif command -v typora &> /dev/null; then
    exec typora "$NOTES_DIR" "$@"
elif command -v obsidian &> /dev/null; then
    exec obsidian "$@"
elif command -v notable &> /dev/null; then
    exec notable "$@"
elif command -v qownnotes &> /dev/null; then
    exec qownnotes "$@"
else
    # Fallback: create a simple HTML notes app
    if command -v xdg-open &> /dev/null; then
        NOTES_HTML="/tmp/olarila-notes.html"
        cat > "$NOTES_HTML" << 'HTML'
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Olarila Notes</title>
<style>
* { margin: 0; padding: 0; box-sizing: border-box; }
body {
    font-family: -apple-system, BlinkMacSystemFont, 'Inter', sans-serif;
    background: #1a1a2e; color: #fff; padding: 20px;
}
.header { display: flex; align-items: center; gap: 12px; margin-bottom: 20px; }
.header h1 { font-size: 24px; }
.notes-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(250px, 1fr)); gap: 12px; }
.note-card {
    background: rgba(255,255,255,0.05);
    border-radius: 12px; padding: 16px;
    border: 1px solid rgba(255,255,255,0.08);
    cursor: pointer; transition: all 0.2s;
}
.note-card:hover { background: rgba(255,255,255,0.08); transform: translateY(-1px); }
.note-card h3 { font-size: 16px; margin-bottom: 8px; }
.note-card p { font-size: 13px; color: #999; }
textarea {
    width: 100%; height: calc(100vh - 200px);
    background: rgba(255,255,255,0.05);
    border: 1px solid rgba(255,255,255,0.1);
    border-radius: 12px; color: #fff;
    padding: 20px; font-size: 16px;
    font-family: 'Inter', monospace;
    resize: none; outline: none;
}
textarea:focus { border-color: #4C7899; }
</style>
</head>
<body>
<div class="header">
    <h1>📝 Olarila Notes</h1>
    <button onclick="newNote()" style="background:#4C7899;border:none;color:white;padding:8px 16px;border-radius:8px;cursor:pointer">+ New Note</button>
    <button onclick="saveNote()" style="background:#2d8a4e;border:none;color:white;padding:8px 16px;border-radius:8px;cursor:pointer">💾 Save</button>
</div>
<div id="notes-list" class="notes-grid"></div>
<textarea id="note-editor" placeholder="Start writing..." style="display:none"></textarea>
<script>
const notes = JSON.parse(localStorage.getItem('olarila-notes') || '[]');
function renderNotes() {
    const list = document.getElementById('notes-list');
    list.innerHTML = '';
    notes.forEach((n, i) => {
        const card = document.createElement('div');
        card.className = 'note-card';
        const title = n.split('\n')[0] || 'Untitled';
        const preview = n.substring(0, 100);
        card.innerHTML = `<h3>${title}</h3><p>${preview}</p>`;
        card.onclick = () => editNote(i);
        list.appendChild(card);
    });
}
function newNote() {
    notes.push('');
    localStorage.setItem('olarila-notes', JSON.stringify(notes));
    editNote(notes.length - 1);
}
function editNote(i) {
    document.getElementById('notes-list').style.display = 'none';
    const editor = document.getElementById('note-editor');
    editor.style.display = 'block';
    editor.value = notes[i];
    editor.dataset.index = i;
    editor.focus();
}
function saveNote() {
    const editor = document.getElementById('note-editor');
    const i = parseInt(editor.dataset.index);
    notes[i] = editor.value;
    localStorage.setItem('olarila-notes', JSON.stringify(notes));
    editor.style.display = 'none';
    document.getElementById('notes-list').style.display = 'grid';
    renderNotes();
}
renderNotes();
</script>
</body>
</html>
HTML
        xdg-open "$NOTES_HTML" 2>/dev/null
    else
        echo "Olarila Notes requires a markdown editor." >&2
        echo "Install: olarila-appstore install notes" >&2
        exit 1
    fi
fi
