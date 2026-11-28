pragma Singleton
import QtQuick
QtObject {
    readonly property string theme: "glyph"
    readonly property string colorMode: "dark"
    readonly property string seed: "black"
    readonly property bool amoled: false
    readonly property bool combMotion: false
    readonly property bool enterSends: false
    readonly property bool rightClickLongPress: false
    property bool mirrorToolbarLeft: false
    property bool mirrorToolbarBottom: true
    property bool mirrorToolbarOutside: false
    property bool hideMirrorToolbar: false
}
