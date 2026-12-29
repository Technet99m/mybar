#!/usr/bin/env bash
# Use the same backend for the status check and the click action.
if command -v pacman >/dev/null; then
    helper=""
    if command -v yay >/dev/null; then
        helper=yay
    elif command -v paru >/dev/null; then
        helper=paru
    fi

    if [[ ${1:-} == --install ]]; then
        if [[ -n $helper ]]; then
            exec kitty -- "$helper"
        fi
        exec kitty -- sudo pacman -Syu
    fi

    while [[ -f ${PACMAN_DB_PATH:-/var/lib/pacman}/db.lck || -f ${TMPDIR:-/tmp}/checkup-db-${UID}/db.lck ]]; do
        sleep 1
    done
    packages=$({
        checkupdates 2>/dev/null
        if [[ -n $helper ]]; then "$helper" -Qum 2>/dev/null; fi
    } | awk 'NF {print $1}')
elif command -v dnf >/dev/null; then
    if [[ ${1:-} == --install ]]; then
        exec kitty -- sudo dnf upgrade
    fi
    packages=$(LC_ALL=C dnf check-update -q 2>/dev/null | awk '/^[[:alnum:]]/ && NF >= 3 && $1 ~ /\./ {print $1}')
else
    packages=""
fi

jq -Rsc '
    split("\n") | map(select(length > 0)) as $packages |
    ($packages | length) as $count |
    (if $count == 0 then "" else ($count | tostring) end) as $text |
    {$text, alt: $text, class: (if $count > 100 then "red" elif $count > 25 then "yellow" else "green" end), $packages}
' <<< "$packages"
