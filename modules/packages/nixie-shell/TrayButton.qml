// TrayButton.qml — one clickable tray icon
import Quickshell
import QtQuick
import "."

Item {
    id: root

    required property var modelData

    width: 22
    height: 22

    Image {
        anchors.fill: parent
        anchors.margins: 2
        source: root.modelData.icon
        fillMode: Image.PreserveAspectFit
        sourceSize.width: root.width
        sourceSize.height: root.height
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.LeftButton) {
                root.modelData.activate()
            } else {
                let win = root.QsWindow.window
                let pos = win.mapFromItem(root, mouse.x, mouse.y)
                menuAnchor.anchor.rect.x = pos.x
                menuAnchor.anchor.rect.y = pos.y
                menuAnchor.open()
            }
        }
    }

    QsMenuAnchor {
        id: menuAnchor

        menu: root.modelData.menu
        anchor.window: root.QsWindow.window
    }
}
