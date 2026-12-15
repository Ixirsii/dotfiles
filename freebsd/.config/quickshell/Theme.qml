pragma Singleton

import QtQuick
import Quickshell

// Catppuccin Mocha palette and bar metrics, matching the Sketchybar pills.
Singleton {
    readonly property color base: "#1e1e2e"
    readonly property color surface0: "#313244"
    readonly property color surface1: "#45475a"
    readonly property color overlay0: "#6c7086"
    readonly property color text: "#cdd6f4"
    readonly property color accent: "#ff7099"
    readonly property color green: "#a6e3a1"
    readonly property color yellow: "#f9e2af"
    readonly property color red: "#f38ba8"

    readonly property string font: "SauceCodePro Nerd Font"
    readonly property int iconSize: 15
    readonly property int labelSize: 13

    readonly property int barHeight: 40
    readonly property int edgePadding: 12
    readonly property int pillHeight: 28
    readonly property int pillRadius: 8
    readonly property int pillPadding: 8
    readonly property int pillSpacing: 6
}
