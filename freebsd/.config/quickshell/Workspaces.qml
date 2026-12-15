pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Hyprland

// Persistent pills for workspaces 1-9. The workspace shown on this bar's
// monitor uses the accent color.
Row {
    id: root

    required property HyprlandMonitor monitor

    readonly property list<string> icons: ["\u{f018d}", "\u{f059f}", "\u{f0169}", "\u{f425}", "\u{ea7a}", "\u{f03d8}", "\u{f0411}", "\u{f0b79}", "\u{f01ee}"]

    spacing: Theme.pillSpacing

    Repeater {
        model: root.icons.length

        Pill {
            required property int index

            readonly property int workspaceId: index + 1
            readonly property HyprlandWorkspace workspace: Hyprland.workspaces.values.find(w => w.id === workspaceId) ?? null

            icon: root.icons[index]
            active: root.monitor?.activeWorkspace?.id === workspaceId
            iconColor: active ? Theme.base : workspace ? Theme.text : Theme.overlay0
            interactive: true

            onClicked: {
                if (workspace)
                    workspace.activate();
                else if (Hyprland.usingLua)
                    Hyprland.dispatch(`hl.dsp.focus({ workspace = "${workspaceId}" })`);
                else
                    Hyprland.dispatch(`workspace ${workspaceId}`);
            }
        }
    }
}
