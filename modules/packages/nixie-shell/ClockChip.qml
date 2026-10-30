// ClockChip.qml — clock chip; click opens a Win95 calendar popup
import Quickshell
import QtQuick
import "."

Item {
    id: root

    property string timeText: ""
    property var barWindow
    readonly property bool popupOpen: glyphPopup.visible

    width: label.implicitWidth + 12
    height: 24

    Win95Frame {
        anchors.fill: parent
        raised: false
        face: Theme.base01
    }

    Text {
        id: label

        anchors.centerIn: parent
        color: Theme.base04
        text: root.timeText
        font.pointSize: Theme.statusBarFontSize
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            if (glyphPopup.visible)
                glyphPopup.visible = false;
            else {
                cal.monthOffset = 0;
                const pos = root.QsWindow.window.mapFromItem(root, 0, 0);
                glyphPopup.anchor.rect.x = pos.x + root.width - glyphPopup.width;
                glyphPopup.anchor.rect.y = root.QsWindow.window.height + 4;
                glyphPopup.visible = true;
            }
        }
    }

    PopupWindow {
        id: glyphPopup

        anchor.window: root.barWindow
        implicitWidth: box.implicitWidth + 16
        implicitHeight: box.implicitHeight + 16
        visible: false
        color: Theme.base01

        Column {
            id: box

            anchors {
                left: parent.left
                top: parent.top
                leftMargin: 8
                topMargin: 8
            }
            spacing: 8

            Row {
                spacing: 10

                Text {
                    text: "‹"
                    color: Theme.base05
                    font.pointSize: Theme.statusBarFontSize

                    MouseArea {
                        anchors.fill: parent
                        onClicked: cal.monthOffset -= 1
                    }
                }

                Text {
                    width: 170
                    horizontalAlignment: Text.AlignHCenter
                    color: Theme.base06
                    text: Qt.formatDate(cal.viewDate, "MMMM yyyy")
                    font.pointSize: Theme.statusBarFontSize
                }

                Text {
                    text: "›"
                    color: Theme.base05
                    font.pointSize: Theme.statusBarFontSize

                    MouseArea {
                        anchors.fill: parent
                        onClicked: cal.monthOffset += 1
                    }
                }
            }

            Grid {
                id: cal

                property int monthOffset: 0

                readonly property date viewDate: {
                    const now = new Date();
                    return new Date(now.getFullYear(), now.getMonth() + monthOffset, 1);
                }
                readonly property int daysInMonth: new Date(viewDate.getFullYear(), viewDate.getMonth() + 1, 0).getDate()
                readonly property int firstWeekday: (new Date(viewDate.getFullYear(), viewDate.getMonth(), 1).getDay() + 6) % 7
                readonly property date today: new Date()

                columns: 7
                spacing: 4

                Repeater {
                    model: ["lun", "mar", "mié", "jue", "vie", "sáb", "dom"]

                    Text {
                        width: 30
                        horizontalAlignment: Text.AlignHCenter
                        color: Theme.base0E
                        text: modelData
                        font.pointSize: Theme.statusBarFontSize - 1
                    }
                }

                Repeater {
                    model: cal.daysInMonth + cal.firstWeekday

                    Text {
                        required property int index

                        property int day: index + 1 - cal.firstWeekday

                        width: 30
                        height: 24
                        text: day > 0 ? day : ""
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        color: Theme.base05
                        font.pointSize: Theme.statusBarFontSize

                        Rectangle {
                            anchors.fill: parent
                            color: "transparent"
                            border.color: isToday ? Theme.base0D : "transparent"
                            border.width: 2
                            z: -1

                            property bool isToday: cal.monthOffset === 0
                                && day === cal.today.getDate()
                        }
                    }
                }
            }
        }
    }
}
