# Contributing to OlarilaOS

Thank you for your interest in contributing to OlarilaOS! This document provides guidelines and information for contributors.

## How to Contribute

### Reporting Bugs

1. Check if the bug has already been reported in the [issues](https://github.com/olarila/olarila-os/issues)
2. If not, create a new issue with:
   - Clear, descriptive title
   - Steps to reproduce the problem
   - Expected behavior
   - Actual behavior
   - System information (hardware, OS version, etc.)
   - Screenshots if applicable

### Suggesting Features

1. Check existing feature requests
2. Create a new issue with:
   - Clear description of the feature
   - Use cases and benefits
   - Implementation ideas if you have them

### Submitting Code

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/amazing-feature`
3. Make your changes
4. Test thoroughly
5. Commit with clear message: `git commit -m 'Add amazing feature'`
6. Push to your fork: `git push origin feature/amazing-feature`
7. Create a Pull Request

### Code Style

- Follow existing code conventions
- Use meaningful variable and function names
- Comment complex logic
- Keep functions small and focused
- Write clean, readable code

### Testing

- Test your changes on multiple hardware configurations if possible
- Ensure no regressions
- Update documentation if needed

### Documentation

- Update README.md for new features
- Add comments to complex code
- Create or update documentation files

## Development Setup

### Prerequisites

- Linux host system (Ubuntu/Debian recommended)
- Build tools: gcc, make, git, wget, curl
- Internet connection
- At least 50GB free disk space

### Getting Started

```bash
# Clone the repository
git clone https://github.com/olarila/olarila-os.git
cd olarila-os

# Install dependencies
sudo apt-get update
sudo apt-get install build-essential git wget curl

# Make scripts executable
chmod +x build.sh
chmod +x scripts/*.sh
```

### Building the Project

```bash
# Build the entire project
./build.sh

# Clean build
./build.sh clean
```

### Project Structure

```
olarila-os/
├── build.sh              # Main build script
├── README.md            # Project documentation
├── CONTRIBUTING.md      # This file
├── LICENSE              # GNU GPL v3
├── config/              # Configuration files
│   └── kernel.config    # Linux kernel configuration
├── docs/                # Documentation
├── kernel/              # Kernel patches and modules
├── packages/            # Package definitions
│   └── pkgmanager       # Package manager script
├── scripts/             # Build and installation scripts
│   ├── installer.sh     # System installer
│   └── boot-chime.sh    # Boot sound script
├── system/              # System configuration
│   └── services/        # Systemd service files
└── ui/                  # Desktop environment
    ├── sway/            # Sway configuration
    └── waybar/          # Waybar configuration
```

## Code of Conduct

### Our Pledge

We are committed to providing a welcoming and inclusive experience for everyone.

### Our Standards

- Using welcoming and inclusive language
- Being respectful of differing viewpoints
- Gracefully accepting constructive criticism
- Focusing on what is best for the community

### Enforcement

Instances of abusive, harassing, or otherwise unacceptable behavior may be reported to the project maintainers.

## Questions?

If you have questions about contributing, please:
1. Check the documentation
2. Search existing issues
3. Open a new issue if needed

Thank you for contributing to OlarilaOS!
