#!/bin/bash
# Sound Blaster CA0132 Audio Fix
# Enables the rear line-out pin and external amplifier after boot
# Applied on every boot via udev rule
#
# Usage: Place in /usr/local/bin/ and trigger via udev rule or run manually
#
# HDA verbs used:
#   0x70F = SET_PIN_WIDGET_CONTROL, payload 0x40 = OUTPUT enable
#   0x70C = SET_EAPD_BTLENABLE, payload 0x02 = EAPD + Speaker enable

HDA_DEV="/dev/snd/hwC1D1"

# Wait for the device to appear (up to 5 seconds)
for i in $(seq 1 5); do
    if [ -c "$HDA_DEV" ]; then
        break
    fi
    sleep 1
done

if [ ! -c "$HDA_DEV" ]; then
    logger -t sbaudio-fix "ERROR: hwdep device $HDA_DEV not found"
    exit 1
fi

# Set Pin Control for Line Out (Node 0x0b) to OUTPUT (0x40)
/usr/bin/hda-verb "$HDA_DEV" 0x0b 0x70F 0x40

# Enable External Amplifier (EAPD) for Line Out (Node 0x0b)
/usr/bin/hda-verb "$HDA_DEV" 0x0b 0x70C 0x02

logger -t sbaudio-fix "CA0132 line-out pin control and EAPD enabled"
exit 0
