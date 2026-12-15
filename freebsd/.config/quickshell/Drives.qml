pragma ComponentBehavior: Bound

import QtQuick

// SMART health with one dot per drive, colored by that drive's status. Hover
// for per-drive details in the same order as the dots.
Pill {
    id: root

    function statusColor(status: string): color {
        switch (status) {
        case "ok":
            return Theme.text;
        case "warning":
            return Theme.yellow;
        case "failed":
            return Theme.red;
        default:
            return Theme.overlay0;
        }
    }

    function details(): string {
        const drives = Status.drives;
        const nameWidth = Math.max(...drives.map(d => d.name.length));
        const modelWidth = Math.max(...drives.map(d => d.model.length));
        return drives.map(d => {
            const temperature = d.temperature === null ? "  --" : `${String(d.temperature).padStart(3)}°C`;
            const summary = d.reasons.length > 0 ? d.reasons.join(", ") : "OK";
            return `${d.name.padEnd(nameWidth)}  ${d.model.padEnd(modelWidth)}  ${temperature}  ${summary}`;
        }).join("\n");
    }

    visible: Status.drives.length > 0
    icon: "\u{f02ca}"
    tooltip: details()

    Row {
        spacing: 3

        Repeater {
            model: Status.drives

            Text {
                required property var modelData

                text: "\u{25cf}"
                color: root.statusColor(modelData.status)
                font.family: Theme.font
                font.pixelSize: Theme.labelSize
            }
        }
    }
}
