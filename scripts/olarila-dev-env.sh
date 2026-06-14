#!/bin/bash
# Olarila Developer Environment Manager
# One-click dev environment setup

set -e

CONFIG_DIR="$HOME/.config/olarila/dev-env"
STACKS_DIR="$CONFIG_DIR/stacks"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; CYAN='\033[0;36m'; NC='\033[0m'

init() { mkdir -p "$CONFIG_DIR" "$STACKS_DIR"; }

# Available stacks
declare -A STACK_PKGS STACK_DESC

register_stacks() {
    STACK_DESC["web"]="Node.js, npm, yarn, TypeScript, VS Code extensions for web dev"
    STACK_PKGS["web"]="nodejs npm yarn typescript eslint prettier"
    
    STACK_DESC["python"]="Python 3, pip, Conda, Jupyter, ML libraries"
    STACK_PKGS["python"]="python3 python3-pip python3-venv jupyter-notebook"
    
    STACK_DESC["rust"]="Rust toolchain, cargo, rust-analyzer, clippy"
    STACK_PKGS["rust"]="rustc cargo rust-src rust-analyzer clippy"
    
    STACK_DESC["cpp"]="GCC, Clang, CMake, Ninja, GDB, Boost"
    STACK_PKGS["cpp"]="gcc g++ clang cmake ninja-build gdb libboost-dev"
    
    STACK_DESC["go"]="Go compiler, tools, VS Code Go extension"
    STACK_PKGS["go"]="golang golang-go-darwin-amd64"
    
    STACK_DESC["game"]="Unity, Godot, Blender, Vulkan SDK, Steamworks SDK"
    STACK_PKGS["game"]="godot blender vulkan-sdk steam-devices"
    
    STACK_DESC["ml"]="TensorFlow, PyTorch, scikit-learn, CUDA toolkit"
    STACK_PKGS["ml"]="python3-tensorflow python3-pytorch python3-sklearn nvidia-cuda-toolkit"
    
    STACK_DESC["docker"]="Docker, Docker Compose, Podman, buildah"
    STACK_PKGS["docker"]="docker.io docker-compose podman buildah"
}

install_stack() {
    local stack="$1"
    register_stacks
    
    if [ -z "${STACK_PKGS[$stack]}" ]; then
        echo -e "${RED}Unknown stack: $stack${NC}"
        echo "Available: web python rust cpp go game ml docker"
        return 1
    fi
    
    echo -e "${CYAN}═══════════════════════════════════════${NC}"
    echo -e "${GREEN}  Installing: $stack stack${NC}"
    echo "  ${STACK_DESC[$stack]}"
    echo -e "${CYAN}═══════════════════════════════════════${NC}"
    echo ""
    
    # Create stack directory
    mkdir -p "$STACKS_DIR/$stack"
    echo "$(date '+%Y-%m-%d %H:%M')" > "$STACKS_DIR/$stack/install-date"
    echo "${STACK_DESC[$stack]}" > "$STACKS_DIR/$stack/description"
    
    # Detect package manager
    local pm=""
    if command -v apt &>/dev/null; then pm="apt"
    elif command -v pacman &>/dev/null; then pm="pacman"
    elif command -v dnf &>/dev/null; then pm="dnf"
    else
        echo -e "${RED}No supported package manager found.${NC}"
        return 1
    fi
    
    # Install using appropriate PM
    echo -e "${YELLOW}Installing packages...${NC}"
    for pkg in ${STACK_PKGS[$stack]}; do
        echo "  Installing $pkg..."
        case "$pm" in
            apt)   sudo apt install -y "$pkg" 2>/dev/null || echo -e "${YELLOW}  Warning: $pkg not found${NC}" ;;
            pacman) sudo pacman -S --noconfirm "$pkg" 2>/dev/null || echo -e "${YELLOW}  Warning: $pkg not found${NC}" ;;
            dnf)   sudo dnf install -y "$pkg" 2>/dev/null || echo -e "${YELLOW}  Warning: $pkg not found${NC}" ;;
        esac
    done
    
    # Stack-specific setup
    case "$stack" in
        web)
            echo -e "${GREEN}Setting up web development environment...${NC}"
            if command -v npm &>/dev/null; then
                npm install -g yarn typescript eslint prettier 2>/dev/null || true
            fi
            ;;
        python)
            echo -e "${GREEN}Setting up Python environment...${NC}"
            python3 -m venv "$HOME/.olarila/venv/base" 2>/dev/null || true
            source "$HOME/.olarila/venv/base/bin/activate" 2>/dev/null || true
            pip install --upgrade pip 2>/dev/null || true
            ;;
        rust)
            echo -e "${GREEN}Setting up Rust environment...${NC}"
            if ! command -v rustc &>/dev/null; then
                curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y 2>/dev/null || true
            fi
            source "$HOME/.cargo/env" 2>/dev/null || true
            rustup component add rust-analyzer clippy rust-src 2>/dev/null || true
            ;;
        game)
            echo -e "${GREEN}Setting up game development environment...${NC}"
            # Add Vulkan validation layers
            if command -v python3 &>/dev/null; then
                pip install vkbasalt mangohud goverlay 2>/dev/null || true
            fi
            ;;
    esac
    
    echo ""
    echo -e "${GREEN}✓ $stack stack installed!${NC}"
    echo "  Location: $STACKS_DIR/$stack"
    echo "  Use 'olarila-dev-env use $stack' to activate"
}

