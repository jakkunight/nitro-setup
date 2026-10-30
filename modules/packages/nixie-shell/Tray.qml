// Tray.qml — last 3 tray icons + dropdown popup with all of them
import Quickshell
import Quickshell.Services.SystemTray
import QtQuick
import "."

Item {
    id: root

    property var barWindow

    width: visibleRow.width + expandButton.width + 10
    height: parent.height


    Row {
        id: visibleRow

        height: 22
        spacing: 4
        anchors {
            verticalCenter: parent.verticalCenter
            right: parent.right
            rightMargin: expandButton.width + 6
        }

        Repeater {
            model: SystemTray.items.values.slice(-3)

            TrayButton { }
        }
    }

    Win95Frame {
        id: expandButton

        width: 22
        height: 22
        anchors {
            verticalCenter: parent.verticalCenter
            right: parent.right
        }

        Text {
            anchors.centerIn: parent
            color: Theme.base05
            text: glyphPopup.visible ? "▴" : "▾"
            font.pointSize: Theme.statusBarFontSize
        }

        MouseArea {
            anchors.fill: parent
            onClicked: glyphPopup.visible = !glyphPopup.visible
        }
    }

    PopupWindow {
        id: glyphPopup

        anchor.window: root.barWindow
        anchor.rect.x: root.barWindow.width - width - 6
        anchor.rect.y: root.barWindow.height + 4

        implicitWidth: Math.min(Math.max(grid.implicitWidth + 24, 120), 400)
        implicitHeight: Math.min(Math.max(grid.implicitHeight + 24, 60), 400)
        visible: false
        color: Theme.base01

        Win95Frame {
            anchors.fill: parent
            face: Theme.base01
        }

        Grid {
            id: grid

            anchors {
                left: parent.left
                top: parent.top
                leftMargin: 12
                topMargin: 12
            }
            columns: 4
            spacing: 10

            Repeater {
                model: SystemTray.items.values

                TrayButton { }
            }
        }
    }
}
