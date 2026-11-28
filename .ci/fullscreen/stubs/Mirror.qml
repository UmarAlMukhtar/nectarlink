pragma Singleton
import QtQuick

QtObject {
    property bool landscape: false
    property bool screen: false
    property bool muted: false
    readonly property string windows: JSON.stringify([{ key: "probe", name: "Synthetic peer",
        phase: "showing", app: !screen, canControl: true, title: "Orientation fixture",
        pkg: "org.nectarlink.testorientation", device: "testphone", zoom: 100, flexible: false }])
    function saveGeometry(key, x, y, w, h) { console.log("PROBE_SAVE", key, x, y, w, h) }
    function resize(key, w, h) { console.log("PROBE_REMOTE_RESIZE", key, w, h) }
    function zoomDisplay(key, w, h) {}
    function syncClipboardOnFocus(key) { console.log("PROBE_FOCUS", key) }
    function enterWindow(key) {}
    function leaveWindow() {}
    function stop(key) { console.log("PROBE_STOP", key) }
    function touch(key, op, x, y) { console.log("PROBE_TOUCH", key, op, x, y) }
    function text(key, text) { console.log("PROBE_TEXT", key, text) }
    function press(key, op) { console.log("PROBE_KEY", key, op) }
    function screenshotFile(key) { console.log("PROBE_SCREENSHOT", key, "file") }
    function screenshotClipboard(key) { console.log("PROBE_SCREENSHOT", key, "clipboard") }
    function toggleRecording(key) { console.log("PROBE_RECORD", key) }
    function dropFiles(urls) {}
    function requestControl(key) {}
    function scroll(key, x, y, dx, dy) {}
    function setFlexible(key, flexible) {}
    function changeZoom(key, steps) { return false }
    function setStayAwake(key, awake) {}
    function setScreenOff(key, off) {}
    function toggleSound() {}
    function paste(key) {}
    function reopen(key) {}
    function relaunch(peer, pkg) { return '' }
}
