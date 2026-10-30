// WorkspaceSwitcher.qml — Win95 workspace buttons
import Quickshell.Hyprland
import QtQuick
import "."

Row {
    id: root

    height: parent.height
    spacing: 4
            anchors {
                verticalCenter: parent.verticalCenter
                left: parent.left
                leftMargin: 6
            }

    Repeater {
        model: Hyprland.workspaces

        Item {
            id: ws

            required property var modelData

            implicitWidth: height
            implicitHeight: parent.height - 12
            width: implicitWidth
            height: implicitHeight

            anchors.verticalCenter: parent.verticalCenter

            Win95Frame {
                anchors.fill: parent
                raised: Hyprland.focusedWorkspace !== ws.modelData
                face: Hyprland.focusedWorkspace === ws.modelData
                      ? Theme.base0D : Theme.base02
            }

            Text {
                id: label

                anchors.centerIn: parent
                color: Hyprland.focusedWorkspace === ws.modelData
                       ? Theme.base00 : Theme.base05
                text: ws.modelData.name || String(ws.modelData.id)
                font.pointSize: Theme.statusBarFontSize
            }

            MouseArea {
                anchors.fill: parent
                onClicked: Hyprland.dispatch(
                    "hl.dsp.focus({workspace = " + ws.modelData.id + "})")
            }
        }
    }
}
