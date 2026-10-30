pragma Singleton

import Quickshell.Io
import Quickshell
import QtQuick

Singleton {
    id: root

    // Stylix fonts.sizes.applications default (12pt) — desktop size (10pt) was unreadable
    readonly property int statusBarFontSize: 12

    // Stylix fonts.sizes.desktop default (status bars / window titles), in points
    readonly property int desktopFontSize: 10

    // points -> pixels per Stylix's CSS 3pt : 4px rule, scaled per monitor
    readonly property real fontPixelSize: Math.ceil(
        statusBarFontSize * 4 / 3 * (Quickshell.screens.values?.[0]?.devicePixelRatio ?? 1))

    // status bar height = font + 4px chrome border + 10px padding, top and bottom
    readonly property int statusBarHeight: fontPixelSize + 2 * (4 + 10)

    // builds a nerd font glyph from its codepoint (4-byte-safe: no literal glyphs in source)
    function nf(cp) {
        if (cp < 0x10000)
            return String.fromCharCode(cp);
        const i = cp - 0x10000;
        return String.fromCharCode(0xD800 + Math.floor(i / 0x400), 0xDC00 + (i % 0x400));
    }

    readonly property color base00: "#" + adapter2.base00

    readonly property color base01: "#" + adapter2.base01
    readonly property color base02: "#" + adapter2.base02
    readonly property color base03: "#" + adapter2.base03
    readonly property color base04: "#" + adapter2.base04
    readonly property color base05: "#" + adapter2.base05
    readonly property color base06: "#" + adapter2.base06
    readonly property color base07: "#" + adapter2.base07
    readonly property color base08: "#" + adapter2.base08
    readonly property color base09: "#" + adapter2.base09
    readonly property color base0A: "#" + adapter2.base0A
    readonly property color base0B: "#" + adapter2.base0B
    readonly property color base0C: "#" + adapter2.base0C
    readonly property color base0D: "#" + adapter2.base0D
    readonly property color base0E: "#" + adapter2.base0E
    readonly property color base0F: "#" + adapter2.base0F

    FileView {
        path: "/home/jakku/.config/stylix/palette.json"
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()

        JsonAdapter {
            id: adapter2

            property string base00: "000000"
            property string base01: "000000"
            property string base02: "000000"
            property string base03: "000000"
            property string base04: "000000"
            property string base05: "ffffff"
            property string base06: "ffffff"
            property string base07: "ffffff"
            property string base08: "ff0000"
            property string base09: "ff7f00"
            property string base0A: "ffff00"
            property string base0B: "00ff00"
            property string base0C: "00ffff"
            property string base0D: "0000ff"
            property string base0E: "ff00ff"
            property string base0F: "7f7f7f"
        }
    }
}
