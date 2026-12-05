import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

// Wallpaper switcher: thumbnail grid of every image in
// ~/.config/quickshell/wallpapers (the synced copy of quickshell/wallpapers;
// sync.sh never deletes live-only files, so personal images added there
// survive). Arrows move, Enter/click applies and closes, Esc closes.
SidePanelWindow {
    id: picker

    property var shell
    property var wallpaper
    open: !!picker.shell && picker.shell.wallpaperOpen
    title: "wallpaper"
    namespace: "quickshell-wallpaper-switcher"

    readonly property int cols: 2
    readonly property string configHome: (Quickshell.env("XDG_CONFIG_HOME") || "").length > 0
        ? Quickshell.env("XDG_CONFIG_HOME")
        : Quickshell.env("HOME") + "/.config"
    readonly property string wallDir: picker.configHome + "/quickshell/wallpapers"

    property var images: []
    property int selected: 0
    property bool loaded: false

    function fileUrl(path) {
        return "file://" + path.split("/").map(encodeURIComponent).join("/");
    }

    function isCurrent(path) {
        return picker.wallpaper ? picker.wallpaper.currentPath === path : false;
    }

    function refresh() {
        listProc.running = true;
    }

    // open the panel on the image that is currently on screen
    function selectCurrent() {
        var current = picker.wallpaper ? picker.wallpaper.currentPath : "";
        for (var i = 0; i < picker.images.length; i++) {
            if (picker.images[i].path === current) {
                picker.selected = i;
                grid.positionViewAtIndex(i, GridView.Contain);
                return;
            }
        }
        picker.selected = 0;
    }

    function move(delta) {
        if (picker.images.length === 0)
            return;
        var next = Math.max(0, Math.min(picker.images.length - 1, picker.selected + delta));
        picker.selected = next;
        grid.positionViewAtIndex(next, GridView.Contain);
    }

    function applyIndex(index) {
        if (index < 0 || index >= picker.images.length)
            return;
        if (picker.wallpaper)
            picker.wallpaper.setWallpaper(picker.images[index].path);
        picker.shell.closeAllBut("");
    }

    onOpenChanged: if (open) {
        picker.refresh();
        keyCatcher.forceActiveFocus();
    }

    // png/jpg/jpeg are built into Qt; webp would need qt6-imageformats
    Process {
        id: listProc
        property var lines: []
        command: ["bash", "-c",
            "find \"$1\" -maxdepth 1 -type f \\( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' \\) -print 2>/dev/null | sort",
            "walllist", picker.wallDir]
        stdout: SplitParser {
            onRead: line => {
                var path = line.trim();
                if (path.length === 0)
                    return;
                var base = path.slice(path.lastIndexOf("/") + 1);
                listProc.lines.push({
                    path: path,
                    name: base.replace(/\.[^.]+$/, "")
                });
            }
        }
        onRunningChanged: if (running) {
            listProc.lines = [];
            picker.loaded = false;
        }
        onExited: {
            picker.images = listProc.lines;
            picker.loaded = true;
            picker.selectCurrent();
            keyCatcher.forceActiveFocus();
        }
    }

    GridView {
        id: grid
        anchors.fill: parent
        clip: true
        cellWidth: Math.floor(width / picker.cols)
        cellHeight: 124
        model: picker.images

        delegate: Item {
            id: cell
            required property var modelData
            required property int index

            width: grid.cellWidth
            height: grid.cellHeight

            Rectangle {
                anchors.fill: parent
                anchors.margins: 3
                color: (cell.index === picker.selected || cellMouse.containsMouse)
                    ? picker.pal.hover : picker.pal.row
                border.width: picker.isCurrent(cell.modelData.path) ? 2 : 1
                border.color: picker.isCurrent(cell.modelData.path)
                    ? picker.pal.accent
                    : (cellMouse.containsMouse ? picker.pal.muted : picker.pal.border)

                Image {
                    anchors {
                        top: parent.top
                        left: parent.left
                        right: parent.right
                        margins: 4
                    }
                    height: 84
                    source: picker.fileUrl(cell.modelData.path)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: true
                    sourceSize.width: 260
                    sourceSize.height: 146
                }

                Text {
                    anchors {
                        left: parent.left
                        right: parent.right
                        bottom: parent.bottom
                        leftMargin: 6
                        rightMargin: 6
                        bottomMargin: 4
                    }
                    text: cell.modelData.name
                    elide: Text.ElideRight
                    maximumLineCount: 1
                    color: picker.isCurrent(cell.modelData.path) ? picker.pal.fg : picker.pal.muted
                    font.family: picker.pal.font
                    font.pixelSize: 10
                }

                MouseArea {
                    id: cellMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: picker.selected = cell.index
                    onClicked: picker.applyIndex(cell.index)
                }
            }
        }
    }

    Text {
        anchors.centerIn: parent
        width: parent.width - 24
        visible: picker.loaded && picker.images.length === 0
        text: "no wallpapers\n\ndrop png/jpg images in\n" + picker.wallDir
        wrapMode: Text.Wrap
        horizontalAlignment: Text.AlignHCenter
        color: picker.pal.muted
        font.family: picker.pal.font
        font.pixelSize: 11
    }

    // one handler for every key: specific Keys.on* handlers would swallow
    // modified combos before this sees them
    Item {
        id: keyCatcher
        anchors.fill: parent
        focus: true

        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) {
                picker.shell.closeAllBut("");
            } else if (event.key === Qt.Key_Left) {
                picker.move(-1);
            } else if (event.key === Qt.Key_Right) {
                picker.move(1);
            } else if (event.key === Qt.Key_Up) {
                picker.move(-picker.cols);
            } else if (event.key === Qt.Key_Down) {
                picker.move(picker.cols);
            } else if (event.key === Qt.Key_Home) {
                picker.move(-picker.images.length);
            } else if (event.key === Qt.Key_End) {
                picker.move(picker.images.length);
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                picker.applyIndex(picker.selected);
            } else {
                return;
            }
            event.accepted = true;
        }
    }
}
