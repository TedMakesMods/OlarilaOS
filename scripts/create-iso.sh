#!/bin/bash
# Create OlarilaOS Bootable ISO
# Builds a bootable ISO image from the system files

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Configuration
ISO_NAME="olarila-os-0.1.0-x86_64.iso"
BUILD_DIR="$(pwd)/build/iso"
LIVE_DIR="$BUILD_DIR/live"
BOOT_DIR="$BUILD_DIR/boot"
EFI_DIR="$BOOT_DIR/efi"

print_banner() {
    echo -e "${BLUE}"
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║              OlarilaOS ISO Creator                        ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

check_dependencies() {
    echo -e "${YELLOW}Checking dependencies...${NC}"
    
    local deps=("xorriso" "mtools" "dosfstools")
    local missing=()
    
    for dep in "${deps[@]}"; do
        if ! command -v "$dep" &> /dev/null; then
            missing+=("$dep")
        fi
    done
    
    if [ ${#missing[@]} -ne 0 ]; then
        echo -e "${RED}Missing dependencies: ${missing[*]}${NC}"
        echo "Please install them before continuing."
        echo "Ubuntu/Debian: sudo apt-get install xorriso mtools dosfstools"
        exit 1
    fi
    
    echo -e "${GREEN}All dependencies found.${NC}"
}

prepare_build() {
    echo -e "${YELLOW}Preparing build directory...${NC}"
    
    # Clean previous build
    rm -rf "$BUILD_DIR"
    
    # Create directory structure
    mkdir -p "$LIVE_DIR"
    mkdir -p "$BOOT_DIR"
    mkdir -p "$EFI_DIR"
    mkdir -p "$EFI_DIR/BOOT"
    
    echo -e "${GREEN}Build directory prepared.${NC}"
}

copy_system_files() {
    echo -e "${YELLOW}Copying system files...${NC}"
    
    # Copy kernel
    cp /boot/vmlinuz-linux "$BOOT_DIR/"
    cp /boot/initramfs-linux.img "$BOOT_DIR/"
    
    # Copy GRUB configuration
    mkdir -p "$BOOT_DIR/grub"
    cp /boot/grub/grub.cfg "$BOOT_DIR/grub/"
    cp -r /boot/grub/themes "$BOOT_DIR/grub/"
    
    # Copy system files
    cp -r /etc "$LIVE_DIR/"
    cp -r /usr "$LIVE_DIR/"
    cp -r /var "$LIVE_DIR/"
    cp -r /lib "$LIVE_DIR/"
    cp -r /lib64 "$LIVE_DIR/"
    cp -r /bin "$LIVE_DIR/"
    cp -r /sbin "$LIVE_DIR/"
    
    # Create live filesystem
    dd if=/dev/zero of="$LIVE_DIR/filesystem.squashfs" bs=1M count=4096
    mkfs.ext4 -F "$LIVE_DIR/filesystem.squashfs"
    
    echo -e "${GREEN}System files copied.${NC}"
}

create_grub_config() {
    echo -e "${YELLOW}Creating GRUB configuration...${NC}"
    
    cat > "$BOOT_DIR/grub/grub.cfg" << 'EOF'
set default=0
set timeout=5
set gfxmode=auto
set gfxpayload=keep

# Colors
set menu_color_normal=white/black
set menu_color_highlight=light-cyan/black

# Fonts
loadfont unicode

# Theme
set theme=/boot/grub/themes/olarila/theme.txt

menuentry "OlarilaOS (Default)" {
    linux /boot/vmlinuz-linux live-media=UEFI
    initrd /boot/initramfs-linux.img
}

menuentry "OlarilaOS (Safe Mode)" {
    linux /boot/vmlinuz-linux live-media=UEFI nomodeset
    initrd /boot/initramfs-linux.img
}

menuentry "OlarilaOS (Memory Test)" {
    linux /boot/memtest86+.bin
}

menuentry "OlarilaOS (Boot from First Hard Disk)" {
    set root='hd0'
    chainloader +1
}
EOF
    
    echo -e "${GREEN}GRUB configuration created.${NC}"
}

create_efi_boot() {
    echo -e "${YELLOW}Creating EFI boot files...${NC}"
    
    # Create EFI boot file
    cat > "$EFI_DIR/BOOT/bootx64.efi" << 'EOF'
#!/bin/bash
# EFI boot stub for OlarilaOS
echo "Loading OlarilaOS..."
linux /boot/vmlinuz-linux live-media=UEFI
initrd /boot/initramfs-linux.img
boot
EOF
    
    # Create EFI configuration
    cat > "$EFI_DIR/BOOT/grub.cfg" << 'EOF'
set default=0
set timeout=3
set gfxmode=auto

menuentry "OlarilaOS" {
    linux /boot/vmlinuz-linux live-media=UEFI
    initrd /boot/initramfs-linux.img
}
EOF
    
    echo -e "${GREEN}EFI boot files created.${NC}"
}

create_iso_image() {
    echo -e "${YELLOW}Creating ISO image...${NC}"
    
    # Create ISO image
    xorriso -as mkisofs \
        -o "$BUILD_DIR/$ISO_NAME" \
        -b boot/grub/grub.cfg \
        -no-emul-boot \
        -boot-load-size 4 \
        -boot-info-table \
        -eltorito-alt-boot \
        -e $EFI_DIR/BOOT/bootx64.efi \
        -no-emul-boot \
        -isohybrid-mbr /usr/lib/ISOLINUX/isohdpfx.bin \
        -isohybrid-gpt-basdat \
        "$BUILD_DIR"
    
    # Make ISO hybrid (bootable from USB)
    isohybrid --uefi "$BUILD_DIR/$ISO_NAME"
    
    echo -e "${GREEN}ISO image created: $BUILD_DIR/$ISO_NAME${NC}"
}

cleanup() {
    echo -e "${YELLOW}Cleaning up...${NC}"
    
    # Clean temporary files
    rm -rf "$BUILD_DIR/tmp"
    
    echo -e "${GREEN}Cleanup completed.${NC}"
}

main() {
    print_banner
    
    check_dependencies
    prepare_build
    copy_system_files
    create_grub_config
    create_efi_boot
    create_iso_image
    cleanup
    
    echo -e "${GREEN}"
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║              ISO Creation Completed!                      ║"
    echo "║                                                          ║"
    echo "║  ISO: $BUILD_DIR/$ISO_NAME                               ║"
    echo "║                                                          ║"
    echo "║  Next steps:                                             ║"
    echo "║  1. Test in virtual machine                              ║"
    echo "║  2. Create bootable USB                                  ║"
    echo "║  3. Install on target hardware                           ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

# Run main function
main
