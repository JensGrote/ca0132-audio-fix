# Creative CA0132 (Sound Blaster) Audio Fix for Linux

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

Fix no-sound issues on **Creative Sound Blaster** cards with the **CA0132 (Sound Core3D)** chipset under Linux with **PipeWire/WirePlumber**.

**Supported cards:** Sound Blaster Z, ZxR, Recon3D, Recon3Di, Sound BlasterX AE-5 Plus, SB1570 Audigy Fx

---

## The Problem

After booting Linux, you may experience:
- **No sound** from the rear line-out (green 3.5mm jack)
- Sound only from the **front headphone jack**
- `Master` channel at **0% and muted**
- Kernel log shows: `Direct firmware load for ctefx-desktop.bin failed with error -2`

**Root cause:** The line-out pin is disabled (`Pin-ctls: 0x00`) and the external amplifier is powered down (`EAPD: 0x0`) in the HDA codec registers.

---

## What This Fix Does

| Component | Purpose |
|---|---|
| `ctefx-desktop.bin` firmware | Required DSP firmware for desktop card features (missing from most distros) |
| `sbaudio-fix.sh` + udev rule | Enables line-out pin control (`0x40`) and amplifier (`0x02`) on every boot |
| ALSA mixer defaults | Unmutes Master volume, sets Output Select to Speakers |
| WirePlumber route config | Ensures the line-out port is the active audio sink port |

---

## Installation

### Quick Install

```bash
# 1. Clone the repo
git clone https://github.com/YOUR_USER/ca0132-audio-fix.git
cd ca0132-audio-fix

# 2. Run the installer (as root)
sudo ./install.sh

# 3. Reboot or reload the driver (see below)
```

### Manual Install

#### Step 1: Install dependencies

```bash
sudo apt-get update
sudo apt-get install -y alsa-utils alsa-tools
```

#### Step 2: Download missing firmware

```bash
sudo wget -O /lib/firmware/ctefx-desktop.bin \
  https://raw.githubusercontent.com/Conmanx360/linux-firmware/master/ctefx-desktop.bin
```

#### Step 3: Install fix script

```bash
sudo cp scripts/sbaudio-fix.sh /usr/local/bin/sbaudio-fix.sh
sudo chmod 755 /usr/local/bin/sbaudio-fix.sh
```

#### Step 4: Install udev rule

```bash
sudo cp udev/99-sbaudio-fix.rules /etc/udev/rules.d/
sudo chmod 644 /etc/udev/rules.d/99-sbaudio-fix.rules
sudo udevadm control --reload-rules
sudo udevadm trigger --subsystem-match=sound
```

#### Step 5: Fix ALSA mixer settings

```bash
# Unmute and set volume (adjust -c N to your card number)
amixer -c 1 set Master 80% unmute
amixer -c 1 set 'Output Select' 'Speakers'
amixer -c 1 set 'HP/Speaker Auto Detect' on
amixer -c 1 set Capture 90% unmute
amixer -c 1 set 'Input Source' 'Microphone'
sudo alsactl store
```

#### Step 6: Fix WirePlumber default port

```bash
# Find your sink name
pactl list sinks short | grep Creative

# Set the port to line-out
pactl set-sink-port alsa_output.pci-XXXX_XX_XX.X.analog-stereo \
  analog-output-lineout\;output-speaker
```

If the port doesn't stick after reboot, edit `~/.local/state/wireplumber/default-routes` and remove any `analog-output-headphones` entries.

### Reload the driver without rebooting

```bash
# Find your PCI address
lspci -nn | grep -i audio | grep Creative
# Example: 09:00.0 Audio device: Creative Labs CA0132 ...

# Unbind and rebind
sudo sh -c 'echo -n "0000:09:00.0" > /sys/bus/pci/drivers/snd_hda_intel/unbind'
sudo sh -c 'echo -n "0000:09:00.0" > /sys/bus/pci/drivers/snd_hda_intel/bind'

# Restart audio services
systemctl --user restart pipewire wireplumber pipewire-pulse
```

---

## File Structure

```
ca0132-audio-fix/
├── README.md               ← This file
├── install.sh              ← Automatic installer (run as root)
├── scripts/
│   └── sbaudio-fix.sh      ← HDA-verb fix script (Pin-ctls + EAPD)
├── udev/
│   └── 99-sbaudio-fix.rules ← udev rule to trigger on card detection
└── wireplumber/
    └── default-routes       ← Example WirePlumber route config
```

---

## Verification

```bash
# 1. Check firmware loaded
journalctl -k --no-hostname --no-pager | grep -i ctefx

# 2. Check pin control is enabled
grep -A6 "Node 0x0b" /proc/asound/card1/codec#1 | grep -E "Pin-ctls|EAPD"
# Expected: Pin-ctls: 0x40: OUT, EAPD 0x2: EAPD

# 3. Play a test tone
python3 -c "
import wave, struct, math
with wave.open('/tmp/test.wav', 'w') as wf:
    wf.setnchannels(2); wf.setsampwidth(2); wf.setframerate(44100)
    for i in range(88200):
        v = int(0.3 * 32767 * math.sin(2 * math.pi * 440 * i / 44100))
        wf.writeframes(struct.pack('<h', v) * 2)
"
pw-play /tmp/test.wav
```

---

## Troubleshooting

### "No such entity" in pactl
WirePlumber's state may have stale entries. Edit `~/.local/state/wireplumber/default-routes` and remove headphone routes, keeping only the line-out route.

### Sound only from headphones
Run the hda-verb commands manually:
```bash
sudo hda-verb /dev/snd/hwC1D1 0x0b 0x70F 0x40
sudo hda-verb /dev/snd/hwC1D1 0x0b 0x70C 0x02
```

### Microphone not working
```bash
amixer -c 1 set Capture 90% unmute
amixer -c 1 set 'Input Source' 'Microphone'
```

### Different card number
Find your card with `cat /proc/asound/cards` and adjust `-c N` and `/dev/snd/hwCNDN` accordingly.

---

## How It Works

The CA0132 codec uses HDA verbs to control its hardware pins. Two verbs fix the line-out:

| Verb | Hex | Effect |
|---|---|---|
| `SET_PIN_WIDGET_CONTROL` | `0x70F` payload=`0x40` | Enables OUTPUT on the pin |
| `SET_EAPD_BTLENABLE` | `0x70C` payload=`0x02` | Powers up the external amplifier |

These are sent via `hda-verb` (from `alsa-tools`) to the hwdep device.

The kernel module `snd-hda-codec-ca0132` also needs `ctefx-desktop.bin` firmware — the base `ctefx.bin` alone doesn't properly initialize desktop GPIO/pin routing.

---

## References

- [CA0132 driver in Linux kernel (patch_ca0132.c)](https://github.com/torvalds/linux/blob/master/sound/pci/hda/patch_ca0132.c)
- [ctefx-desktop.bin firmware source](https://github.com/Conmanx360/linux-firmware)
- [Arch Wiki: Creative Sound Blaster](https://wiki.archlinux.org/title/Creative_Sound_BLaster)
- [Reddit: Sound Blaster Linux Driver](https://www.reddit.com/r/SoundBlasterOfficial/comments/9mm5ad/sound_blaster_r3dr3dizzxrae5_linux_driver/)

---

## License

MIT
