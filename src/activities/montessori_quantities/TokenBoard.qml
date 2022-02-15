/* GCompris - Tokenboard.qml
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
    id: tokenBoard
    property real boardScale: 0.75
//    property string boardcolor: "transparent"
    property string boardcolor: "#77777777"
    anchors.horizontalCenter: parent.horizontalCenter
    height: ttab.height + 20
    width: ttab.width + tbar.width + ttok.width + 20
    color: "transparent"
    Row {
        property int value: 0
        anchors.verticalCenter:   parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        height: parent.height
        width:  childrenRect.width
        spacing: 10
        Rectangle {
            id: ttab
            width:  1.45 * (mainArea.tokenSize * mainArea.mainbase)
            height: mainArea.tokenSize * mainArea.mainbase * boardScale
            color: "transparent"
            Rectangle {
                width:  mainArea.tokenSize * (mainArea.mainbase + 2) * boardScale
                height: mainArea.tokenSize * mainArea.mainbase * boardScale
                color: boardcolor
                radius: 5
                anchors.horizontalCenter: parent.horizontalCenter
                TokenTabQuantities {
                    value: mainArea.mainbase
                    droppable: false
                    x: mainArea.tokenSize * boardScale
                    transform: Scale { xScale: boardScale; yScale: boardScale; }
                    shakeable: true
                }
            }
        }
        Rectangle {
            id: tbar
            width:  mainArea.tokenSize * mainArea.mainbase
            height: mainArea.tokenSize * mainArea.mainbase * boardScale
            color: "transparent"
            Rectangle {
                width:  mainArea.tokenSize * boardScale * 3
                height: mainArea.tokenSize * mainArea.mainbase * boardScale
                color: boardcolor
                radius: 5
                anchors.horizontalCenter: parent.horizontalCenter
                TokenBarQuantities {
                    value: mainArea.mainbase
                    droppable: false
                    x: mainArea.tokenSize * boardScale
                    transform: Scale { xScale: boardScale; yScale: boardScale; }
                    shakeable: true
                }
            }
        }
        Rectangle {
            id: ttok
            width:  5 * mainArea.tokenSize
            height: mainArea.tokenSize * mainArea.mainbase * boardScale
            color: "transparent"
            Rectangle {     // This token is not scaled down for easier drag and drop
                width:  mainArea.tokenSize * 3
                height: mainArea.tokenSize * 3
                color: boardcolor
                radius: 5
                anchors.horizontalCenter: parent.horizontalCenter
                TokenQuantities {
                    x: mainArea.tokenSize
                    y: mainArea.tokenSize
                    color: (items.dropBoard.tbar.value % 2) ? Activity.colorOdd : Activity.colorEven
                    shakeable: true
                }
            }
        }
    }
}
