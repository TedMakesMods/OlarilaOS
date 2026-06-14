# Security Policy

## Supported Versions

| Version | Supported          |
| ------- | ------------------ |
| 0.1.x   | ✅ Active development |

## Reporting a Vulnerability

We take security seriously. If you discover a security vulnerability in OlarilaOS, please:

1. **Do not** open a public issue
2. Email: security@olarila-os.org
3. Include as much detail as possible:
   - Type of vulnerability
   - Steps to reproduce
   - Potential impact
   - Suggested fix (if any)

## What to expect

- Acknowledgment within 48 hours
- Status update within 5 business days
- Credit for disclosure if desired

## Security Features

- **AppArmor** - Mandatory access control
- **Kernel hardening** - Stack protector, Fortify, ASLR, KASLR
- **Sandboxing** - Applications run in restricted environments
- **Permission system** - Camera, mic, files, network permissions
- **Firewall** - Built-in nftables firewall
- **Encryption** - Optional home directory encryption
- **Secure boot** - UEFI Secure Boot support
- **Signed packages** - GPG-verified package signatures
- **Automatic updates** - Verified, signed system updates with rollback
