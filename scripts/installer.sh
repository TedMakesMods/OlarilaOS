#!/bin/bash
# OlarilaOS Installer
# Version: 0.1.0
# Interactive installer for OlarilaOS

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Installation configuration
INSTALL_DIR="/mnt/olarila"
ISO_DIR="/cdrom"
LOG_FILE="/var/log/olarila-install.log"

# Print banner
print_banner() {
    echo -e "${BLUE}"
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║                  OlarilaOS Installer                      ║"
    echo "║                      Version 0.1.0                        ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

# Log function
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE"
    echo -e "$1"
}

# Check system requirements
check_system() {
    log "${YELLOW}Checking system requirements...${NC}"
    
    # Check if running as root
    if [[ $EUID -ne 0 ]]; then
        log "${RED}Error: Installer must be run as root.${NC}"
        exit 1
    fi
    
    # Check available memory (minimum 2GB)
    local mem=$(free -m | awk '/^Mem:/{print $2}')
    if [ "$mem" -lt 2000 ]; then
        log "${RED}Error: Insufficient memory. Minimum 2GB required.${NC}"
        exit 1
    fi
    
    # Check available disk space (minimum 20GB)
    local disk=$(df -BG "$INSTALL_DIR" | awk 'NR==2{print $4}' | sed 's/G//')
    if [ "$disk" -lt 20 ]; then
        log "${RED}Error: Insufficient disk space. Minimum 20GB required.${NC}"
        exit 1
    fi
    
    # Check if running in UEFI mode
    if [ ! -d /sys/firmware/efi ]; then
        log "${YELLOW}Warning: Not running in UEFI mode. BIOS mode detected.${NC}"
    fi
    
    log "${GREEN}System requirements check passed.${NC}"
}

# Select language
select_language() {
    log "${YELLOW}Select installation language:${NC}"
    echo "1) English"
    echo "2) Spanish"
    echo "3) Portuguese"
    echo "4) French"
    echo "5) German"
    echo "6) Chinese"
    echo "7) Japanese"
    
    read -p "Enter your choice (1-7): " choice
    
    case $choice in
        1) LANGUAGE="en_US.UTF-8" ;;
        2) LANGUAGE="es_ES.UTF-8" ;;
        3) LANGUAGE="pt_BR.UTF-8" ;;
        4) LANGUAGE="fr_FR.UTF-8" ;;
        5) LANGUAGE="de_DE.UTF-8" ;;
        6) LANGUAGE="zh_CN.UTF-8" ;;
        7) LANGUAGE="ja_JP.UTF-8" ;;
        *) 
            log "${RED}Invalid choice. Using English.${NC}"
            LANGUAGE="en_US.UTF-8"
            ;;
    esac
    
    log "${GREEN}Language set to: $LANGUAGE${NC}"
}

# Select timezone
select_timezone() {
    log "${YELLOW}Select timezone:${NC}"
    echo "1) UTC"
    echo "2) America/New_York (EST)"
    echo "3) America/Chicago (CST)"
    echo "4) America/Denver (MST)"
    echo "5) America/Los_Angeles (PST)"
    echo "6) Europe/London (GMT)"
    echo "7) Europe/Berlin (CET)"
    echo "8) Asia/Tokyo (JST)"
    echo "9) Asia/Shanghai (CST)"
    
    read -p "Enter your choice (1-9): " choice
    
    case $choice in
        1) TIMEZONE="UTC" ;;
        2) TIMEZONE="America/New_York" ;;
        3) TIMEZONE="America/Chicago" ;;
        4) TIMEZONE="America/Denver" ;;
        5) TIMEZONE="America/Los_Angeles" ;;
        6) TIMEZONE="Europe/London" ;;
        7) TIMEZONE="Europe/Berlin" ;;
        8) TIMEZONE="Asia/Tokyo" ;;
        9) TIMEZONE="Asia/Shanghai" ;;
        *) 
            log "${RED}Invalid choice. Using UTC.${NC}"
            TIMEZONE="UTC"
            ;;
    esac
    
    log "${GREEN}Timezone set to: $TIMEZONE${NC}"
}

