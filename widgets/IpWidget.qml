// IpWidget.qml — Network IP pill.
// Collapsed: network icon only.
// Hover: expands to show LAN / WireGuard / WLAN addresses.
// Unavailable addresses shown as 0.0.0.0 with faded opacity.

import QtQuick

Item {
    id: root
    required property var theme

    implicitHeight: parent.height
    implicitWidth:  baseIcon.implicitWidth + 24 +
                    (_hovered ? expandRow.implicitWidth : 0)
    clip: true

    Behavior on implicitWidth {
        NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
    }

    readonly property string _lan:  SystemStatus.ip.value.lan ?? "0.0.0.0"
    readonly property string _wg:   SystemStatus.ip.value.wg ?? "0.0.0.0"
    readonly property string _wlan: SystemStatus.ip.value.wlan ?? "0.0.0.0"
    readonly property bool   _vpn:  SystemStatus.ip.value.vpn ?? false
    property bool _hovered: false

    // ── Background pill ───────────────────────────────────────────────────
    Rectangle {
        anchors { fill: parent; topMargin: 4; bottomMargin: 4 }
        radius:       8
        color:        _vpn ? theme.a(theme.accent, 0.14) : theme.a(theme.primary, 0.06)
        border.color: _vpn ? theme.a(theme.accent, 0.35) : theme.a(theme.primary, 0.14)
        border.width: 1
        Behavior on color        { ColorAnimation { duration: 300 } }
        Behavior on border.color { ColorAnimation { duration: 300 } }
    }

    // ── Content ───────────────────────────────────────────────────────────
    Row {
        anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
        spacing: 0

        // Base icon — always visible
        Text {
            id: baseIcon
            anchors.verticalCenter: parent.verticalCenter
            text:           Icons.ipGlobe
            font.family:    "FiraCode Nerd Font Mono"
            font.pixelSize: Icons.ipSize
            color:          _vpn ? theme.accent : theme.a(theme.primary, 0.75)
            Behavior on color { ColorAnimation { duration: 300 } }
        }

        // Expanded IP list
        Row {
            id: expandRow
            anchors.verticalCenter: parent.verticalCenter
            spacing: 0
            opacity: root._hovered ? 1.0 : 0.0
            Behavior on opacity { NumberAnimation { duration: 150 } }

            IpEntry {
                height:  root.height
                address: root._lan
                active:  root._lan  !== "0.0.0.0"
                vpn:     root._vpn
                theme:   root.theme
            }

            IpEntry {
                height:  root.height
                address: root._wg
                active:  root._wg   !== "0.0.0.0"
                vpn:     root._vpn
                theme:   root.theme
            }

            IpEntry {
                height:  root.height
                address: root._wlan
                active:  root._wlan !== "0.0.0.0"
                vpn:     root._vpn
                theme:   root.theme
            }
        }
    }

    // ── Hover ─────────────────────────────────────────────────────────────
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape:  Qt.PointingHandCursor
        onEntered:    root._hovered = true
        onExited:     root._hovered = false
    }
}
