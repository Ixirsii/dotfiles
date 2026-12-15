pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// A rounded bar item with an icon, an optional label, and an optional tooltip.
// Child items are placed after the label.
Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property string tooltip: ""
    property bool active: false
    property bool interactive: false
    property color iconColor: active ? Theme.base : Theme.text
    property color labelColor: active ? Theme.base : Theme.text
    readonly property bool hovered: mouse.containsMouse

    default property alias content: extra.data

    signal clicked(int button)
    signal scrolled(int delta)

    implicitHeight: Theme.pillHeight
    implicitWidth: Math.max(Theme.pillHeight, row.implicitWidth)
    radius: Theme.pillRadius
    color: active ? Theme.accent : interactive && hovered ? Theme.surface1 : Theme.surface0

    Behavior on color {
        ColorAnimation {
            duration: 150
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        hoverEnabled: true

        onClicked: event => root.clicked(event.button)
        onWheel: event => root.scrolled(event.angleDelta.y)
    }

    Row {
        id: row

        anchors.centerIn: parent
        leftPadding: Theme.pillPadding
        rightPadding: Theme.pillPadding
        spacing: Theme.pillPadding

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.icon !== ""
            text: root.icon
            color: root.iconColor
            font.family: Theme.font
            font.pixelSize: Theme.iconSize

            Behavior on color {
                ColorAnimation {
                    duration: 150
                }
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.label !== ""
            text: root.label
            color: root.labelColor
            font.family: Theme.font
            font.pixelSize: Theme.labelSize
            font.weight: Font.DemiBold
        }

        Row {
            id: extra

            anchors.verticalCenter: parent.verticalCenter
            visible: children.length > 0
            spacing: Theme.pillPadding
        }
    }

    Timer {
        id: tooltipDelay

        interval: 500
        running: root.tooltip !== "" && root.hovered
    }

    LazyLoader {
        active: root.tooltip !== "" && root.hovered && !tooltipDelay.running

        PopupWindow {
            anchor.item: root
            anchor.edges: Edges.Bottom
            anchor.gravity: Edges.Bottom
            anchor.rect.width: root.width
            anchor.rect.height: root.height + Theme.pillSpacing
            implicitWidth: tooltipText.implicitWidth + 2 * Theme.pillPadding
            implicitHeight: tooltipText.implicitHeight + Theme.pillPadding
            color: "transparent"
            visible: true

            Rectangle {
                anchors.fill: parent
                radius: Theme.pillRadius
                color: Theme.surface0

                Text {
                    id: tooltipText

                    anchors.centerIn: parent
                    text: root.tooltip
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: Theme.labelSize
                }
            }
        }
    }
}
