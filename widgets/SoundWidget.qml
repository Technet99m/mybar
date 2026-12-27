// SoundWidget.qml — Volume, mic, and bluetooth status pill
// - Volume icon + percentage (red when muted, headphone icon when BT audio active)
// - Mic icon (red when muted)
// - Bluetooth icon (hidden when adapter off, blue when connected/active)
// Left-click: pavucontrol  Right-click: bluetooth manager  Scroll: adjust volume

import QtQuick
import Quickshell.Io

Item {
    id: root
    required property var theme

    implicitWidth:  content.implicitWidth + 24
    implicitHeight: parent.height

    readonly property int    _volume:   SystemStatus.sound.value.volume ?? 50
    readonly property bool   _muted:    SystemStatus.sound.value.muted ?? false
    readonly property bool   _micMuted: SystemStatus.sound.value.mic_muted ?? false
    readonly property bool   _headset:  SystemStatus.sound.value.headset ?? false
    readonly property string _btStatus: SystemStatus.bluetooth.value.status ?? "off"
    readonly property bool   _btActive: SystemStatus.bluetooth.value.active ?? false

    // ── Derived ──────────────────────────────────────────────────────────────
    readonly property color _volColor:
        _muted ? theme.accent : theme.a(theme.primary, 0.90)

    readonly property color _micColor:
        _micMuted ? theme.accent : theme.a(theme.primary, 0.90)

    readonly property color _btColor:    _btActive ? theme.accent : theme.a(theme.primary, 0.85)
    readonly property real  _btOpacity: {
        if (_btActive)                 return 1.0
        if (_btStatus === "connected") return 0.85
        if (_btStatus === "on")        return 0.45
        return                                0.20  // off — very dim
    }

    // ── Volume scroll processes ───────────────────────────────────────────
    Process {
        id: volUpProc
        command: ["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", "5%+"]
        onRunningChanged: if (!running) SystemStatus.sound.refresh()
    }
    Process {
        id: volDownProc
        command: ["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", "5%-"]
        onRunningChanged: if (!running) SystemStatus.sound.refresh()
    }

    // ── Background pill ───────────────────────────────────────────────────
    Rectangle {
        anchors { fill: parent; topMargin: 4; bottomMargin: 4 }
        radius:       8
        color:        theme.a(theme.primary, 0.06)
        border.color: theme.a(theme.primary, 0.14)
        border.width: 1
    }

    // ── Content row ───────────────────────────────────────────────────────
    // Two clickable sections side-by-side inside the pill:
    //   audioSection  |  btSection
    Row {
        id: content
        anchors.centerIn: parent
        spacing: 0

        // ── Audio section (vol + mic) — click opens pavucontrol ────────────
        Item {
            id: audioSection
            height:        root.height
            implicitWidth: audioRow.implicitWidth + 14  // 7px padding each side

            Row {
                id: audioRow
                anchors.centerIn: parent
                spacing: 7

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: {
                        if (root._muted)       return Icons.volOff
                        if (root._headset)     return Icons.headphone
                        if (root._volume < 34) return Icons.volLow
                        return Icons.volHigh
                    }
                    font.family:    "FiraCode Nerd Font Mono"
                    font.pixelSize: Icons.volSize
                    color:          root._volColor
                    Behavior on color { ColorAnimation { duration: 200 } }
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text:           root._muted ? "—" : (root._volume + "%")
                    font.family:    "Fira Sans"
                    font.pixelSize: 13
                    font.weight:    Font.DemiBold
                    color:          root._volColor
                    Behavior on color { ColorAnimation { duration: 200 } }
                }

                Rectangle {
                    width: 1; height: 14
                    anchors.verticalCenter: parent.verticalCenter
                    color: theme.a(theme.primary, 0.20)
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text:           root._micMuted ? Icons.micSlash : Icons.micOn
                    font.family:    "FiraCode Nerd Font Mono"
                    font.pixelSize: Icons.micSize
                    color:          root._micColor
                    Behavior on color { ColorAnimation { duration: 200 } }
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape:  Qt.PointingHandCursor
                onClicked:    pavucontrolProc.running = true
                onWheel: function(wheel) {
                    if (wheel.angleDelta.y > 0) {
                        if (!volUpProc.running)   volUpProc.running   = true
                    } else {
                        if (!volDownProc.running) volDownProc.running = true
                    }
                }
            }
        }

        // ── Bluetooth section — always visible, click opens bluetooth manager ─
        Item {
            id: btSection
            width:  btRow.implicitWidth + 14
            height: root.height

            Row {
                id: btRow
                anchors.centerIn: parent
                spacing: 7

                Rectangle {
                    width: 1; height: 14
                    anchors.verticalCenter: parent.verticalCenter
                    color: theme.a(theme.primary, 0.20)
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text:           root._btActive ? Icons.headphone : Icons.bluetooth
                    font.family:    "FiraCode Nerd Font Mono"
                    font.pixelSize: Icons.bluetoothSize
                    color:          root._btColor
                    opacity:        root._btOpacity
                    Behavior on color   { ColorAnimation  { duration: 200 } }
                    Behavior on opacity { NumberAnimation { duration: 200 } }
                }

                // "off" label — only shown when adapter is off
                Text {
                    visible:        root._btStatus === "off"
                    width:          visible ? implicitWidth : 0
                    anchors.verticalCenter: parent.verticalCenter
                    text:           "off"
                    font.family:    "Fira Sans"
                    font.pixelSize: 12
                    color:          theme.a(theme.primary, 0.20)
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape:  Qt.PointingHandCursor
                onClicked:    btManagerProc.running = true
            }
        }
    }

    Process { id: pavucontrolProc; command: ["pavucontrol"] }
    Process { id: btManagerProc;   command: ["blueman-manager"] }
}
