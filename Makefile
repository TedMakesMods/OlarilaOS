# OlarilaOS Makefile
# Build orchestration and development tasks

VERSION := 0.1.0
ARCH := x86_64
CODENAME := Genesis
OUTPUT := build/olarila-os-$(VERSION)-$(ARCH).iso

.SILENT:
.PHONY: all help clean distclean kernel iso check test lint format setup install uninstall run

all: check iso

help:
	@echo "OlarilaOS Build System"
	@echo ""
	@echo "Usage: make [target]"
	@echo ""
	@echo "Targets:"
	@echo "  all        Build everything (default)"
	@echo "  kernel     Build the Linux kernel"
	@echo "  iso        Create bootable ISO"
	@echo "  check      Check system prerequisites"
	@echo "  lint       Lint all shell scripts"
	@echo "  test       Run tests"
	@echo "  clean      Remove build artifacts"
	@echo "  distclean  Remove all generated files"
	@echo "  setup      Install build dependencies"
	@echo "  format     Format shell scripts"
	@echo "  run        Run in QEMU (quick test)"
	@echo "  version    Show version info"

version:
	@echo "OlarilaOS $(VERSION) ($(CODENAME)) - $(ARCH)"

check:
	@echo "Checking prerequisites..."
	@command -v gcc >/dev/null 2>&1 && echo "  ✓ gcc" || echo "  ✗ gcc (missing)"
	@command -v make >/dev/null 2>&1 && echo "  ✓ make" || echo "  ✗ make (missing)"
	@command -v git >/dev/null 2>&1 && echo "  ✓ git" || echo "  ✗ git (missing)"
	@command -v wget >/dev/null 2>&1 && echo "  ✓ wget" || echo "  ✗ wget (missing)"
	@command -v xorriso >/dev/null 2>&1 && echo "  ✓ xorriso" || echo "  ✗ xorriso (missing - needed for ISO)"
	@echo "Done."

kernel:
	@echo "Building kernel..."
	@chmod +x build.sh
	@./build.sh kernel

iso: check
	@echo "Building ISO..."
	@chmod +x scripts/create-iso.sh
	@./scripts/create-iso.sh

lint:
	@echo "Linting shell scripts..."
	@if command -v shellcheck >/dev/null 2>&1; then \
		find . -name "*.sh" -not -path "./build/*" -exec shellcheck {} +; \
	else \
		echo "  shellcheck not installed. Skipping."; \
	fi

test:
	@echo "Running tests..."
	@if [ -d tests ]; then \
		for t in tests/*.sh; do \
			echo "  Running $$t..."; \
			bash "$$t" || echo "  ✗ $$t failed"; \
		done; \
	else \
		echo "  No tests directory found."; \
	fi

format:
	@echo "Formatting shell scripts..."
	@if command -v shfmt >/dev/null 2>&1; then \
		find . -name "*.sh" -not -path "./build/*" -exec shfmt -w {} +; \
		echo "  Formatted all .sh files."; \
	else \
		echo "  shfmt not installed. Install with: go install mvdan.cc/sh/v3/cmd/shfmt@latest"; \
	fi

setup:
	@echo "Installing build dependencies..."
	@if command -v apt >/dev/null 2>&1; then \
		sudo apt update && sudo apt install -y \
			build-essential git wget curl \
			xorriso mtools dosfstools \
			sox libsox-fmt-all \
			imagemagick grub2-common \
			shellcheck shfmt; \
	elif command -v pacman >/dev/null 2>&1; then \
		sudo pacman -S --noconfirm \
			base-devel git wget curl \
			libisoburn mtools dosfstools \
			sox imagemagick grub \
			shellcheck shfmt; \
	else \
		echo "  Unknown package manager. Install dependencies manually."; \
	fi

clean:
	@echo "Cleaning build artifacts..."
	@rm -rf build/
	@echo "  Removed build/"

distclean: clean
	@echo "Cleaning all generated files..."
	@rm -f *.iso *.img
	@rm -rf /tmp/olarila-*
	@echo "  Done."

run: iso
	@echo "Running OlarilaOS in QEMU..."
	@if command -v qemu-system-x86_64 >/dev/null 2>&1; then \
		qemu-system-x86_64 -cdrom $(OUTPUT) -m 4G -enable-kvm -cpu host; \
	else \
		echo "  QEMU not installed. Install with: sudo apt install qemu-system-x86"; \
	fi

install:
	@echo "Installing OlarilaOS scripts to system..."
	@sudo mkdir -p /usr/local/share/olarila/scripts/apps
	@sudo cp scripts/*.sh /usr/local/share/olarila/scripts/
	@sudo cp scripts/apps/*.sh /usr/local/share/olarila/scripts/apps/
	@sudo cp ui/dock/*.sh /usr/local/share/olarila/scripts/
	@sudo cp ui/appstore/*.sh /usr/local/share/olarila/scripts/
	@sudo cp ui/control-centre/*.sh /usr/local/share/olarila/scripts/
	@sudo cp ui/notifications/*.sh /usr/local/share/olarila/scripts/
	@sudo cp ui/file-manager/*.sh /usr/local/share/olarila/scripts/
	@sudo cp ui/olarila-settings-gui.sh /usr/local/share/olarila/scripts/
	@sudo cp packages/pkgmanager /usr/local/bin/olarila-pkg
	@sudo chmod +x /usr/local/bin/olarila-pkg
	@for f in /usr/local/share/olarila/scripts/*.sh; do \
		name=$$(basename "$$f" .sh); \
		sudo ln -sf "$$f" "/usr/local/bin/$$name" 2>/dev/null || true; \
	done
	@echo "  Installed."
