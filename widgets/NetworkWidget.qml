// NetworkWidget.qml — WiFi / Ethernet / Disconnected pill, in the accent color
// while WireGuard is active.
// Hover: dropdown with the WiFi network and the addresses of physical interfaces,
// then of WireGuard ones. Click: open the network manager.

import QtQuick
import Quickshell.Io

Item {
    id: root
    required property var theme

    implicitWidth:  icon.implicitWidth + 24
    implicitHeight: parent.height

    readonly property string _type:   SystemStatus.network.value.type ?? "disconnected"
    readonly property string _ssid:   SystemStatus.network.value.ssid ?? ""
    readonly property int    _signal: SystemStatus.network.value.signal ?? 0

    readonly property var  _physical:  SystemStatus.ip.value.physical ?? []
    readonly property var  _wireguard: SystemStatus.ip.value.wireguard ?? []
    readonly property bool _vpn:       _wireguard.length > 0

    // ── Pill ──────────────────────────────────────────────────────────────
    Rectangle {
        anchors { fill: parent; topMargin: 4; bottomMargin: 4 }
        radius:       8
        color:        root._vpn ? theme.a(theme.accent, 0.14) : theme.a(theme.primary, 0.06)
        border.color: root._vpn ? theme.a(theme.accent, 0.35) : theme.a(theme.primary, 0.14)
        border.width: 1
        Behavior on color        { ColorAnimation { duration: 300 } }
        Behavior on border.color { ColorAnimation { duration: 300 } }
    }

    Text {
        id: icon
        anchors.centerIn: parent
        text: {
            if (root._type === "ethernet")     return Icons.networkEthernet
            if (root._type === "disconnected") return Icons.networkDisconnected
            return Icons.networkWifi
        }
        font.family:    "FiraCode Nerd Font Mono"
        font.pixelSize: Icons.networkSize
        color:          root._vpn ? theme.accent
                                  : theme.a(theme.primary, root._type === "disconnected" ? 0.40 : 0.90)
        Behavior on color { ColorAnimation { duration: 300 } }
    }

    // ── Interaction ───────────────────────────────────────────────────────
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape:  Qt.PointingHandCursor
        onEntered:    tip.show()
        onExited:     tip.hide()
        onClicked:    nmProc.running = true
    }

    Process {
        id: nmProc
        command: ["bash", "-c",
            "f=$HOME/.config/tc99m/quick-nm.sh; " +
            "if [ -x \"$f\" ]; then bash \"$f\"; else nm-connection-editor; fi"]
    }

    // ── Dropdown ──────────────────────────────────────────────────────────
    TooltipContainer {
        id: tip
        theme:      root.theme
        targetItem: root

        Column {
            width:   240
            spacing: 6

            // WiFi network and signal strength
            Item {
                visible: root._type === "wifi"
                width:   parent.width
                height:  20

                Text {
                    anchors {
                        left: parent.left
                        right: signal.left; rightMargin: 12
                        verticalCenter: parent.verticalCenter
                    }
                    text:           root._ssid
                    textFormat:     Text.PlainText
                    elide:          Text.ElideRight
                    font.family:    "Fira Sans"
                    font.pixelSize: 13
                    font.weight:    Font.DemiBold
                    color:          theme.a(theme.primary, 0.90)
                }

                Text {
                    id: signal
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    text:           root._signal + "%"
                    font.family:    "Fira Sans"
                    font.pixelSize: 12
                    color:          theme.a(theme.primary, 0.55)
                }
            }

            Rectangle {
                visible: root._type === "wifi"
                width:   parent.width
                height:  1
                color:   theme.a(theme.primary, 0.14)
            }

            IpSection {
                width:   parent.width
                theme:   root.theme
                title:   "Interfaces"
                entries: root._physical
                color:   theme.a(theme.primary, 0.90)
            }

            Rectangle {
                visible: root._vpn
                width:   parent.width
                height:  1
                color:   theme.a(theme.primary, 0.14)
            }

            IpSection {
                visible: root._vpn
                width:   parent.width
                theme:   root.theme
                title:   "WireGuard"
                entries: root._wireguard
                color:   theme.accent
            }
        }
    }
}
