# ⬡ OlarilaOS

**A modern, lightweight, secure operating system** — a hybrid of macOS polish, Windows 11 familiarity, and Linux control.

| | |
|---|---|
| **Version** | 0.1.0 Genesis |
| **Arch** | x86_64 (ARM planned) |
| **Kernel** | Linux LTS 6.6.x (custom patched) |
| **Desktop** | Sway (Wayland) + custom shell |
| **License** | GNU GPL v3 |
| **Status** | Early development |

## ✨ Features

- **🚀 Fast** — Boot <8s on SSD, idle RAM <1GB
- **🔒 Secure** — AppArmor, sandboxing, permission system, signed updates
- **🎨 Beautiful** — macOS-style dock, rounded design, dark/light mode, blur effects
- **🎮 Gaming** — Steam/Proton, Vulkan, Gaming Mode (CPU/GPU boost, background kill)
- **💻 Developer** — Built-in terminal, code editor, Git, one-click dev stacks
- **📦 App Store** — 25+ built-in apps, categories, ratings, one-click install
- **🎵 Creative** — Music Studio, Video Studio, Photos, Media Player
- **⚡ Performance** — GPU acceleration, parallel boot, lazy loading, power profiles
- **🔄 Resilient** — Snapshots, system rollback, signed updates, immutable core

## 🖥 Built-in Apps

| App | Purpose |
|---|---|
| **Olarila Web** | Privacy-focused browser (Firefox engine) |
| **Olarila Music Studio** | Multi-track DAW (Audacity/LMMS/Ardour) |
| **Olarila Video Studio** | Timeline video editor (Kdenlive/Olive) |
| **Olarila Code** | Code editor (VS Code engine) with Git + extensions |
| **Olarila Media Player** | GPU-accelerated video/audio (MPV/VLC) |
| **Olarila Photos** | Photo management (GIMP/Darktable) |
| **Olarila Files** | Dual-pane file manager |
| **Olarila Calculator** | Scientific calculator |
| **Olarila Notes** | Markdown notes with sync |
| **Olarila Terminal** | GPU-accelerated terminal |
| **Olarila Mail** | Email client with calendar |
| **+15 more...** | Games, Office, 3D, Maps, Weather, Podcasts |

## 🎮 Gaming Mode

```
olarila-gaming-mode on    → CPU perf, GPU high, kill background, block DND
olarila-gaming-mode off   → Restore all settings
olarila-gaming-mode toggle
```

## 💻 Developer Mode

```
olarila-dev-env install web       → Node.js, npm, yarn, TypeScript
olarila-dev-env install python    → Python 3, pip, Jupyter, ML libs
olarila-dev-env install rust      → Rust, cargo, rust-analyzer
olarila-dev-env install cpp       → GCC, Clang, CMake, Ninja
olarila-dev-env install go        → Go compiler & tools
olarila-dev-env install game      → Godot, Blender, Vulkan SDK
olarila-dev-env install ml        → TensorFlow, PyTorch, CUDA
olarila-dev-env install docker    → Docker, Podman, Compose
olarila-dev-env list              → Show installed stacks
```

## 📦 App Store

```
olarila-appstore search <query>         → Search apps
olarila-appstore install <name>         → Install app
olarila-appstore remove <name>          → Remove app
olarila-appstore info <name>            → Show details
olarila-appstore list [category]        → List by category
olarila-appstore featured               → Show featured apps
olarila-appstore gui                    → Launch GUI app store
```

## 🔧 System

```
olarila-control-centre show    → Quick toggles panel
olarila-notifications show     → Notification centre
olarila-settings-gui          → Full settings panel
olarila-dock start            → macOS-style dock
olarila-files                  → File manager
```

## 🏗 Build from Source

> **Requires Linux**. The build compiles a custom kernel and creates a bootable ISO.

```bash
git clone https://github.com/olarila/olarila-os.git
cd olarila-os
make setup    # Install build prerequisites
make iso      # Build the ISO (~5 min)
make run      # Test in QEMU
```

## 📁 Project Structure

```
olarila-os/
├── build.sh          # Main build script
├── Makefile          # Build orchestration
├── config/           # Kernel & boot configuration
├── scripts/          # System scripts
│   └── apps/         # App launchers
├── ui/               # Desktop environment
│   ├── sway/         # Window manager config
│   ├── waybar/       # Top bar
│   ├── dock/         # macOS-style dock
│   ├── appstore/     # App store
│   ├── control-centre/  # Quick toggles
│   └── boot/         # Login screen & animation
├── packages/         # Package manager
├── system/           # Systemd services
└── docs/             # Documentation
```

## 🤝 Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) and [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).

## 📜 License

GNU General Public License v3.0 — see [LICENSE](LICENSE).
