pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// System status read from the scripts in ~/.local/bin.
Singleton {
    id: root

    readonly property string binDir: Quickshell.env("HOME") + "/.local/bin"

    property int cpu: 0
    property var temperature: null
    property var network: ({
            type: "disconnected"
        })
    property var ups: ({
            state: "unknown"
        })

    property list<var> drives: []

    property bool volumeAvailable: false
    property int volume: 0
    property bool muted: false

    function setVolume(value: int): void {
        const clamped = Math.max(0, Math.min(100, value));
        root.volume = clamped;
        Quickshell.execDetached(["pactl", "set-sink-volume", "@DEFAULT_SINK@", `${clamped}%`]);
    }

    function toggleMute(): void {
        Quickshell.execDetached(["pactl", "set-sink-mute", "@DEFAULT_SINK@", "toggle"]);
    }

    function parse(line: string): var {
        try {
            return JSON.parse(line);
        } catch (error) {
            console.warn(`Status: could not parse "${line}": ${error}`);
            return null;
        }
    }

    Process {
        id: statusProcess

        command: [root.binDir + "/bar-status"]
        running: true

        stdout: SplitParser {
            onRead: line => {
                const data = root.parse(line);
                if (!data)
                    return;
                root.cpu = data.cpu;
                root.temperature = data.temperature;
                root.network = data.network;
                root.ups = data.ups;
            }
        }

        onExited: statusRestart.start()
    }

    Timer {
        id: statusRestart

        interval: 5000
        onTriggered: statusProcess.running = true
    }

    Process {
        id: smartProcess

        command: [root.binDir + "/bar-smart"]
        running: true

        stdout: SplitParser {
            onRead: line => {
                const data = root.parse(line);
                if (data)
                    root.drives = data.drives;
            }
        }

        onExited: smartRestart.start()
    }

    Timer {
        id: smartRestart

        interval: 60000
        onTriggered: smartProcess.running = true
    }

    Process {
        id: volumeProcess

        command: [root.binDir + "/bar-volume"]
        running: true

        stdout: SplitParser {
            onRead: line => {
                const data = root.parse(line);
                if (!data)
                    return;
                root.volumeAvailable = data.available;
                root.volume = data.volume;
                root.muted = data.muted;
            }
        }

        onExited: volumeRestart.start()
    }

    Timer {
        id: volumeRestart

        interval: 5000
        onTriggered: volumeProcess.running = true
    }
}
