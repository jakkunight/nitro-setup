pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property int cpuPct: 0
    property real ramUsedBytes: 0
    property real ramTotalBytes: 0
    property int tempC: 0
    property int gpuPct: 0
    property int gpuTempC: 0
    property int diskUsedPct: 0
    property real diskUsedBytes: 0

    readonly property real ramUsedPct: ramTotalBytes > 0
        ? (ramUsedBytes / ramTotalBytes) * 100 : 0

    readonly property list<string> siUnits: ["B", "kB", "MB", "GB", "TB"]

    // SI units, auto-scaled, NNN.NN two decimals
    function fmtSI(bytes) {
        let u = 0;
        let v = bytes;
        while (v >= 1000 && u < siUnits.length - 1) {
            v /= 1000;
            u++;
        }
        return v.toFixed(2).padStart(6) + " " + siUnits[u];
    }

    function fmtNum(x) {
        return x.toFixed(2).padStart(6);
    }

    // CPU/RAM/temp sampled each second from /proc
    property real _prevIdle: 0
    property real _prevTotal: 0
    property bool _cpuFirst: true

    Process {
        id: procStats

        command: ["sh", "-c", "cat /proc/stat; echo ---; cat /proc/meminfo; echo ---; cat /sys/class/hwmon/hwmon6/temp1_input"]
        stdout: StdioCollector {
            onStreamFinished: {
                const [cpu, mem] = String(this.text).split("---");
                const cpuLine = cpu.trim().split("\n").find(l => l.startsWith("cpu "));
                if (cpuLine) {
                    const f = cpuLine.trim().split(/\s+/);
                    const idle = parseInt(f[4]) + parseInt(f[5]);
                    let total = 0;
                    for (let i = 1; i < f.length; i++)
                        total += parseInt(f[i]) || 0;
                    if (!root._cpuFirst) {
                        root.cpuPct = Math.round(100 * (1 - (idle - root._prevIdle) / Math.max(1, total - root._prevTotal)));
                    }
                    root._prevIdle = idle;
                    root._prevTotal = total;
                    root._cpuFirst = false;
                }
                const memAvail = mem.match(/^MemAvailable:\s+(\d+)/m);
                const memTotal = mem.match(/^MemTotal:\s+(\d+)/m);
                if (memAvail && memTotal) {
                    root.ramTotalBytes = memTotal[1] * 1024;
                    root.ramUsedBytes = (memTotal[1] - memAvail[1]) * 1024;
                }
                const t = parseInt(String(this.text).split("---")[2].trim());
                if (!isNaN(t))
                    root.tempC = Math.round(t / 1000);
            }
        }
    }

    // disk + GPU sampled every 5s
    Process {
        id: procSlow

        command: ["sh", "-c", "df --output=used,size --block-size=1 / | tail -1; echo ---; nvidia-smi --query-gpu=utilization.gpu,temperature.gpu --format=csv,noheader"]
        stdout: StdioCollector {
            onStreamFinished: {
                const [disk, gpu] = String(this.text).split("---");
                const stats = String(disk).trim().split(/\s+/);
                const used = parseInt(stats[0]);
                const total = parseInt(stats[1]);
                if (!isNaN(used) && total > 0) {
                    root.diskUsedBytes = used;
                    root.diskUsedPct = Math.round(used / total * 100);
                }
                const g = String(gpu).trim().split(",");
                root.gpuPct = parseInt(g[0]) || 0;
                root.gpuTempC = parseInt(g[1]) || 0;
            }
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: procStats.running = true
    }

    Timer {
        interval: 5000
        repeat: true
        running: true
        onTriggered: procSlow.running = true
    }

    Component.onCompleted: {
        procStats.running = true;
        procSlow.running = true;
    }
}
