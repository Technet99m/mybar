#!/usr/bin/env bash
# Output JSON: {"physical":[{"name":"...","address":"10.0.0.2/24","routes":[]}],"wireguard":[...]}
# Lists every IPv4 address with its prefix length. Interfaces are classified by what the
# kernel reports, not by name: hardware sits on a bus (PCI, USB). Bridges, containers and
# VMs are left out. The last address of a WireGuard interface carries the networks routed
# through it, from all tables because wg-quick puts a default route in its own.

{
    ip -j -d -4 addr show
    ip -j -4 route show table all
} 2>/dev/null | jq -sc '
    (.[1] // []) as $routes
    | def cidr: if . == "default" then "0.0.0.0/0" elif contains("/") then . else . + "/32" end;
    def routes($name): [$routes[] | select(.dev == $name and (.type // "unicast") == "unicast") | .dst | cidr] | unique;
    def entries: map(.ifname as $name | .addr_info // []
        | map({name: $name, address: "\(.local)/\(.prefixlen)", routes: []}));
    (.[0] // []) | {
        physical:  (map(select(.parentbus)) | entries | add // []),
        wireguard: (map(select(.linkinfo.info_kind? == "wireguard")) | entries
            | map(select(length > 0) | .[-1].routes = routes(.[-1].name)) | add // [])
    }'
