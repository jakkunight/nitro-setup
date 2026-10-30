// VolumeChip.qml — wpctl volume chip; click toggles mute, wheel steps 5%
import Quickshell
import Quickshell.Io
import QtQuick
import "."

SysChip {
    id: root

    property real volume: 0
    property bool muted: false

    Process {
        id: probe

        command: ["sh", "-c", "wpctl get-volume @DEFAULT_AUDIO_SINK@"]
        stdout: StdioCollector {
            onStreamFinished: {
                const m = String(this.text).match(/Volume:\s*([\d.]+)/);
                if (m)
                    root.volume = parseFloat(m[1]);
                root.muted = /MUTED/.test(String(this.text));
            }
        }
    }

    Process {
        id: action

        command: []
        stdout: StdioCollector {
            onStreamFinished: deferred.start()
        }
    }

    Timer {
        id: deferred

        interval: 300
        onTriggered: probe.running = true
    }

    Timer {
        interval: 3000
        repeat: true
        running: true
        onTriggered: probe.running = true
    }

    Component.onCompleted: probe.running = true

    onActivated: action.command = ["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]
    onWheel: up => action.command = [
        "wpctl",
        "set-volume",
        "-l",
        "1.5",
        "@DEFAULT_AUDIO_SINK@",
        up ? "5%+" : "5%-"
    ]

    iconText: muted ? Theme.nf(0xF31E3)
           : volume > 0.66 ? Theme.nf(0xF028)
           : volume > 0.33 ? Theme.nf(0xF027)
           : Theme.nf(0xF026)
    valueText: Math.round(volume * 100) + "%"
    chipColor: muted ? Theme.base08 : Theme.base04
}
