// SysChip.qml — reusable Win95 sunken chip: icon + value, optional click/wheel actions
import QtQuick
import "."

Item {
    id: root

    property string iconText: ""
    property string valueText: ""
    property color chipColor: Theme.base04
    signal activated()
    signal wheel(bool up)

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
        color: root.chipColor
        text: [root.iconText, root.valueText].filter(x => x.length > 0).join(" ")
        font.pointSize: Theme.statusBarFontSize
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        onWheel: wheel => root.wheel(wheel.angleDelta.y > 0)
        onClicked: root.activated()
    }
}
