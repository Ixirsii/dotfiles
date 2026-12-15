import QtQuick
import Quickshell
import Quickshell.Hyprland

PanelWindow {
    id: bar

    required property ShellScreen modelData

    function volumeIcon(): string {
        if (!Status.volumeAvailable || Status.muted || Status.volume === 0)
            return "\u{f075f}";
        if (Status.volume < 30)
            return "\u{f057f}";
        if (Status.volume < 70)
            return "\u{f0580}";
        return "\u{f057e}";
    }

    function networkTooltip(): string {
        const network = Status.network;
        if (network.type === "disconnected")
            return "Disconnected";
        const name = network.type === "wifi" && network.ssid ? network.ssid : network.interface;
        return `${name} (${network.address || "no address"})`;
    }

    // Fixed-width rate such as " 35.3 KB/s" so the pill does not change size.
    function formatRate(bytesPerSecond: real): string {
        const units = ["B/s", "KB/s", "MB/s", "GB/s"];
        let value = bytesPerSecond;
        let unit = 0;
        while (value >= 1000 && unit < units.length - 1) {
            value /= 1024;
            unit++;
        }
        const number = unit === 0 ? value.toFixed(0) : value.toFixed(1);
        return `${number.padStart(5)} ${units[unit].padEnd(4)}`;
    }

    function networkLabel(): string {
        const network = Status.network;
        if (network.type === "disconnected" || network.down === null || network.down === undefined)
            return "";
        return `⇣${bar.formatRate(network.down)}  ⇡${bar.formatRate(network.up)}`;
    }

    screen: modelData
    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight
    color: "transparent"

    Pill {
        anchors.left: parent.left
        anchors.leftMargin: Theme.edgePadding
        anchors.verticalCenter: parent.verticalCenter
        icon: "\u{f28f}"
        iconColor: Theme.text
        interactive: true
        onClicked: Quickshell.execDetached(["nwg-bar"])
    }

    Workspaces {
        anchors.centerIn: parent
        monitor: Hyprland.monitorFor(bar.screen)
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: Theme.edgePadding
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.pillSpacing

        Tray {}

        Pill {
            icon: {
                switch (Status.network.type) {
                case "ethernet":
                    return "\u{f0201}";
                case "wifi":
                    return "\u{f0928}";
                default:
                    return "\u{f092e}";
                }
            }
            label: bar.networkLabel()
            iconColor: Status.network.type === "disconnected" ? Theme.red : Theme.text
            tooltip: bar.networkTooltip()
        }

        Pill {
            icon: bar.volumeIcon()
            label: `${Status.muted ? 0 : Status.volume}%`
            interactive: true

            onClicked: button => {
                if (button === Qt.RightButton)
                    Status.toggleMute();
                else
                    Quickshell.execDetached(["pavucontrol"]);
            }
            onScrolled: delta => Status.setVolume(Status.volume + (delta > 0 ? 5 : -5))
        }

        Pill {
            icon: "\u{f2db}"
            label: `${Status.cpu}%`
        }

        Pill {
            readonly property var temperature: Status.temperature

            visible: temperature !== null
            icon: "\u{f2c9}"
            label: `${temperature}°C`
            iconColor: temperature >= 90 ? Theme.red : temperature >= 80 ? Theme.yellow : Theme.text
        }

        Pill {
            readonly property var ups: Status.ups

            icon: "\u{f06a5}"
            label: ups.charge === null || ups.charge === undefined ? "?" : `${ups.charge}%`
            iconColor: {
                switch (ups.state) {
                case "battery":
                    return Theme.yellow;
                case "low":
                case "unknown":
                    return Theme.red;
                default:
                    return Theme.text;
                }
            }
            tooltip: ups.state === "unknown" ? "UPS unavailable" : `Status: ${ups.status}\nRuntime: ${ups.runtime}`
        }

        Drives {}

        Clock {}
    }
}
