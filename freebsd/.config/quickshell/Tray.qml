pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets

// A drawer pill that shows the system tray when clicked.
Pill {
    id: root

    property bool expanded: false

    visible: SystemTray.items.values.length > 0
    icon: expanded ? "\u{f054}" : "\u{f053}"
    interactive: true

    onClicked: expanded = !expanded

    Repeater {
        model: root.expanded ? SystemTray.items : null

        IconImage {
            id: trayIcon

            required property SystemTrayItem modelData

            implicitSize: Theme.iconSize + 1
            source: modelData.icon

            QsMenuAnchor {
                id: menu

                anchor.item: trayIcon
                anchor.edges: Edges.Bottom
                anchor.gravity: Edges.Bottom
                anchor.rect.width: trayIcon.width
                anchor.rect.height: trayIcon.height + Theme.pillHeight / 2
                menu: trayIcon.modelData.menu
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                cursorShape: Qt.PointingHandCursor

                onClicked: event => {
                    const item = trayIcon.modelData;
                    if (event.button === Qt.MiddleButton)
                        item.secondaryActivate();
                    else if (event.button === Qt.RightButton || item.onlyMenu)
                        item.hasMenu && menu.open();
                    else
                        item.activate();
                }
                onWheel: event => trayIcon.modelData.scroll(event.angleDelta.y, false)
            }
        }
    }
}
