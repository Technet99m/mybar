#!/usr/bin/env bash
# Run bootstrap.sh twice in an empty home directory. The second run must change nothing.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT   # -f: git objects are read-only

export LOG="$tmp/log" INSTALLED="$tmp/installed" BAR="$tmp/bar-running"
mkdir -p "$tmp/bin" "$tmp/home/.config/hypr" "$tmp/remote"
touch "$LOG" "$INSTALLED"

mock() { printf '#!/usr/bin/env bash\n%s\n' "$2" > "$tmp/bin/$1"; chmod +x "$tmp/bin/$1"; }
# "-T name" checks for a package, "-S --needed names" installs
install='shift 2; echo "install $*" >> "$LOG"; printf "%s\n" "$@" | sed "s/^pipewire-pulse$/pulse-native-provider/" >> "$INSTALLED"'
mock pacman "if [ \"\$1\" = -T ]; then grep -qxF -- \"\$2\" \"\$INSTALLED\"; else $install; fi"
mock yay "$install"
mock sudo 'exec "$@"'
mock quickshell 'if [ -f "$BAR" ]; then echo "[{}]"; else echo "No running instances"; fi'

remote() { # repo file content
    git init -q "$tmp/remote/$1.git"
    mkdir -p "$(dirname "$tmp/remote/$1.git/$2")"
    printf '#!/usr/bin/env bash\n%s\n' "$3" > "$tmp/remote/$1.git/$2"
    chmod +x "$tmp/remote/$1.git/$2"
    git -C "$tmp/remote/$1.git" add .
    git -C "$tmp/remote/$1.git" -c user.name=test -c user.email=test@localhost commit -qm test
}
remote mybar shell.qml ''
remote quick-nm launch.sh ''
remote quick-launch launch.sh 'echo "quick-launch $*" >> "$LOG"'
remote theme-switch apply.sh 'echo apply >> "$LOG"; touch "$BAR"
echo "$(dirname "$0")/apply.sh" > "$HOME/.config/tc99m/current-theme"'
mkdir "$tmp/remote/theme-switch.git/themes"
echo 'theme_name=Test' > "$tmp/remote/theme-switch.git/themes/test.sh"
git -C "$tmp/remote/theme-switch.git" add .
git -C "$tmp/remote/theme-switch.git" -c user.name=test -c user.email=test@localhost commit -qm theme

cp bootstrap.sh "$tmp/bootstrap.sh"
run() {
    env HOME="$tmp/home" PATH="$tmp/bin:$PATH" RICE_GIT="$tmp/remote" RICE_DIR= NO_DEPS= \
        HYPRLAND_INSTANCE_SIGNATURE=test bash "$tmp/bootstrap.sh" > "$tmp/out" 2>&1 ||
        { cat "$tmp/out"; exit 1; }
}
# Names, link targets, modification times and contents of everything in the home directory
state() { (cd "$tmp/home"; find . -printf '%p %l %T@\n' | sort; find . -type f -exec sha256sum {} + | sort); }

# Left by an interrupted clone
mkdir -p "$tmp/home/dev/rice/.mybar.partial/.git"

run
[ ! -e "$tmp/home/dev/rice/.mybar.partial" ]
for repo in mybar quick-nm quick-launch theme-switch; do
    [ -d "$tmp/home/dev/rice/$repo/.git" ]
done
[ "$(readlink "$tmp/home/.config/tc99m/quick-nm.sh")" = "$tmp/home/dev/rice/quick-nm/launch.sh" ]
grep -q '^install .*quickshell' "$LOG"
grep -qx 'install wlogout' "$LOG"
[ "$(grep -cx apply "$LOG")" = 1 ]
[ "$(tail -1 "$LOG")" = "quick-launch start" ]

state > "$tmp/before"
: > "$LOG"
run
state > "$tmp/after"
diff "$tmp/before" "$tmp/after"
# Starting the service again is the only action, and does nothing when it is running
[ "$(cat "$LOG")" = "quick-launch start" ]

# A bar that is not running is started again
rm "$BAR"
run
grep -qx apply "$LOG"

echo "Bootstrap checks passed"
