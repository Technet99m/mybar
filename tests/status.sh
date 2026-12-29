#!/usr/bin/env bash
# Exercise the real scripts with a restricted PATH, including a fake terminal.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -r "$tmp"' EXIT
mkdir "$tmp/bin" "$tmp/power"
for tool in bash awk grep jq cat; do
    ln -s "$(command -v "$tool")" "$tmp/bin/$tool"
done

mock() {
    printf '#!/bin/bash\n%s\n' "$2" > "$tmp/bin/$1"
    chmod +x "$tmp/bin/$1"
}

run() {
    PATH="$tmp/bin" POWER_SUPPLY_DIR="$tmp/power" PACMAN_DB_PATH="$tmp" TMPDIR="$tmp" \
        bash "scripts/$1.sh" "${@:2}" 2>"$tmp/errors"
    if [[ -s $tmp/errors ]]; then
        cat "$tmp/errors" >&2
        return 1
    fi
}

mock nmcli 'case "$*" in
    *TYPE,STATE,DEVICE*) printf "%s\n" "$DEVICES" ;;
    *ACTIVE,SIGNAL,SSID*) printf "no:12:ignored\nyes:89:%s\n" "$SSID" ;;
esac'
export SSID='Home:5G "guest" \ test:'
export DEVICES=$'wifi:connected:wlan0\nwireguard:connected (externally):wg0'
run network-status | jq -e --arg ssid "$SSID" '.ssid == $ssid and .signal == 89 and .vpn'
DEVICES='ethernet:connected:eth0' run network-status | jq -e '.iface == "eth0" and (.vpn | not)'
DEVICES='' run network-status | jq -e '.type == "disconnected"'

mock ip 'case "$*" in *route*) cat "$ROUTES" ;; *) cat "$ADDRESSES" ;; esac'
export ADDRESSES="$tmp/addresses" ROUTES="$tmp/routes"
cat > "$ADDRESSES" <<'JSON'
[{"ifname":"lo","addr_info":[{"local":"127.0.0.1","prefixlen":8}]},
 {"ifname":"end0","parentbus":"usb","addr_info":[{"local":"10.0.0.2","prefixlen":24},{"local":"10.0.0.3","prefixlen":16}]},
 {"ifname":"wlan0","parentbus":"pci","addr_info":[{"local":"192.168.0.2","prefixlen":24}]},
 {"ifname":"enp2s0","parentbus":"pci","addr_info":[]},
 {"ifname":"docker0","linkinfo":{"info_kind":"bridge"},"addr_info":[{"local":"172.17.0.1","prefixlen":16}]},
 {"ifname":"office","linkinfo":{"info_kind":"wireguard"},"addr_info":[{"local":"10.5.0.2","prefixlen":32},{"local":"10.6.0.2","prefixlen":24}]}]
JSON
cat > "$ROUTES" <<'JSON'
[{"dst":"default","dev":"wlan0"},
 {"dst":"10.9.0.1","dev":"office"},
 {"dst":"10.6.0.0/24","dev":"office"},
 {"dst":"default","dev":"office","table":"51820"},
 {"type":"local","dst":"10.5.0.2","dev":"office","table":"local"},
 {"type":"broadcast","dst":"10.6.0.255","dev":"office","table":"local"}]
JSON
run localip | jq -e '[.physical[] | .name + " " + .address] == ["end0 10.0.0.2/24", "end0 10.0.0.3/16", "wlan0 192.168.0.2/24"]
    and .wireguard == [{name: "office", address: "10.5.0.2/32", routes: []},
        {name: "office", address: "10.6.0.2/24", routes: ["0.0.0.0/0", "10.6.0.0/24", "10.9.0.1/32"]}]'
echo '[{"ifname":"lo","addr_info":[]}]' > "$ADDRESSES"
run localip | jq -e '. == {physical: [], wireguard: []}'

mock wpctl 'echo "Volume: 0.29 [MUTED]"'
mock pactl 'exit 0'
mock rfkill 'echo "Soft blocked: yes"'
run sound-status | jq -e '.volume == 29 and .muted and .mic_muted'
run bluetooth-status | jq -e '.status == "off" and (.active | not)'
mock rfkill 'echo "Soft blocked: no"'
run bluetooth-status | jq -e '.status == "on"'
mock pactl 'echo bluez_output.device'
run bluetooth-status | jq -e '.status == "connected" and .active'

run battery-status | jq -e '.present == false'
mkdir "$tmp/power/BAT0"
echo 0 > "$tmp/power/BAT0/capacity"
echo 0 > "$tmp/power/BAT0/present"
run battery-status | jq -e '.present == false'
echo 1 > "$tmp/power/BAT0/present"
run battery-status | jq -e '.present and .capacity == 0'

rm -r "$tmp/power/BAT0"
mkdir "$tmp/power/AC" "$tmp/power/hidpp_battery_0" "$tmp/power/macsmc-battery"
echo Mains > "$tmp/power/AC/type"
echo Battery | tee "$tmp/power/hidpp_battery_0/type" > "$tmp/power/macsmc-battery/type"
echo Device > "$tmp/power/hidpp_battery_0/scope"
echo 3 > "$tmp/power/hidpp_battery_0/capacity"
echo 79 > "$tmp/power/macsmc-battery/capacity"
run battery-status | jq -e '.present and .capacity == 79'

mock kitty 'echo "$*"'
mock dnf 'echo "Kernel.x86_64 1.2-3 updates"; exit 100'
run check-updates | jq -e '.packages == ["Kernel.x86_64"] and .text == "1"'
[[ $(run check-updates --install) == "-- sudo dnf upgrade" ]]
mock pacman 'exit 0'
mock checkupdates 'exit 2'
run check-updates | jq -e '.packages == [] and .text == ""'
[[ $(run check-updates --install) == "-- sudo pacman -Syu" ]]
mock checkupdates 'echo "linux 1 -> 2"'
for helper in paru yay; do
    mock "$helper" 'echo "aur-pkg 2 -> 3"'
    run check-updates | jq -e '.packages == ["linux","aur-pkg"] and .text == "2"'
    [[ $(run check-updates --install) == "-- $helper" ]]
done
echo "Status checks passed"
