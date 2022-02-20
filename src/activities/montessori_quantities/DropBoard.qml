/* GCompris - DropBoard.qml
 *
 * Copyright (C) 2022 Bruno ANSELME <be.root@free.fr>
 *
 * Authors:
 *   Bruno ANSELME <be.root@free.fr> (Qt Quick native)
 *
 *   This program is free software; you can redistribute it and/or modify
 *   it under the terms of the GNU General Public License as published by
 *   the Free Software Foundation; either version 3 of the License, or
 *   (at your option) any later version.
 *
 *   This program is distributed in the hope that it will be useful,
 *   but WITHOUT ANY WARRANTY; without even the implied warranty of
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 *   GNU General Public License for more details.
 *
 *   You should have received a copy of the GNU General Public License
 *   along with this program; if not, see <https://www.gnu.org/licenses/>.
 */
import QtQuick 2.9
import GCompris 1.0

import "../../core"
import "montessori_quantities.js" as Activity

Rectangle {
    id: dropBoard
    property alias tbar: tbar
    property alias ttab: ttab
    property alias tcub: tcub
    anchors.horizontalCenter: parent.horizontalCenter
    height: row1.height + row2.height
    width: tcub.width + ttab.width + tbar.width + 20

    radius: 10
    color: "transparent"
    // Header showing colored hundreds, tens and units
    Row {
        id: row1
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: dropBoard.top
        spacing: 10
        GCText {
            text: tcub.value * 100
            width: tcub.width
            height: 2 * mainArea.tokenSize
            horizontalAlignment: Text.AlignHCenter
            color: "red"
            fontSize: tinySize
        }

        GCText {
            text: ttab.value * 10
            width: ttab.width
            height: 2 * mainArea.tokenSize
            horizontalAlignment: Text.AlignHCenter
            color: "blue"
            fontSize: tinySize
        }

        GCText {
            text: tbar.value
            width: tbar.width
            height: 2 * mainArea.tokenSize
            horizontalAlignment: Text.AlignHCenter
            color: "green"
            fontSize: tinySize
        }
    }
    // Droppable tokens areas (cub, tab and bar)
    Row {
        id: row2
        property int value: 0
        anchors.top: row1.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        layoutDirection: Qt.RightToLeft         // Right to left for z overlappeing
        spacing: 10
        TokenBarQuantities {
            id: tbar
            anchors.bottom: row2.bottom
            draggable: false
            upsideDown: true
            width: 5 * mainArea.tokenSize
            color: ((items.selectedDigit === 1) && (barArea.containsMouse)) ? Activity.colorHover : Activity.boardColor
            MouseArea {
                id: barArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    if ((items.selectedDigit === 1) && (tbar.animState === ""))
                        tbar.animState = "addone"
                }
            }
            Image {
                width: 32
                height: 32
                anchors.right: parent.right
                anchors.top: parent.top
                source: "qrc:/gcompris/src/activities/montessori_quantities/resource/erase.svg"
                visible: (items.selectedDigit === 1)
                MouseArea {
                    anchors.fill: parent
//                    onClicked: if (tbar.value > 0) tbar.value--
                    onClicked: if (tbar.value > 0) tbar.animState = "remove"
                }
            }
        }
        TokenTabQuantities {
            id: ttab
            anchors.bottom: row2.bottom
            draggable: false
            color: ((items.selectedDigit === 2) && (tabArea.containsMouse)) ? Activity.colorHover : Activity.boardColor
            MouseArea {
                id: tabArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    if ((items.selectedDigit === 2) && (ttab.animState === ""))
                        ttab.animState = "addone"
                }
            }
            Image {
                width: 32
                height: 32
                anchors.right: parent.right
                anchors.top: parent.top
                source: "qrc:/gcompris/src/activities/montessori_quantities/resource/erase.svg"
                visible: (items.selectedDigit === 2)
                MouseArea {
                    anchors.fill: parent
//                    onClicked: if (ttab.value > 0) ttab.value--
                    onClicked: if (ttab.value > 0) ttab.animState = "remove"
                }
            }
        }
        TokenCubeQuantities {
            id: tcub
            anchors.bottom: row2.bottom
            color: ((items.selectedDigit === 3) && (cubeArea.containsMouse)) ? Activity.colorHover : Activity.boardColor
            MouseArea {
                id: cubeArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    if ((items.selectedDigit === 3) && (tcub.animState === "") && (items.dropBoard.tcub.value < mainArea.mainbase))
                        tcub.animState = "addone"
                }
            }
            Image {
                width: 32
                height: 32
                anchors.right: parent.right
                anchors.top: parent.top
                source: "qrc:/gcompris/src/activities/montessori_quantities/resource/erase.svg"
                visible: (items.selectedDigit === 3)
                MouseArea {
                    anchors.fill: parent
                    onClicked: if (tcub.value > 0) tcub.value--
                }
            }
        }
    }
}
