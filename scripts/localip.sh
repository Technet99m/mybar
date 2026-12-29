#!/usr/bin/env bash
# Output JSON: {"physical":[{"name":"...","address":"10.0.0.2/24"}],"wireguard":[...]}
# Lists every IPv4 address with its prefix length. Interfaces are classified by what the
# kernel reports, not by name: hardware sits on a bus (PCI, USB). Bridges, containers and
# VMs are left out.

ip -j -d -4 addr show 2>/dev/null | jq -c '
    def entries: map(.ifname as $name | .addr_info[]? | {name: $name, address: "\(.local)/\(.prefixlen)"});
    {
        physical:  (map(select(.parentbus)) | entries),
        wireguard: (map(select(.linkinfo.info_kind? == "wireguard")) | entries)
    }'
