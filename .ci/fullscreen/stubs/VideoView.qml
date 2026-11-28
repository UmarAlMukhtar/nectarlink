import QtQuick

Rectangle {
    property size frameSize: Mirror.landscape ? Qt.size(2340, 1080) : Qt.size(1080, 2340)
    property string stream
    property bool sizing: false
    property bool keepShape
    property bool fillsNearShape
    property string windowIcon
    property string windowAppId
    property string windowRelaunch
    property bool acceptsText
    property bool frosted
    property bool frozen
    property bool watchChanges
    property bool changedSinceFrozen: false
    signal textCommitted(string text)
    color: "transparent"

    function setWindowFullscreen(value) { throw new Error("Wayland helper called on the native test backend") }

    function pictureRect() {
        let scale = Math.min(width / frameSize.width, height / frameSize.height)
        let w = frameSize.width * scale
        let h = frameSize.height * scale
        return Qt.rect((width - w) / 2, (height - h) / 2, w, h)
    }

    Rectangle {
        readonly property rect picture: parent.pictureRect()
        x: picture.x
        y: picture.y
        width: picture.width
        height: picture.height
        color: Mirror.landscape ? "#92ec23" : "#34186b"
    }
}
