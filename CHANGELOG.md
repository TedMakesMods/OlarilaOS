# Changelog

All notable changes to OlarilaOS will be documented in this file.

## [0.1.0] - 2026-06-14 - Genesis

### Added
- Project structure and build system
- Linux LTS kernel configuration (hardened + desktop optimised)
- Sway Wayland compositor with custom config
- macOS-style dock with magnification, autohide, app indicators
- Custom Waybar top bar with complete system tray
- Dark mode with accent color support (CSS theming)
- Olarila App Store with 25+ built-in apps across 9 categories
- App store with ratings, sizes, dependency resolution, one-click install
- GUI app store (HTML-based with search and categories)

### Built-in Applications
- **Olarila Web** - Privacy-focused browser (Firefox/Chromium engine)
- **Olarila Music Studio** - Multi-track DAW (Audacity/LMMS/Ardour)
- **Olarila Video Studio** - Timeline video editor (Kdenlive/Olive/Shotcut)
- **Olarila Code** - Code editor with IntelliSense, Git, extensions (VS Code/VSCodium)
- **Olarila Media Player** - Video/audio player (MPV/VLC with GPU config)
- **Olarila Photos** - Photo manager/editor (GIMP/Darktable)
- **Olarila Calculator** - Scientific calculator with Python/Tkinter fallback
- **Olarila Notes** - Markdown notes with HTML fallback and localStorage sync
- **Olarila Files** - Dual-pane file manager with HTML fallback

### System Components
- **Olarila Control Centre** - Quick toggles panel (WiFi, BT, DND, dark mode, power)
- **Olarila Notification Centre** - Unified notification history with action buttons
- **Olarila Settings GUI** - 11-section macOS-style settings panel (HTML + Python API)
- **Olarila Gaming Mode** - CPU boost, GPU high-perf, background kill, DND
- **Olarila Dev Environment Manager** - One-click stacks (web, python, rust, cpp, go, game, ml, docker)
- **Olarila Boot Animation** - ASCII logo, spinner, progress bar, stage status
- **Olarila Login Screen** - HTML/CSS animated login with particles, clock, guest mode
- **Boot Chime** - Custom WAV boot sound with SoX generation, volume/delay config

### Package Management
- `olarila-pkg` - Custom package manager with delta updates, GPG verification
- App database with dependency resolution
- Support for: install, remove, update, upgrade, search, info

### System Integration
- Systemd services for: boot chime, splash, settings, system init, boot animation
- Autostart for dock, control centre, notifications
- Desktop entries for all built-in apps
- Keyboard shortcut reference (Sway, media keys, dev shortcuts)

### Documentation
- README.md with full project documentation
- PROJECT_SUMMARY.md with architecture overview
- CONTRIBUTING.md with contribution guidelines
- CHANGELOG.md (this file)
- keyboard-shortcuts.md for all keybindings
- LICENSE (GNU GPL v3)

### Developer Tooling
- Makefile with targets: build, iso, kernel, lint, test, clean, run
- .editorconfig for consistent coding style
- .gitignore for build artifacts and secrets
- GitHub Actions CI: lint, build, test
- GitHub Issue templates (bug report, feature request)

### Security
- AppArmor as default LSM
- Kernel hardening: stackprotector, fortify, ASLR
- Permission prompts for: camera, microphone, files, network
- Firewall built-in (nftables)
- Encrypted home directory option
- Guest mode support
