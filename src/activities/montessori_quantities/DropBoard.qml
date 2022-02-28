/* GCompris - DropBoard.qml
 *
 * Copyright (C) 2022 Bruno ANSELME <be.root@free.fr>
 *
 * Authors:
 *   Bruno ANSELME <be.root@free.fr> (Qt Quick native)
 *
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick 2.9
import GCompris 1.0

import "../../core"
import "montessori_quantities.js" as Activity

Rectangle {
    id: dropBoard
    property int digits: 3
    property alias tokBar: tokBar
    property alias tokTab: tokTab
    property alias tokCub: tokCub
    anchors.horizontalCenter: parent.horizontalCenter
    height: rowNumbers.height + rowTokens.height
    width: tokCub.width + tokTab.width + tokBar.width + 20
    color: "transparent"

    // Header showing colored hundreds, tens and units
    Row {
        id: rowNumbers
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: dropBoard.top
        spacing: 10
        visible: items.showNumbers
        GCText {
            text: tokCub.value * 100
            width: tokCub.width
            height: 2 * mainArea.tokenSize
            horizontalAlignment: Text.AlignHCenter
            color: "red"
            fontSize: tinySize
            visible: (digits > 2)
        }

        GCText {
            text: tokTab.value * 10
            width: tokTab.width
            height: 2 * mainArea.tokenSize
            horizontalAlignment: Text.AlignHCenter
            color: "blue"
            fontSize: tinySize
            visible: (digits > 1)
        }

        GCText {
            text: tokBar.value
            width: tokBar.width
            height: 2 * mainArea.tokenSize
            horizontalAlignment: Text.AlignHCenter
            color: "green"
            fontSize: tinySize
        }
    }
    // Droppable tokens areas (cub, tab and bar)
    Row {
        id: rowTokens
        property int value: 0
        anchors.top: rowNumbers.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        layoutDirection: Qt.RightToLeft         // Right to left for z overlapping
        spacing: 10
        TokenBarQuantities {
            id: tokBar
            anchors.bottom: rowTokens.bottom
            draggable: false
            upsideDown: true
            width: 5 * mainArea.tokenSize
            color: (barArea.containsMouse) ? Activity.colorHover : Activity.boardColor
            MouseArea {
                id: barArea
                anchors.fill: parent
                hoverEnabled: true
            }
            Image {
                width: mainArea.tokenSize
                height: mainArea.tokenSize
                anchors.right: parent.right
                anchors.top: parent.top
                source: "qrc:/gcompris/src/activities/montessori_quantities/resource/erase.svg"
                visible: (barArea.containsMouse && (tokBar.value > 0))
                MouseArea {
                    anchors.fill: parent
                    onClicked: if (tokBar.value > 0) tokBar.removeOneToken.start()
                }
            }
        }
        TokenTabQuantities {
            id: tokTab
            anchors.bottom: rowTokens.bottom
            visible: (digits > 1)
            draggable: false
            color: (tabArea.containsMouse) ? Activity.colorHover : Activity.boardColor
            MouseArea {
                id: tabArea
                anchors.fill: parent
                hoverEnabled: true
            }
            Image {
                width: mainArea.tokenSize
                height: mainArea.tokenSize
                anchors.right: parent.right
                anchors.top: parent.top
                source: "qrc:/gcompris/src/activities/montessori_quantities/resource/erase.svg"
                visible: (tabArea.containsMouse && (tokTab.value > 0))
                MouseArea {
                    anchors.fill: parent
                    onClicked: if (tokTab.value > 0) tokTab.removeOneBar.start()
                }
            }
        }
        TokenCubeQuantities {
            id: tokCub
            anchors.bottom: rowTokens.bottom
            visible: (digits > 2)
            color: (cubArea.containsMouse) ? Activity.colorHover : Activity.boardColor
            MouseArea {
                id: cubArea
                anchors.fill: parent
                hoverEnabled: true
            }
            Image {
                width: mainArea.tokenSize
                height: mainArea.tokenSize
                anchors.right: parent.right
                anchors.top: parent.top
                source: "qrc:/gcompris/src/activities/montessori_quantities/resource/erase.svg"
                visible: (cubArea.containsMouse && (tokCub.value > 0))
                MouseArea {
                    anchors.fill: parent
                    onClicked: if (tokCub.value > 0) tokCub.removeOneTab.start()
                }
            }
        }
    }
}