remove_stack() {
    local stack="$1"
    if [ ! -d "$STACKS_DIR/$stack" ]; then
        echo -e "${YELLOW}Stack not installed: $stack${NC}"
        return 1
    fi
    rm -rf "$STACKS_DIR/$stack"
    echo -e "${GREEN}✓ $stack stack removed${NC}"
}

list_stacks() {
    echo -e "${CYAN}Installed developer stacks:${NC}\n"
    if [ -z "$(ls -A "$STACKS_DIR" 2>/dev/null)" ]; then
        echo "  No stacks installed yet."
        echo "  Install one: olarila-dev-env install <stack>"
        echo ""
    else
        for stack in "$STACKS_DIR"/*/; do
            local name=$(basename "$stack")
            local date=$(cat "$stack/install-date" 2>/dev/null || echo "unknown")
            local desc=$(cat "$stack/description" 2>/dev/null || echo "")
            echo -e "  ${GREEN}${name}${NC}"
            echo "    $desc"
            echo "    Installed: $date"
            echo ""
        done
    fi
    
    echo -e "${CYAN}Available stacks:${NC}\n"
    register_stacks
    for stack in web python rust cpp go game ml docker; do
        echo -e "  ${GREEN}$stack${NC}"
        echo "    ${STACK_DESC[$stack]}"
        echo ""
    done
}

main() {
    init
    register_stacks
    
    case "${1:-}" in
        install|i)
            install_stack "${2:-}"
            ;;
        remove|rm)
            remove_stack "${2:-}"
            ;;
        list|ls)
            list_stacks
            ;;
        use)
            local stack="${2:-}"
            if [ -d "$STACKS_DIR/$stack" ]; then
                echo -e "${GREEN}Activating $stack environment...${NC}"
                case "$stack" in
                    python) [ -f "$HOME/.olarila/venv/base/bin/activate" ] && echo "Run: source ~/.olarila/venv/base/bin/activate" ;;
                    rust)   [ -f "$HOME/.cargo/env" ] && echo "Run: source ~/.cargo/env" ;;
                esac
            else
                echo -e "${YELLOW}Stack $stack not installed. Install first with:${NC}"
                echo "  olarila-dev-env install $stack"
            fi
            ;;
        *)
            echo "Olarila Developer Environment Manager"
            echo "Usage: olarila-dev-env [command]"
            echo ""
            echo "Commands:"
            echo "  install <stack>  Install a dev stack"
            echo "  remove <stack>   Remove a dev stack"
            echo "  list             List installed and available stacks"
            echo "  use <stack>      Activate a dev environment"
            echo ""
            echo "Available stacks: web, python, rust, cpp, go, game, ml, docker"
            ;;
    esac
}

main "$@"
