/* GCompris - Tokenboard.qml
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
    id: tokenBoard
    property alias ttok: ttok
    property alias tbar: tbar
    property alias ttab: ttab
    property real boardScale: 0.75
    property string boardColor: "#77777777"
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
            property alias theTab: theTab
            width:  1.45 * (mainArea.tokenSize * mainArea.mainBase)
            height: mainArea.tokenSize * mainArea.mainBase * boardScale
            color: "transparent"
            Rectangle {
                width:  mainArea.tokenSize * (mainArea.mainBase + 4) * boardScale
                height: mainArea.tokenSize * mainArea.mainBase * boardScale
                color: boardColor
                radius: 5
                anchors.horizontalCenter: parent.horizontalCenter
                TokenTabQuantities {
                    id: theTab
                    value: mainArea.mainBase
                    x: mainArea.tokenSize * boardScale * 2
                    scale: boardScale
                    anchors.centerIn: parent
                    draggable: false
                    shakeable: true
                    shaking: tabArea.containsMouse
                }
                MouseArea {
                    id: tabArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: items.dropBoard.tcub.animState = "addOne"
                }
            }
        }
        Rectangle {
            id: tbar
            property alias theBar: theBar
            width:  mainArea.tokenSize * mainArea.mainBase
            height: mainArea.tokenSize * mainArea.mainBase * boardScale
            color: "transparent"
            Rectangle {
                width:  mainArea.tokenSize * boardScale * 5
                height: mainArea.tokenSize * mainArea.mainBase * boardScale
                color: boardColor
                radius: 5
                anchors.horizontalCenter: parent.horizontalCenter
                TokenBarQuantities {
                    id: theBar
                    value: mainArea.mainBase
                    x: mainArea.tokenSize * boardScale * 2
                    scale: boardScale
                    anchors.centerIn: parent
                    draggable: false
                    shakeable: true
                    shaking: barArea.containsMouse
                }
                MouseArea {
                    id: barArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: items.dropBoard.ttab.animState = "addOne"
                }
            }
        }
        Rectangle {
            id: ttok
            property alias theTok: theTok
            width:  5 * mainArea.tokenSize
            height: mainArea.tokenSize * mainArea.mainBase * boardScale
            color: "transparent"
            Rectangle {     // This token is not scaled down for easier selection
                width:  mainArea.tokenSize * 3
                height: mainArea.tokenSize * 3
                color: boardColor
                radius: 5
                anchors.horizontalCenter: parent.horizontalCenter
                TokenQuantities {
                    id: theTok
                    idx: 0
                    x: mainArea.tokenSize
                    y: mainArea.tokenSize
                    color: (items.dropBoard.tbar.value % 2) ? Activity.colorOdd : Activity.colorEven
                    draggable: false
                    shakeable: true
                    shaking: tokArea.containsMouse
                }
                MouseArea {
                    id: tokArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: items.dropBoard.tbar.animState = "addOne"
                }
            }
        }
    }
}
