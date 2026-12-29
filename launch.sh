#!/usr/bin/env bash
# Kill any running instance of this checkout and launch mybar.
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
for _ in 1 2 3 4 5; do   # one instance per call
    quickshell kill -p "$DIR" >/dev/null 2>&1 || break
done
sleep 0.2
quickshell -p "$DIR" &