# Select keyboard layout
select_keyboard() {
    log "${YELLOW}Select keyboard layout:${NC}"
    echo "1) us (English - US)"
    echo "2) uk (English - UK)"
    echo "3) de (German)"
    echo "4) fr (French)"
    echo "5) es (Spanish)"
    echo "6) pt (Portuguese)"
    echo "7) it (Italian)"
    echo "8) jp (Japanese)"
    
    read -p "Enter your choice (1-8): " choice
    
    case $choice in
        1) KEYBOARD="us" ;;
        2) KEYBOARD="uk" ;;
        3) KEYBOARD="de" ;;
        4) KEYBOARD="fr" ;;
        5) KEYBOARD="es" ;;
        6) KEYBOARD="pt" ;;
        7) KEYBOARD="it" ;;
        8) KEYBOARD="jp" ;;
        *) 
            log "${RED}Invalid choice. Using US layout.${NC}"
            KEYBOARD="us"
            ;;
    esac
    
    log "${GREEN}Keyboard layout set to: $KEYBOARD${NC}"
}

# Select disk
select_disk() {
    log "${YELLOW}Available disks:${NC}"
    
    # List available disks
    lsblk -d -o NAME,SIZE,TYPE,MODEL | grep -v "loop\|sr\|ram"
    
    echo ""
    read -p "Enter disk name (e.g., sda, nvme0n1): " DISK
    
    if [ ! -b "/dev/$DISK" ]; then
        log "${RED}Error: Disk /dev/$DISK not found.${NC}"
        exit 1
    fi
    
    log "${GREEN}Selected disk: /dev/$DISK${NC}"
}

# Select partition scheme
select_partition_scheme() {
    log "${YELLOW}Select partition scheme:${NC}"
    echo "1) Automatic (Recommended)"
    echo "2) Manual partitioning"
    echo "3) Use entire disk"
    
    read -p "Enter your choice (1-3): " choice
    
    case $choice in
        1) PARTITION_SCHEME="auto" ;;
        2) PARTITION_SCHEME="manual" ;;
        3) PARTITION_SCHEME="whole" ;;
        *) 
            log "${RED}Invalid choice. Using automatic.${NC}"
            PARTITION_SCHEME="auto"
            ;;
    esac
    
    log "${GREEN}Partition scheme: $PARTITION_SCHEME${NC}"
}

# Create partitions
create_partitions() {
    log "${YELLOW}Creating partitions...${NC}"
    
    # Unmount any existing partitions
    umount /dev/${DISK}* 2>/dev/null || true
    
    # Create new partition table
    parted -s /dev/$DISK mklabel gpt
    
    if [ "$PARTITION_SCHEME" = "auto" ] || [ "$PARTITION_SCHEME" = "whole" ]; then
        # Create partitions automatically
        # EFI partition (512MB)
        parted -s /dev/$DISK mkpart primary fat32 1MiB 513MiB
        parted -s /dev/$DISK set 1 esp on
        
        # Boot partition (1GB)
        parted -s /dev/$DISK mkpart primary ext4 513MiB 1537MiB
        
        # Root partition (50GB)
        parted -s /dev/$DISK mkpart primary ext4 1537MiB 51585MiB
        
        # Home partition (remaining space)
        parted -s /dev/$DISK mkpart primary ext4 51585MiB 100%
        
        # Format partitions
        mkfs.fat -F32 /dev/${DISK}1
        mkfs.ext4 /dev/${DISK}2
        mkfs.ext4 /dev/${DISK}3
        mkfs.ext4 /dev/${DISK}4
        
        # Mount partitions
        mkdir -p $INSTALL_DIR
        mount /dev/${DISK}3 $INSTALL_DIR
        mkdir -p $INSTALL_DIR/boot
        mount /dev/${DISK}2 $INSTALL_DIR/boot
        mkdir -p $INSTALL_DIR/boot/efi
        mount /dev/${DISK}1 $INSTALL_DIR/boot/efi
        mkdir -p $INSTALL_DIR/home
        mount /dev/${DISK}4 $INSTALL_DIR/home
    else
        log "${YELLOW}Manual partitioning not implemented yet. Using automatic.${NC}"
        # Fallback to automatic
        PARTITION_SCHEME="auto"
        create_partitions
    fi
    
    log "${GREEN}Partitions created successfully.${NC}"
}

