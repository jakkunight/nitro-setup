// BatteryChip.qml — battery capacity chip (ICON NNN U%), semaphore colored
import Quickshell
import Quickshell.Io
import QtQuick
import "."

SysChip {
    id: root

    property int capacity: 0
    property string status: ""

    Process {
        id: proc

        command: ["sh", "-c", "cat /sys/class/power_supply/BAT1/capacity; echo ---; cat /sys/class/power_supply/BAT1/status"]
        stdout: StdioCollector {
            onStreamFinished: {
                const [cap, st] = String(this.text).split("---");
                root.capacity = parseInt(String(cap).trim()) || 0;
                root.status = String(st).trim();
            }
        }
    }

    Timer {
        interval: 30000
        repeat: true
        running: true
        onTriggered: proc.running = true
    }

    Component.onCompleted: proc.running = true

    iconText: {
        if (status === "Full" || capacity > 85)
            return Theme.nf(0xF12A3);
        if (capacity > 50)
            return Theme.nf(0xF12A2);
        if (capacity > 25)
            return Theme.nf(0xF12A1);
        return Theme.nf(0xF008E);
    }
    valueText: capacity + "%"
    chipColor: capacity <= 15 ? Theme.base08
             : capacity <= 50 ? Theme.base0A
             : Theme.base0B
}
