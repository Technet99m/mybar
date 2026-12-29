// IpSection.qml — Titled list of interface names and addresses in NetworkWidget's dropdown.

import QtQuick

Column {
    id: root
    required property var    theme
    required property string title
    required property var    entries   // [{ name, address, routes }], in CIDR notation
    required property color  color

    spacing: 4

    Text {
        text:           root.title
        font.family:    "Fira Sans"
        font.pixelSize: 11
        font.weight:    Font.DemiBold
        color:          theme.a(theme.primary, 0.55)
    }

    Text {
        visible:        root.entries.length === 0
        text:           "No address"
        font.family:    "Fira Sans"
        font.pixelSize: 12
        color:          theme.a(theme.primary, 0.40)
    }

    Repeater {
        model: root.entries

        Column {
            id: row
            required property var modelData

            width: root.width

            Item {
                width:  parent.width
                height: 18

                Text {
                    anchors {
                        left: parent.left
                        right: address.left; rightMargin: 12
                        verticalCenter: parent.verticalCenter
                    }
                    text:           row.modelData.name
                    textFormat:     Text.PlainText
                    elide:          Text.ElideRight
                    font.family:    "Fira Sans"
                    font.pixelSize: 12
                    color:          theme.a(theme.primary, 0.70)
                }

                Text {
                    id: address
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    text:           row.modelData.address
                    font.family:    "Fira Sans"
                    font.pixelSize: 12
                    font.weight:    Font.DemiBold
                    color:          root.color
                }
            }

            // Networks routed through the interface
            Text {
                visible:             row.modelData.routes.length > 0
                width:               parent.width
                text:                "→ " + row.modelData.routes.join(", ")
                horizontalAlignment: Text.AlignRight
                wrapMode:            Text.WordWrap
                maximumLineCount:    3
                elide:               Text.ElideRight
                font.family:         "Fira Sans"
                font.pixelSize:      11
                color:               theme.a(theme.primary, 0.45)
            }
        }
    }
}
