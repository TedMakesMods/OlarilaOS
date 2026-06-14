#!/bin/bash
# Olarila Code - Built-in Code Editor
# Lightweight editor with developer features

CONFIG_DIR="$HOME/.config/olarila/code"
WORKSPACE_DIR="$HOME/Projects"

find_engine() {
    if command -v code &> /dev/null; then
        echo "vscode"
    elif command -v vscodium &> /dev/null; then
        echo "vscodium"
    elif command -v code-oss &> /dev/null; then
        echo "code-oss"
    elif command -v emacs &> /dev/null; then
        echo "emacs"
    elif command -v vim &> /dev/null; then
        echo "vim"
    elif command -v nano &> /dev/null; then
        echo "nano"
    else
        echo ""
    fi
}

ENGINE=$(find_engine)

mkdir -p "$CONFIG_DIR" "$WORKSPACE_DIR"

if [ "$ENGINE" = "vscode" ] || [ "$ENGINE" = "vscodium" ] || [ "$ENGINE" = "code-oss" ]; then
    EXTENSIONS_DIR="$CONFIG_DIR/extensions"
    mkdir -p "$EXTENSIONS_DIR"
    
    # Ensure recommended extensions are installed
    RECOMMENDED_EXTENSIONS=(
        "ms-python.python"
        "rust-lang.rust-analyzer"
        "ms-vscode.cpptools-extension-pack"
        "github.copilot"
        "esbenp.prettier-vscode"
        "dbaeumer.vscode-eslint"
        "ritwickdey.liveserver"
        "ms-azuretools.vscode-docker"
        "eamodio.gitlens"
        "ms-vscode-remote.remote-containers"
    )
    
    # Launch with workspace
    if [ "$ENGINE" = "vscode" ]; then
        exec code --extensions-dir "$EXTENSIONS_DIR" "$@"
    elif [ "$ENGINE" = "vscodium" ]; then
        exec vscodium --extensions-dir "$EXTENSIONS_DIR" "$@"
    else
        exec code-oss --extensions-dir "$EXTENSIONS_DIR" "$@"
    fi
elif [ "$ENGINE" = "emacs" ]; then
    exec emacs "$@"
elif [ "$ENGINE" = "vim" ]; then
    exec vim "$@"
elif [ "$ENGINE" = "nano" ]; then
    exec nano "$@"
else
    echo "Olarila Code requires a code editor backend."
    echo ""
    echo "Install one of:"
    echo "  olarila-appstore install vscode     (Recommended)"
    echo "  olarila-appstore install vscodium   (Open-source VS Code)"
    echo "  olarila-appstore install emacs      (Advanced editor)"
    exit 1
fi
