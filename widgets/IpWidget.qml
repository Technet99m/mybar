// IpWidget.qml — IP address pill, in the accent color while WireGuard is active.
// Hover: dropdown with the addresses of physical interfaces, then of WireGuard ones.

import QtQuick

Item {
    id: root
    required property var theme

    implicitWidth:  icon.implicitWidth + 24
    implicitHeight: parent.height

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
        text:           Icons.ipGlobe
        font.family:    "FiraCode Nerd Font Mono"
        font.pixelSize: Icons.ipSize
        color:          root._vpn ? theme.accent : theme.a(theme.primary, 0.75)
        Behavior on color { ColorAnimation { duration: 300 } }
    }

    // ── Dropdown ──────────────────────────────────────────────────────────
    HoverHandler {
        onHoveredChanged: hovered ? tip.show() : tip.hide()
    }

    TooltipContainer {
        id: tip
        theme:      root.theme
        targetItem: root

        Column {
            width:   240
            spacing: 6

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
