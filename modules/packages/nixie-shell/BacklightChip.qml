// BacklightChip.qml — intel_backlight chip; wheel steps brightness (needs write perms)
import Quickshell
import Quickshell.Io
import QtQuick
import "."

SysChip {
    id: root

    readonly property string dev: "intel_backlight"
    property int brightness: 0
    property int maxBrightness: 1

    Process {
        id: probe

        command: ["sh", "-c", "cat /sys/class/backlight/" + root.dev + "/brightness; echo ---; cat /sys/class/backlight/" + root.dev + "/max_brightness"]
        stdout: StdioCollector {
            onStreamFinished: {
                const [cur, max] = String(this.text).split("---");
                root.brightness = parseInt(String(cur).trim()) || 0;
                root.maxBrightness = parseInt(String(max).trim()) || 1;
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

        interval: 400
        onTriggered: probe.running = true
    }

    Timer {
        interval: 5000
        repeat: true
        running: true
        onTriggered: probe.running = true
    }

    Component.onCompleted: probe.running = true

    onWheel: up => {
        const step = Math.round(maxBrightness * 0.05);
        const target = brightness + (up ? step : -step);
        action.command = ["sh", "-c",
            "echo " + target + " > /sys/class/backlight/" + root.dev + "/brightness"];
    }

    iconText: {
        const pct = brightness / maxBrightness;
        const scale = [0xF06E9, 0xF1A4E, 0xF1A4F, 0xF1A50, 0xF1A51, 0xF1A52, 0xF1A53, 0xF1A53, 0xF1A54, 0xF1A55, 0xF1A56, 0xF06E8];
        const idx = Math.min(scale.length - 1, Math.floor(pct * scale.length));
        return Theme.nf(scale[idx]);
    }
    valueText: Math.round(brightness / maxBrightness * 100) + "%"
}
