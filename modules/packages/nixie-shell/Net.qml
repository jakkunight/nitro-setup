pragma Singleton

import Quickshell.Io
import Quickshell
import QtQuick

Singleton {
    id: root

    // byte deltas computed each second from /proc/net/dev (loopback excluded)
    readonly property real downBytes: Math.max(0, _rx - _prevRx)
    readonly property real upBytes: Math.max(0, _tx - _prevTx)

    property real _prevRx: 0
    property real _rx: 0
    property real _prevTx: 0
    property real _tx: 0
    property bool _first: true

    function fmtSpeed(bytes) {
        return Stats.fmtSI(bytes);
    }

    readonly property string downText: _first ? "" : fmtSpeed(downBytes)
    readonly property string upText: _first ? "" : fmtSpeed(upBytes)

    Process {
        id: netProc

        command: ["cat", "/proc/net/dev"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = String(this.text).split("\n");
                let rx = 0;
                let tx = 0;
                for (const line of lines) {
                    const parts = line.trim().split(/\s+/);
                    if (parts.length < 10)
                        continue;
                    if (parts[0] === "lo:")
                        continue;
                    rx += parseInt(parts[1]) || 0;
                    tx += parseInt(parts[9]) || 0;
                }
                root._prevRx = root._rx;
                root._prevTx = root._tx;
                root._rx = rx;
                root._tx = tx;
                root._first = false;
            }
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: netProc.running = true
    }

    Component.onCompleted: netProc.running = true
}
