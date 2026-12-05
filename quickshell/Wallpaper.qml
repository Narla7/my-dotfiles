import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

// Draws the selected wallpaper on the background layer of the focused screen.
// The switcher panel changes `currentPath`; the choice is remembered under
// ~/.local/state, so it survives shell restarts. With no saved choice this
// keeps the old behaviour: ~/Downloads/rockman.png, then the bundled copy.
PanelWindow {
    id: wallpaper

    readonly property Miasma pal: Miasma {}
    readonly property string stateHome: (Quickshell.env("XDG_STATE_HOME") || "").length > 0
        ? Quickshell.env("XDG_STATE_HOME")
        : Quickshell.env("HOME") + "/.local/state"
    readonly property string stateFile: wallpaper.stateHome + "/narla-shell/wallpaper"

    // Prefer the user's Downloads copy; the identical bundled image is a fallback.
    readonly property url localImage: "file://" + Quickshell.env("HOME") + "/Downloads/rockman.png"
    readonly property url fallbackImage: Qt.resolvedUrl("wallpapers/rockman.png")

    property string currentPath: ""
    property bool usingFallback: false

    readonly property url imageSource: wallpaper.usingFallback
        ? wallpaper.fallbackImage
        : wallpaper.currentPath.length > 0
            ? wallpaper.fileUrl(wallpaper.currentPath)
            : wallpaper.localImage

    // file:// URL with the path segments percent-encoded (spaces, #, unicode)
    function fileUrl(path) {
        return "file://" + path.split("/").map(encodeURIComponent).join("/");
    }

    function setWallpaper(path) {
        if (!path || path.length === 0)
            return;
        wallpaper.usingFallback = false;
        wallpaper.currentPath = path;
        stateSave.payload = path;
        stateSave.running = true;
    }

    Component.onCompleted: stateLoad.running = true

    // saved choice: one absolute path per file
    Process {
        id: stateLoad
        command: ["cat", wallpaper.stateFile]
        stdout: SplitParser {
            onRead: line => {
                var path = line.trim();
                if (path.length > 0) {
                    // a saved choice beats the Downloads/fallback default,
                    // even if the default errored first (async race)
                    wallpaper.usingFallback = false;
                    wallpaper.currentPath = path;
                }
            }
        }
    }

    Process {
        id: stateSave
        property string payload
        command: ["bash", "-c",
            "mkdir -p \"$(dirname \"$2\")\" && printf '%s' \"$1\" > \"$2\"",
            "wallsave", stateSave.payload, wallpaper.stateFile]
    }

    anchors {
        top: true
        left: true
        right: true
        bottom: true
    }

    color: pal.bg0
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "quickshell-wallpaper"

    Image {
        anchors.fill: parent
        source: wallpaper.imageSource
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
        smooth: true

        // Missing Downloads copy or a deleted saved image? Use the bundled one.
        onStatusChanged: if (status === Image.Error && source != wallpaper.fallbackImage)
            wallpaper.usingFallback = true
    }
}
