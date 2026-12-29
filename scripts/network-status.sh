#!/usr/bin/env bash
# Keep the free-form field last so colons and backslashes stay literal.
export LC_ALL=C.UTF-8
wifi="" ethernet="" vpn=false
while IFS=: read -r type state device; do
    case "$type:$state" in
        wifi:connected)          wifi=${wifi:-$device} ;;
        ethernet:connected)      ethernet=${ethernet:-$device} ;;
        wireguard:connected*|vpn:connected*) vpn=true ;;
    esac
done < <(nmcli -t -e no -f TYPE,STATE,DEVICE device status 2>/dev/null)

if [[ -n $wifi ]]; then
    while IFS= read -r row; do
        [[ $row == yes:* ]] || continue
        row=${row#yes:}
        signal=${row%%:*}
        ssid=${row#*:}
        jq -cn --arg ssid "$ssid" --argjson signal "${signal:-0}" --argjson vpn "$vpn" \
            '{type:"wifi", $ssid, $signal, $vpn}'
        exit
    done < <(nmcli -t -e no -f ACTIVE,SIGNAL,SSID device wifi list ifname "$wifi" --rescan no 2>/dev/null)
fi

if [[ -n $ethernet ]]; then
    jq -cn --arg iface "$ethernet" --argjson vpn "$vpn" '{type:"ethernet", $iface, $vpn}'
else
    printf '{"type":"disconnected","vpn":%s}\n' "$vpn"
fi
