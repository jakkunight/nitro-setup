// Win95Frame.qml — raised (default) or sunken Win95-style 1px border chrome
import QtQuick

Rectangle {
    id: root

    // true = raised (panels, buttons); false = sunken (wells, status fields)
    property bool raised: true
    property color face: Theme.base02
    property color highlight: Theme.base03
    property color shadow: Theme.base00
    property int borderWidth: 4

    color: face

    // outer bright border: top + left
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        width: parent.width
        height: root.borderWidth
        color: root.raised ? root.highlight : root.shadow
    }

    Rectangle {
        anchors.top: parent.top
        width: root.borderWidth
        height: parent.height
        color: root.raised ? root.highlight : root.shadow
    }

    // outer dark border: bottom + right
    Rectangle {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        width: parent.width
        height: root.borderWidth
        color: root.raised ? root.shadow : root.highlight
    }

    Rectangle {
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        width: root.borderWidth
        height: parent.height
        color: root.raised ? root.shadow : root.highlight
    }
}
