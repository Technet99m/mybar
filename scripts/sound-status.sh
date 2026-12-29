#!/usr/bin/env bash
# Output JSON: {"volume":N,"muted":bool,"mic_muted":bool,"headset":bool}
# headset=true when the default audio sink is a bluetooth (bluez) device.

export LC_ALL=C
vol_raw=$(wpctl get-volume @DEFAULT_AUDIO_SINK@   2>/dev/null || echo "Volume: 0.00")
mic_raw=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null || echo "Volume: 0.00")

vol_pct=$(awk '{printf "%.0f", $2 * 100}' <<< "$vol_raw")

vol_muted=false
[[ $vol_raw == *MUTED* ]] && vol_muted=true

mic_muted=false
[[ $mic_raw == *MUTED* ]] && mic_muted=true

headset=false
default_sink=$(pactl get-default-sink 2>/dev/null)
[[ $default_sink == *bluez* ]] && headset=true

printf '{"volume":%d,"muted":%s,"mic_muted":%s,"headset":%s}' \
    "$vol_pct" "$vol_muted" "$mic_muted" "$headset"
