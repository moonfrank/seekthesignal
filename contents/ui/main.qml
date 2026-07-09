import QtQuick 2.15
import org.kde.plasma.plasmoid

WallpaperItem {
    id: root

    readonly property real restingOffsetY: -eye.width * 0.05
    readonly property real swingScale: eye.width * 0.1
    property real irisOffsetX: 0
    property real irisOffsetY: restingOffsetY

    // Background
    Rectangle {
        anchors.fill: parent
        color: "#000000"
    }

    // Font
    FontLoader {
        id: vt323
        source: "../fonts/VT323.ttf"
    }

    // Cursor tracking logic
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true

        onPositionChanged: (mouse)=>{
            if (lookUp.running) {
                lookUp.stop()
            }

            const cx = root.width / 2;
            const cy = root.height / 2;

            const dx = (mouse.x - cx) / cx;
            const dy = (mouse.y - cy) / cy;

            irisOffsetX = dx * root.swingScale;
            irisOffsetY = dy * root.swingScale;

            returnTimer.restart();
        }
    }

    // Reset iris position after 3 seconds
    Timer {
        id: returnTimer
        interval: 3000
        repeat: false

        onTriggered: {
            lookUp.start()
        }
    }

    // Smooth translation of the iris after cursor inactivity
    SequentialAnimation {
        id: lookUp
        ParallelAnimation {
            NumberAnimation {
                target: iris
                property: "x"
                to: 0
                duration: 2000
            }
            NumberAnimation {
                target: iris
                property: "y"
                to: root.restingOffsetY
                duration: 2000
            }
        }
    }

    // Eye
    Item {
        id: eye

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter

        width: {
            if (parent.width < 768)
                return parent.width * 0.8;
            if (parent.width < 1280)
                return parent.width * 0.7;
            return parent.width * 0.3;
        }
        height: width

        // Iris
        Image {
            id: iris

            width: parent.width
            height: parent.height
            x: irisOffsetX
            y: irisOffsetY
            fillMode: Image.PreserveAspectFit
            smooth: true
            source: "../images/eye-iris-matrix.png"
        }

        Image {
            anchors.fill: parent
            fillMode: Image.PreserveAspectFit
            smooth: true
            source: "../images/eye-base-matrix.png"
        }
    }

    // Quote
    Text {
        id: quoteText

        text: "WE END AS WE BEGAN"

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: eye.bottom

        width: parent.width * 0.8
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        color: "#069213"
        font.family: vt323.status === FontLoader.Ready ? vt323.name : "Monospace"
        font.pixelSize: Math.max(32, parent.height * 0.06)
    }
}
