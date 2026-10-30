// Bar.qml — top Win95 bar on every monitor
import Quickshell
import QtQuick

Scope {
    id: root

    property string time

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: bar

            required property var modelData
            screen: modelData

            anchors {
                top: true
                left: true
                right: true
            }

            implicitHeight: Theme.statusBarHeight

            Win95Frame {
                anchors.fill: parent
                face: Theme.base01
                z: -1
            }

            Item {
                id: leftGroup

                anchors {
                    left: parent.left
                    leftMargin: 6
                    verticalCenter: parent.verticalCenter
                }
                width: leftRow.implicitWidth
                height: parent.height

                Row {
                    id: leftRow

                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    WorkspaceSwitcher {}
                }
            }

            Item {
                id: centerGroup

                anchors {
                    horizontalCenter: parent.horizontalCenter
                    verticalCenter: parent.verticalCenter
                }
                width: centerRow.implicitWidth
                height: parent.height

                Row {
                    id: centerRow

                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8
                }
            }

            Item {
                id: rightGroup

                anchors {
                    right: parent.right
                    rightMargin: 6
                    verticalCenter: parent.verticalCenter
                }
                width: rightRow.implicitWidth
                height: parent.height

                Row {
                    id: rightRow

                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    NetworkIndicator {}

                    ResourceIndicators {
                        id: resources
                    }

                    VolumeChip {
                        id: volumeChip
                    }

                    BacklightChip {
                        id: backlightChip
                    }

                    BatteryChip {
                        id: batteryChip
                    }

                    Tray {
                        id: tray
                        barWindow: bar
                    }

                    ClockChip {
                        id: chipClock
                        barWindow: bar
                        timeText: root.time
                    }
                }
            }
        }
    }

    SystemClock {
        id: sysClock
        precision: SystemClock.Seconds
        onDateChanged: root.time = Qt.formatDateTime(
             sysClock.date, "󰃰 dddd, dd-MM-yyyy hh:mm")
    }

    Component.onCompleted: root.time = Qt.formatDateTime(
         sysClock.date, "󰃰 dddd, dd-MM-yyyy hh:mm")
}
