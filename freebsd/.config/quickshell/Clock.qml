pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Hyprland

// Date and time pill. Click to show a month calendar; scroll in the calendar
// to change months.
Pill {
    id: root

    icon: "\u{f0954}"
    label: Qt.formatDateTime(clock.date, "ddd dd MMM HH:mm")
    interactive: true

    onClicked: calendar.visible = !calendar.visible

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    PopupWindow {
        id: calendar

        property date shown: clock.date

        anchor.item: root
        anchor.edges: Edges.Bottom
        anchor.gravity: Edges.Bottom
        anchor.rect.width: root.width
        anchor.rect.height: root.height + Theme.pillSpacing
        implicitWidth: content.implicitWidth + 2 * Theme.pillPadding * 2
        implicitHeight: content.implicitHeight + 2 * Theme.pillPadding * 2
        color: "transparent"
        visible: false

        onVisibleChanged: {
            if (visible)
                shown = clock.date;
        }

        HyprlandFocusGrab {
            active: calendar.visible
            windows: [calendar]

            onCleared: calendar.visible = false
        }

        Rectangle {
            anchors.fill: parent
            radius: Theme.pillRadius
            color: Theme.surface0

            WheelHandler {
                onWheel: event => {
                    const step = event.angleDelta.y > 0 ? -1 : 1;
                    const shown = calendar.shown;
                    calendar.shown = new Date(shown.getFullYear(), shown.getMonth() + step, 1);
                }
            }

            Column {
                id: content

                anchors.centerIn: parent
                spacing: Theme.pillPadding

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Qt.formatDate(calendar.shown, "MMMM yyyy")
                    color: Theme.accent
                    font.family: Theme.font
                    font.pixelSize: Theme.labelSize
                    font.weight: Font.Bold
                }

                DayOfWeekRow {
                    width: grid.width

                    delegate: Text {
                        required property string shortName

                        text: shortName.slice(0, 2)
                        horizontalAlignment: Text.AlignHCenter
                        color: Theme.overlay0
                        font.family: Theme.font
                        font.pixelSize: Theme.labelSize
                    }
                }

                MonthGrid {
                    id: grid

                    month: calendar.shown.getMonth()
                    year: calendar.shown.getFullYear()
                    spacing: 2

                    delegate: Rectangle {
                        required property var model

                        readonly property bool today: model.today

                        implicitWidth: 28
                        implicitHeight: 24
                        radius: 6
                        color: today ? Theme.accent : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: parent.model.day
                            color: parent.today ? Theme.base : parent.model.month === grid.month ? Theme.text : Theme.overlay0
                            font.family: Theme.font
                            font.pixelSize: Theme.labelSize
                            font.weight: parent.today ? Font.Bold : Font.Normal
                        }
                    }
                }
            }
        }
    }
}
