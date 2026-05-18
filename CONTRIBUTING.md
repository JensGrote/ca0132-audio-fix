# Contributing to CA0132 Audio Fix

Thank you for considering contributing to this project! This is a small utility project, so contributions should be focused and minimal.

## How to Contribute

### Reporting Issues

If you encounter a problem:

1. **Search existing issues** first to avoid duplicates.
2. Include your system details:
   - Linux distribution and version
   - Kernel version (`uname -r`)
   - PipeWire version (`pipewire --version`)
   - Your Sound Blaster card model
   - Output of `cat /proc/asound/cards`
3. Include relevant logs:
   - `journalctl -k --no-hostname --no-pager | grep -i ctefx`
   - `dmesg | grep -i ca0132`
   - `amixer -c <card> contents`

### Pull Requests

1. Fork the repository.
2. Create a feature branch (`git checkout -b feat/my-change`).
3. Make your changes.
4. Test that the install script still works.
5. Commit with a clear message.
6. Push and open a Pull Request.

### Code Style

- Keep scripts **POSIX-compatible** where possible (bash is acceptable for the installer).
- Use 2-space indentation for shell scripts.
- Document any HDA verbs or hardware-specific values with references.

### Testing

If you add or modify hardware-specific fixes, please note:
- Your exact Sound Blaster model
- The codec dump (`cat /proc/asound/card*/codec#*`)
- The ALSA mixer state before and after

## Code of Conduct

By participating, you agree to maintain a welcoming and respectful environment for everyone. Harassment and trolling are not tolerated.
