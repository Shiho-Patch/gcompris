import QtQuick 2.0
import QtQuick 2.1
import GCompris 1.0

import "../../core"
import "."

MouseArea {
    property alias tip: tip
    property alias text: tip.text
    property alias hideDelay: hideTimer.interval
    property alias showDelay: showTimer.interval
    id: mouseArea
    acceptedButtons: Qt.NoButton
    anchors.fill: parent
    hoverEnabled: true
    Timer {
        id:showTimer
        interval: 1000
        running: mouseArea.containsMouse && !tip.visible
        onTriggered: tip.show();
    }
    Timer {
        id:hideTimer
        interval: 100
        running: !mouseArea.containsMouse && tip.visible
        onTriggered: tip.hide();
    }
    ToolTip{
        id:tip
    }
}

