#!/bin/bash
# Installer for Sound Blaster CA0132 Audio Fix
# Run with: sudo ./install.sh
#
# This script automates Steps 1-5 from the README.
# It does NOT modify your WirePlumber state — do that separately.

set -euo pipefail

echo "=== Sound Blaster CA0132 Audio Fix Installer ==="
echo ""

# --- Check root ---
if [ "$EUID" -ne 0 ]; then
    echo "ERROR: Please run as root (sudo ./install.sh)"
    exit 1
fi

# --- Step 1: Install packages ---
echo "[1/5] Installing required packages..."
apt-get update -qq
apt-get install -y -qq alsa-utils alsa-tools 2>/dev/null
echo "  Done."

# --- Step 2: Download firmware ---
echo "[2/5] Downloading missing ctefx-desktop.bin firmware..."
wget -q -O /lib/firmware/ctefx-desktop.bin \
  https://raw.githubusercontent.com/Conmanx360/linux-firmware/master/ctefx-desktop.bin
echo "  Done."

# --- Step 3: Install fix script ---
echo "[3/5] Installing fix script to /usr/local/bin/..."
cp scripts/sbaudio-fix.sh /usr/local/bin/sbaudio-fix.sh
chmod 755 /usr/local/bin/sbaudio-fix.sh
echo "  Done."

# --- Step 4: Install udev rule ---
echo "[4/5] Installing udev rule..."
cp udev/99-sbaudio-fix.rules /etc/udev/rules.d/99-sbaudio-fix.rules
chmod 644 /etc/udev/rules.d/99-sbaudio-fix.rules
udevadm control --reload-rules
echo "  Done."

# --- Step 5: Set mixer defaults ---
echo "[5/5] Setting ALSA mixer defaults (card 1)..."
CARD="${CARD:-1}"
amixer -c "$CARD" set Master 80% unmute 2>/dev/null || true
amixer -c "$CARD" set 'Output Select' 'Speakers' 2>/dev/null || true
amixer -c "$CARD" set 'HP/Speaker Auto Detect' on 2>/dev/null || true
amixer -c "$CARD" set Capture 90% unmute 2>/dev/null || true
amixer -c "$CARD" set 'Input Source' 'Microphone' 2>/dev/null || true
alsactl store
echo "  Done."
echo ""
echo "=== Installation complete! ==="
echo ""
echo "Next steps:"
echo "  1. Reboot, OR reload the driver manually:"
echo "     sudo sh -c 'echo -n \"0000:09:00.0\" > /sys/bus/pci/drivers/snd_hda_intel/unbind'"
echo "     sudo sh -c 'echo -n \"0000:09:00.0\" > /sys/bus/pci/drivers/snd_hda_intel/bind'"
echo "     systemctl --user restart pipewire wireplumber pipewire-pulse"
echo ""
echo "  2. Set WirePlumber default port to Line-Out:"
echo "     pactl set-sink-port <your-sink-name> analog-output-lineout\\;output-speaker"
echo ""
echo "  3. If card index is not 1, re-run with:"
echo "     sudo CARD=<N> ./install.sh"
echo ""
echo "See README.md for full details."
