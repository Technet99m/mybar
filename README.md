# mybar

> **This repository has moved.** mybar now lives in [Technet99m/rice](https://github.com/Technet99m/rice/tree/main/mybar), together with the rest of the desktop. This one is archived and gets no updates.

A minimal but opinionated Wayland status bar built with [Quickshell](https://quickshell.outfoxxed.me/) (QML). Designed as a Waybar replacement for Hyprland, with live theme switching driven by [theme-switch](https://github.com/technet99m/theme-switch).

## Features

- **Workspaces** — 10 persistent Hyprland workspace buttons per screen
- **Clock** — current time and date
- **Memory** — used / total RAM with tooltip
- **Updates** — pending package count (Arch via `checkupdates` + yay/paru AUR; Fedora via `dnf`)
- **Sound** — volume, mic mute, bluetooth status; scroll to change volume
- **Network** — WiFi or Ethernet, in the accent color while WireGuard is active; hover lists the WiFi network and signal, the addresses of physical interfaces, then of WireGuard ones with the networks routed through them
- **Battery** — capacity and time estimate, hidden when no battery is present
- **Power** — left-click for wlogout, right-click to lock with hyprlock
- **Live theming** — colors reload instantly when you switch themes with theme-switch

## Dependencies

| Tool | Purpose |
|------|---------|
| [Quickshell](https://quickshell.outfoxxed.me/) | Shell framework (QML runtime) |
| Hyprland | Window manager (workspace IPC) |
| NetworkManager (`nmcli`) | Network status |
| PipeWire + WirePlumber (`wpctl`, `pactl`) | Audio/bluetooth status |
| `rfkill` | Bluetooth adapter detection |
| `checkupdates` (`pacman-contrib`) | Arch update checking |
| yay or paru | AUR update checking (optional) |
| hyprlock | Lock screen (right-click power button) |
| wlogout (AUR) | Power menu (left-click power button) |
| `jq`, `python3` | Network, update and power menu JSON, per-process memory tooltip |
| pavucontrol, blueman, kitty | Click actions (volume, bluetooth, updates) |
| FiraCode Nerd Font Mono | Icon glyphs |
| Fira Sans | Label text |

## Quick setup (fresh Arch machine)

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Technet99m/mybar/master/bootstrap.sh)
```

`bootstrap.sh` installs the missing dependencies (pacman, plus AUR ones via yay/paru if available), clones mybar, [quick-nm](https://github.com/technet99m/quick-nm), [quick-launch](https://github.com/technet99m/quick-launch) and [theme-switch](https://github.com/technet99m/theme-switch) side by side into `~/dev/rice` (override with `RICE_DIR`), links quick-nm into `~/.config/tc99m/`, applies a theme, starts mybar and the quick-launch systemd user service, and prints the Hyprland lines to add if your config doesn't start the rice yet. It is safe to re-run: it only does what is still missing, and leaves existing checkouts, a running bar and its theme alone. Run `./bootstrap.sh` from an existing checkout to set up its siblings. Use `RICE_GIT=git@github.com:Technet99m` to clone over SSH and `NO_DEPS=1` to skip package installation.

## Installation

```bash
git clone https://github.com/Technet99m/mybar ~/dev/rice/mybar
```

All script paths are resolved relative to the QML files at runtime, so the project works from any directory. theme-switch expects mybar to be cloned next to it (it restarts the bar via `../mybar/launch.sh`).

### Theme integration

mybar reads colors from `~/.config/tc99m/current-theme`, the same file written by [theme-switch](https://github.com/technet99m/theme-switch). Without it the bar still works — it falls back to a purple palette defined in `Theme.qml`.

To use live theming, install theme-switch and configure your themes there. mybar will pick up color changes instantly via file watching.

### Fonts

Install FiraCode Nerd Font Mono and Fira Sans (e.g. from your distro's repos or [nerdfonts.com](https://www.nerdfonts.com)):

```bash
# Arch
sudo pacman -S ttf-fira-sans
yay -S ttf-firacode-nerd
```

## Usage

```bash
# Launch (from the cloned directory)
quickshell -p .

# Or use the helper script (kills any running instance first)
bash launch.sh
```

To autostart with Hyprland, add to `hyprland.conf` (adjust path to where you cloned):

```
exec-once = bash ~/dev/rice/mybar/launch.sh
```

With theme-switch installed, start `theme-switch/apply.sh` instead — it applies the saved theme and then starts mybar.

## Defaults and customization

All monitors share the same system checks. Each bar handles its own scrolling and hover state.

| Widget | Action | Default |
|--------|--------|---------|
| NetworkWidget | click | `~/.config/tc99m/quick-nm.sh` if present, otherwise `nm-connection-editor` |
| SoundWidget (BT section) | click | `blueman-manager` |
| UpdatesWidget | hover | Show up to 20 packages at a time. Scroll over the count or list, or drag the scrollbar to see the rest. |
| UpdatesWidget | left-click | Open Kitty with yay, paru or `sudo pacman -Syu` on Arch, or `sudo dnf upgrade` on Fedora |
| UpdatesWidget | right-click | Refresh the package list |
| PowerWidget | left-click | `wlogout` (with margin calculated from monitor resolution) |
| PowerWidget | right-click | `hyprlock` |

The updates command lives in `scripts/check-updates.sh`. Other click actions live in their widget files.

## Testing

Run `bash tests/status.sh` to check network, audio, battery and update handling with mock devices and package managers. The tests use a fake terminal and do not install packages.


## File structure

```
mybar/
├── shell.qml              — ShellRoot entry; spawns one Bar per screen
├── Bar.qml                — PanelWindow (top-anchored, 36 px); wires up all widgets
├── Theme.qml              — Live color loader; watches ~/.config/tc99m/current-theme
├── launch.sh              — Helper: kills old instance and relaunches
├── bootstrap.sh           — Fresh-machine setup for mybar and its sibling repos
├── widgets/
│   ├── qmldir             — QML module registry (add new widgets here)
│   ├── Icons.qml          — Nerd Font codepoint constants
│   ├── SystemStatus.qml   — Shared clock and system polling for all screens
│   ├── TooltipContainer.qml
│   ├── Workspaces.qml
│   ├── Clock.qml
│   ├── MemoryWidget.qml
│   ├── UpdatesWidget.qml
│   ├── SoundWidget.qml
│   ├── NetworkWidget.qml / IpSection.qml
│   ├── BatteryWidget.qml
│   └── PowerWidget.qml
└── scripts/               — Shell scripts called by widgets for system data
    ├── network-status.sh
    ├── battery-status.sh
    ├── sound-status.sh
    ├── memory.sh
    ├── check-updates.sh
    ├── localip.sh
    ├── bluetooth-status.sh
    ├── memory-top.sh
    ├── wlogout.sh
    └── vpn-status.sh
```

## Related projects

- [theme-switch](https://github.com/technet99m/theme-switch) — Quickshell-based fullscreen theme picker that drives mybar's live color reloading
- [quick-nm](https://github.com/technet99m/quick-nm) — Quickshell NetworkManager frontend
- [quick-launch](https://github.com/technet99m/quick-launch) — Quickshell app launcher with a built-in calculator
