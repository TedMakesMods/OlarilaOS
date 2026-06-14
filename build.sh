#!/bin/bash
# OlarilaOS Build System
# Version: 0.1.0-alpha
# Description: Main build script for OlarilaOS

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Build configuration
BUILD_DIR="$(pwd)/build"
ROOT_DIR="$(pwd)/system"
PACKAGES_DIR="$(pwd)/packages"
SCRIPTS_DIR="$(pwd)/scripts"
CONFIG_DIR="$(pwd)/config"

# Version info
VERSION="0.1.0"
CODENAME="Genesis"
ARCH="x86_64"

print_banner() {
    echo -e "${BLUE}"
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║                    OlarilaOS Build System                 ║"
    echo "║                      Version $VERSION                        ║"
    echo "║                       Codename: $CODENAME                    ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

check_dependencies() {
    echo -e "${YELLOW}[1/6] Checking dependencies...${NC}"
    
    local deps=("gcc" "make" "binutils" "glibc" "bash" "coreutils" "wget" "curl" "git" "tar" "gzip" "xz" "bzip2")
    local missing=()
    
    for dep in "${deps[@]}"; do
        if ! command -v "$dep" &> /dev/null; then
            missing+=("$dep")
        fi
    done
    
    if [ ${#missing[@]} -ne 0 ]; then
        echo -e "${RED}Missing dependencies: ${missing[*]}${NC}"
        echo "Please install them before continuing."
        exit 1
    fi
    
    echo -e "${GREEN}All dependencies found.${NC}"
}

prepare_build_env() {
    echo -e "${YELLOW}[2/6] Preparing build environment...${NC}"
    
    mkdir -p "$BUILD_DIR"/{tools,src,logs,iso}
    mkdir -p "$ROOT_DIR"/{bin,boot,etc,home,lib,lib64,mnt,opt,proc,root,run,sbin,srv,sys,tmp,usr,var}
    
    echo -e "${GREEN}Build environment ready.${NC}"
}

build_kernel() {
    echo -e "${YELLOW}[3/6] Building kernel...${NC}"
    
    cd "$BUILD_DIR/src"
    
    # Download Linux kernel (LTS)
    KERNEL_VERSION="6.6.34"
    if [ ! -f "linux-$KERNEL_VERSION.tar.xz" ]; then
        echo "Downloading Linux kernel $KERNEL_VERSION..."
        wget "https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-$KERNEL_VERSION.tar.xz"
    fi
    
    # Extract kernel
    tar -xf "linux-$KERNEL_VERSION.tar.xz"
    cd "linux-$KERNEL_VERSION"
    
    # Apply OlarilaOS kernel config
    cp "$CONFIG_DIR/kernel.config" .config
    
    # Build kernel
    echo "Compiling kernel..."
    make -j$(nproc)
    make modules_install INSTALL_MOD_PATH="$ROOT_DIR"
    make install INSTALL_PATH="$ROOT_DIR/boot"
    
    echo -e "${GREEN}Kernel built successfully.${NC}"
}

build_toolchain() {
    echo -e "${YELLOW}[4/6] Building toolchain...${NC}"
    
    # Build GCC cross-compiler (simplified)
    cd "$BUILD_DIR/src"
    
    BINUTILS_VERSION="2.41"
    GCC_VERSION="13.2.0"
    
    # Download and build binutils
    if [ ! -d "binutils-$BINUTILS_VERSION" ]; then
        wget "https://ftp.gnu.org/gnu/binutils/binutils-$BINUTILS_VERSION.tar.xz"
        tar -xf "binutils-$BINUTILS_VERSION.tar.xz"
    fi
    
    cd "binutils-$BINUTILS_VERSION"
    mkdir -p build && cd build
    ../configure --prefix="$BUILD_DIR/tools" --target="$ARCH-pc-linux-gnu" --with-sysroot="$ROOT_DIR" --disable-nls --disable-werror
    make -j$(nproc)
    make install
    
    cd "$BUILD_DIR/src"
    
    # Download and build GCC
    if [ ! -d "gcc-$GCC_VERSION" ]; then
        wget "https://ftp.gnu.org/gnu/gcc/gcc-$GCC_VERSION/gcc-$GCC_VERSION.tar.xz"
        tar -xf "gcc-$GCC_VERSION.tar.xz"
    fi
    
    cd "gcc-$GCC_VERSION"
    mkdir -p build && cd build
    ../configure --prefix="$BUILD_DIR/tools" --target="$ARCH-pc-linux-gnu" --with-sysroot="$ROOT_DIR" --disable-nls --disable-werror --enable-languages=c,c++ --without-headers
    make -j$(nproc) all-gcc all-target-libgcc
    make install-gcc install-target-libgcc
    
    echo -e "${GREEN}Toolchain built successfully.${NC}"
}

build_system() {
    echo -e "${YELLOW}[5/6] Building system packages...${NC}"
    
    # Build essential packages
    local packages=("glibc" "binutils" "gcc" "bash" "coreutils" "util-linux" "systemd" "dbus" "networkmanager")
    
    for pkg in "${packages[@]}"; do
        echo "Building $pkg..."
        if [ -f "$SCRIPTS_DIR/build-$pkg.sh" ]; then
            bash "$SCRIPTS_DIR/build-$pkg.sh"
        else
            echo -e "${YELLOW}Warning: Build script for $pkg not found, skipping...${NC}"
        fi
    done
    
    echo -e "${GREEN}System packages built.${NC}"
}

create_iso() {
    echo -e "${YELLOW}[6/6] Creating ISO image...${NC}"
    
    # Install required tools for ISO creation
    if ! command -v xorriso &> /dev/null; then
        echo "Installing xorriso..."
        apt-get install -y xorriso
    fi
    
    # Create bootable ISO
    mkdir -p "$BUILD_DIR/iso"/{boot/grub,EFI/BOOT}
    
    # Copy kernel and initramfs
    cp "$ROOT_DIR/boot/vmlinuz-"* "$BUILD_DIR/iso/boot/"
    cp "$ROOT_DIR/boot/initramfs-"* "$BUILD_DIR/iso/boot/"
    
    # Create GRUB config
    cat > "$BUILD_DIR/iso/boot/grub/grub.cfg" << EOF
set timeout=5
set default=0

menuentry "OlarilaOS $VERSION" {
    linux /boot/vmlinuz-* root=/dev/sda2 rw quiet splash
    initrd /boot/initramfs-*
}

menuentry "OlarilaOS $VERSION (Recovery)" {
    linux /boot/vmlinuz-* root=/dev/sda2 rw single
    initrd /boot/initramfs-*
}
EOF
    
    # Create ISO
    xorriso -as mkisofs -o "$BUILD_DIR/olarila-os-$VERSION-$ARCH.iso" \
        -b boot/grub/grub.cfg \
        -no-emul-boot \
        -boot-load-size 4 \
        -boot-info-table \
        "$BUILD_DIR/iso"
    
    echo -e "${GREEN}ISO image created: $BUILD_DIR/olarila-os-$VERSION-$ARCH.iso${NC}"
}

main() {
    print_banner
    
    check_dependencies
    prepare_build_env
    build_toolchain
    build_kernel
    build_system
    create_iso
    
    echo -e "${GREEN}"
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║              Build completed successfully!                 ║"
    echo "║                                                          ║"
    echo "║  ISO: $BUILD_DIR/olarila-os-$VERSION-$ARCH.iso        ║"
    echo "║                                                          ║"
    echo "║  Next steps:                                             ║"
    echo "║  1. Test in virtual machine                              ║"
    echo "║  2. Create bootable USB                                  ║"
    echo "║  3. Install on target hardware                           ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

# Parse command line arguments
case "${1:-}" in
    clean)
        echo "Cleaning build directory..."
        rm -rf "$BUILD_DIR"
        echo "Done."
        ;;
    *)
        main
        ;;
esac
