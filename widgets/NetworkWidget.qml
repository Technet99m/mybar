// NetworkWidget.qml — WiFi / Ethernet / Disconnected status pill
// Shows connection type, SSID or interface, signal strength, and VPN indicator.
// Click opens NetworkManager settings.

import QtQuick
import Quickshell.Io

Item {
    id: root
    required property var theme

    // collapsed = icon only; expanded = icon + label + signal
    readonly property bool _hovered: hoverArea.containsMouse

    width:          content.implicitWidth + 24
    implicitHeight: parent.height

    readonly property string _type:   SystemStatus.network.value.type ?? "disconnected"
    readonly property string _ssid:   SystemStatus.network.value.ssid ?? ""
    readonly property int    _signal: SystemStatus.network.value.signal ?? 0
    readonly property string _iface:  SystemStatus.network.value.iface ?? ""

    // ── Derived ──────────────────────────────────────────────────────────────
    readonly property color _netColor:
        _type === "disconnected" ? theme.accent : theme.a(theme.primary, 0.90)

    readonly property string _label: {
        if (_type === "wifi")         return _ssid
        if (_type === "ethernet")     return _iface
        return "—"
    }

    // ── Background pill ───────────────────────────────────────────────────
    Rectangle {
        anchors { fill: parent; topMargin: 4; bottomMargin: 4 }
        radius:       8
        color:        theme.a(theme.primary, 0.06)
        border.color: _type === "disconnected"
                        ? theme.a(theme.accent, 0.35)
                        : theme.a(theme.primary, 0.14)
        border.width: 1
        Behavior on border.color { ColorAnimation { duration: 300 } }
    }

    // ── Content ───────────────────────────────────────────────────────────
    Row {
        id: content
        anchors.centerIn: parent
        spacing: 7

        // Network icon
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: {
                if (root._type === "ethernet")     return Icons.networkEthernet
                if (root._type === "disconnected") return Icons.networkDisconnected
                return Icons.networkWifi
            }
            font.family:    "FiraCode Nerd Font Mono"
            font.pixelSize: Icons.networkSize
            color:          root._netColor
            Behavior on color { ColorAnimation { duration: 300 } }
        }

        // Details: SSID + signal — clipped wrapper animates width
        Item {
            id: detailsWrapper
            anchors.verticalCenter: parent.verticalCenter
            height: root.implicitHeight
            width:  root._hovered ? detailsRow.implicitWidth : 0
            clip:    true
            opacity: root._hovered ? 1 : 0
            Behavior on width   { NumberAnimation { duration: 180; easing.type: Easing.InOutQuad } }
            Behavior on opacity { NumberAnimation { duration: 150 } }

            Row {
                id: detailsRow
                anchors.verticalCenter: parent.verticalCenter
                spacing: 7

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text:           root._label
                    textFormat:     Text.PlainText
                    font.family:    "Fira Sans"
                    font.pixelSize: 13
                    font.weight:    Font.DemiBold
                    color:          root._netColor
                    Behavior on color { ColorAnimation { duration: 300 } }
                }

                Text {
                    visible:        root._type === "wifi"
                    anchors.verticalCenter: parent.verticalCenter
                    text:           root._signal + "%"
                    font.family:    "Fira Sans"
                    font.pixelSize: 12
                    color:          theme.a(theme.primary, 0.55)
                }
            }
        }
    }

    // ── Interaction ───────────────────────────────────────────────────────
    MouseArea {
        id:           hoverArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape:  Qt.PointingHandCursor
        onClicked:    nmProc.running = true
    }

    Process {
        id: nmProc
        command: ["bash", "-c",
            "f=$HOME/.config/tc99m/quick-nm.sh; " +
            "if [ -x \"$f\" ]; then bash \"$f\"; else nm-connection-editor; fi"]
    }
}
