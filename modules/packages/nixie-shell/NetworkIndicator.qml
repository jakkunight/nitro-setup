// NetworkIndicator.qml — SSID + live down/up speed chip, styled like the stats chips
import Quickshell.Networking
import QtQuick
import "."

Item {
    id: root

    readonly property bool isEthernet: {
        const dev = Networking.devices.values.find(
            d => d.type === DeviceType.Wired && d.hasLink);
        return dev !== undefined;
    }

    readonly property string netName: {
        const wifi = Networking.devices.values.find(
            d => d.type === DeviceType.Wifi);
        const networks = wifi ? wifi.networks.values : [];
        const conn = networks.find(n => n.connected);
        return conn ? conn.name : (isEthernet ? "Ethernet" : "Disconnected");
    }

    width: text.implicitWidth + 12
    height: 24

    Win95Frame {
        anchors.fill: parent
        raised: false
        face: Theme.base01
    }

    Text {
        id: text

        anchors.centerIn: parent
        color: root.netName === "Disconnected" ? Theme.base08 : Theme.base04
        text: root.netName === "Disconnected"
              ? "󰌙 Down"
              : "󰤨 " + root.netName + " ↓" + Net.downText + " ↑" + Net.upText
        font.pointSize: Theme.statusBarFontSize
    }
}
