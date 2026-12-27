// UpdatesWidget.qml — Pending system update count
// Hidden when there are 0 updates.
// Click opens the installer in a kitty terminal.

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic

Item {
    id: root
    required property var theme

    visible:        _count !== ""
    onVisibleChanged: if (!visible) tip.visible = false
    implicitWidth:  visible ? content.implicitWidth + 24 : 0
    implicitHeight: parent.height

    readonly property string _count: SystemStatus.updates.value.text ?? ""
    readonly property string _class: SystemStatus.updates.value.class ?? "green"
    readonly property var    _packages: SystemStatus.updates.value.packages ?? []

    readonly property bool _alert: _class === "red" || _class === "yellow"

    readonly property color _pillColor:
        _alert ? theme.a(theme.accent, 0.12) : theme.a(theme.primary, 0.06)
    readonly property color _borderColor:
        _alert ? theme.a(theme.accent, 0.40) : theme.a(theme.primary, 0.14)
    readonly property color _textColor:
        _alert ? theme.accent : theme.a(theme.primary, 0.90)

    Rectangle {
        anchors { fill: parent; topMargin: 4; bottomMargin: 4 }
        visible:      parent.visible
        radius:       8
        color:        _pillColor
        border.color: _borderColor
        border.width: 1

        Behavior on color        { ColorAnimation { duration: 300 } }
        Behavior on border.color { ColorAnimation { duration: 300 } }
    }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: 7

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text:           Icons.updates
            font.family:    "FiraCode Nerd Font Mono"
            font.pixelSize: Icons.updatesSize
            color:          _textColor

            Behavior on color { ColorAnimation { duration: 300 } }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text:           root._count
            font.family:    "Fira Sans"
            font.pixelSize: 13
            font.weight:    Font.DemiBold
            color:          _textColor

            Behavior on color { ColorAnimation { duration: 300 } }
        }
    }

    MouseArea {
        anchors.fill:    parent
        cursorShape:     Qt.PointingHandCursor
        hoverEnabled:    true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: function(mouse) {
            if (mouse.button === Qt.RightButton) SystemStatus.updates.refresh()
            else SystemStatus.installer.running = true
        }
        onEntered: tip.show()
        onExited:  tip.hide()
        onWheel: function(wheel) {
            const delta = wheel.pixelDelta.y || wheel.angleDelta.y / 120 * 3 * packages.rowHeight
            const bottom = packages.originY + packages.contentHeight - packages.height
            packages.contentY = Math.max(packages.originY, Math.min(bottom, packages.contentY - delta))
        }
    }

    TooltipContainer {
        id:         tip
        theme:      root.theme
        targetItem: root
        onVisibleChanged: if (!visible) packages.positionViewAtBeginning()

        Column {
            spacing: 2

            Text {
                id: packageHeader
                text:           packages.count + " pending update" + (packages.count === 1 ? "" : "s")
                color:          root._textColor
                font.family:    "Fira Sans"
                font.pixelSize: 12
                font.weight:    Font.DemiBold
                bottomPadding:  4
            }

            FontMetrics {
                id: metrics
                font.family:    "FiraCode Nerd Font Mono"
                font.pixelSize: 12
            }

            ListView {
                id: packages
                readonly property int rowHeight: Math.ceil(metrics.height) + 2
                // Size for the widest name, including rows outside the viewport.
                readonly property int nameWidth: Math.ceil(root._packages.reduce(
                    (width, name) => Math.max(width, metrics.advanceWidth(name)), 0))

                width:  Math.max(packageHeader.implicitWidth, nameWidth + (scrollBar.visible ? scrollBar.width + 6 : 0))
                height: Math.min(count, 20) * rowHeight
                model:  root._packages
                clip:   true
                boundsBehavior: Flickable.StopAtBounds

                delegate: Text {
                    required property string modelData
                    height: packages.rowHeight
                    text:   modelData
                    font:   metrics.font
                    color:  root.theme.a(root.theme.primary, 0.85)
                }

                ScrollBar.vertical: ScrollBar {
                    id: scrollBar
                    policy: packages.contentHeight > packages.height ? ScrollBar.AlwaysOn : ScrollBar.AlwaysOff
                    palette.mid: root.theme.a(root.theme.primary, 0.55)
                    palette.dark: root.theme.primary
                }
            }
        }
    }
}
