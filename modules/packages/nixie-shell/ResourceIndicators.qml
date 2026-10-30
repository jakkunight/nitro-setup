// ResourceIndicators.qml — Win95-sunken stats cluster: CPU/RAM/GPU/TEMP/DISK
import QtQuick
import "."

Row {
    id: root

    height: 24
    spacing: 6

    function fmt(x) {
        if (x === undefined) return "      0.00";
        return x.toFixed(2).padStart(6);
    }

    function colorFor(key) {
        const rgb = {
            cpu: Stats.cpuPct,
            gpu: Stats.gpuPct,
            ram: Stats.ramUsedPct,
            temp: Stats.tempC,
            disk: Stats.diskUsedPct
        }[key];
        const [low, high] = {
            cpu: [60, 85],
            gpu: [60, 85],
            ram: [75, 90],
            temp: [55, 75],
            disk: [80, 90]
        }[key];
        if (rgb >= high)
            return Theme.base08;
        if (rgb >= low)
            return Theme.base0A;
        return Theme.base0B;
    }

    Repeater {
        model: [
            {
                key: "cpu",
                icon: "",
                value: fmt(Stats.cpuPct),
                unit: "%"
            },
            {
                key: "ram",
                icon: "",
                value: Stats.fmtSI(Stats.ramUsedBytes),
                unit: ""
            },
            {
                key: "gpu",
                icon: "󰂮",
                value: fmt(Stats.gpuPct),
                unit: "%"
            },
            {
                key: "temp",
                icon: "󰔌",
                value: fmt(Stats.tempC),
                unit: "°C"
            },
            {
                key: "disk",
                icon: "",
                value: Stats.fmtSI(Stats.diskUsedBytes),
                unit: ""
            }
        ]

        delegate: Item {
            id: chip

            required property var modelData

            width: chipText.implicitWidth + 12
            height: root.height

            Win95Frame {
                anchors.fill: parent
                raised: false
                face: Theme.base01
            }

            Text {
                id: chipText

                anchors.centerIn: parent
                color: root.colorFor(chip.modelData.key)
                text: [chip.modelData.icon, chip.modelData.value, chip.modelData.unit].filter(x => x.length > 0).join(" ")
                font.pointSize: Theme.statusBarFontSize
            }
        }
    }
}