# Install base system
install_base() {
    log "${YELLOW}Installing base system...${NC}"
    
    # Mount necessary filesystems
    mount --bind /dev $INSTALL_DIR/dev
    mount --bind /dev/pts $INSTALL_DIR/dev/pts
    mount -t proc proc $INSTALL_DIR/proc
    mount -t sysfs sysfs $INSTALL_DIR/sys
    mount -t tmpfs tmpfs $INSTALL_DIR/run
    
    # Copy installation media
    cp -a $ISO_DIR/* $INSTALL_DIR/
    
    # Configure fstab
    generate_fstab
    
    # Configure system
    configure_system
    
    # Install bootloader
    install_bootloader
    
    log "${GREEN}Base system installed successfully.${NC}"
}

# Generate fstab
generate_fstab() {
    log "${YELLOW}Generating /etc/fstab...${NC}"
    
    cat > $INSTALL_DIR/etc/fstab << EOF
# /etc/fstab: OlarilaOS file system table
#
# <file system> <mount point>   <type>  <options>       <dump>  <pass>
UUID=$(blkid -s UUID -o value /dev/${DISK}1)    /boot/efi       vfat    defaults        0       2
UUID=$(blkid -s UUID -o value /dev/${DISK}2)    /boot           ext4    defaults        0       2
UUID=$(blkid -s UUID -o value /dev/${DISK}3)    /               ext4    defaults        0       1
UUID=$(blkid -s UUID -o value /dev/${DISK}4)    /home           ext4    defaults        0       2
tmpfs                   /tmp            tmpfs   defaults        0       0
EOF
    
    log "${GREEN}fstab generated.${NC}"
}

# Configure system
configure_system() {
    log "${YELLOW}Configuring system...${NC}"
    
    # Set timezone
    ln -sf /usr/share/zoneinfo/$TIMEZONE $INSTALL_DIR/etc/localtime
    echo "$TIMEZONE" > $INSTALL_DIR/etc/timezone
    
    # Set locale
    echo "$LANGUAGE UTF-8" > $INSTALL_DIR/etc/locale.gen
    chroot $INSTALL_DIR /usr/bin/locale-gen
    
    # Set hostname
    echo "olarila-os" > $INSTALL_DIR/etc/hostname
    
    # Set hosts
    cat > $INSTALL_DIR/etc/hosts << EOF
127.0.0.1   localhost
127.0.1.1   olarila-os
::1         localhost ip6-localhost ip6-loopback
EOF
    
    # Set keyboard
    echo "KEYMAP=$KEYBOARD" > $INSTALL_DIR/etc/vconsole.conf
    
    log "${GREEN}System configured.${NC}"
}

# Install bootloader
install_bootloader() {
    log "${YELLOW}Installing bootloader...${NC}"
    
    # Install GRUB
    chroot $INSTALL_DIR /usr/bin/grub-install --target=x86_64-efi --efi-directory=/boot/efi --bootloader-id=olarila-os
    
    # Generate GRUB config
    chroot $INSTALL_DIR /usr/bin/grub-mkconfig -o /boot/grub/grub.cfg
    
    log "${GREEN}Bootloader installed.${NC}"
}

# Create user
create_user() {
    log "${YELLOW}Creating user account...${NC}"
    
    read -p "Enter username: " USERNAME
    read -sp "Enter password: " PASSWORD
    echo ""
    
    # Create user
    chroot $INSTALL_DIR /usr/bin/useradd -m -G wheel,audio,video,storage -s /bin/bash $USERNAME
    echo "$USERNAME:$PASSWORD" | chroot $INSTALL_DIR /usr/bin/chpasswd
    
    # Enable sudo for wheel group
    echo "%wheel ALL=(ALL) ALL" >> $INSTALL_DIR/etc/sudoers
    
    log "${GREEN}User created: $USERNAME${NC}"
}

# Cleanup
cleanup() {
    log "${YELLOW}Cleaning up...${NC}"
    
    # Unmount partitions
    umount $INSTALL_DIR/boot/efi
    umount $INSTALL_DIR/boot
    umount $INSTALL_DIR/home
    umount $INSTALL_DIR/dev/pts
    umount $INSTALL_DIR/dev
    umount $INSTALL_DIR/proc
    umount $INSTALL_DIR/sys
    umount $INSTALL_DIR/run
    umount $INSTALL_DIR
    
    log "${GREEN}Cleanup complete.${NC}"
}

# Main installation function
main() {
    print_banner
    
    log "${YELLOW}Starting OlarilaOS installation...${NC}"
    
    check_system
    select_language
    select_timezone
    select_keyboard
    select_disk
    select_partition_scheme
    create_partitions
    install_base
    create_user
    cleanup
    
    echo -e "${GREEN}"
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║              Installation completed successfully!          ║"
    echo "║                                                          ║"
    echo "║  Please remove the installation media and reboot.        ║"
    echo "║                                                          ║"
    echo "║  You can now boot into OlarilaOS.                        ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    
    read -p "Press Enter to reboot..."
    reboot
}

# Run installer
main
