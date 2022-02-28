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
    property int digits: 3
    property alias tokPannel: tokPannel
    property alias barPannel: barPannel
    property alias tabPannel: tabPannel
    property real boardScale: 0.75
    property string boardColor: "#77777777"
    anchors.horizontalCenter: parent.horizontalCenter
    height: tabPannel.height + 20
    width: tabPannel.width + barPannel.width + tokPannel.width + 20
    color: "transparent"

    Row {
        property int value: 0
        anchors.verticalCenter:   parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        layoutDirection: Qt.RightToLeft         // Same direction as dropBoard
        height: parent.height
        spacing: 10
        Rectangle {
            id: tokPannel
            property alias theTok: theTok
            width:  5 * mainArea.tokenSize
            height: mainArea.tokenSize * mainArea.mainBase * boardScale
            color: "transparent"
            Rectangle {     // This token is not scaled down for easier visibility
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
                    color: (items.dropBoard.tokBar.value % 2) ? Activity.colorOdd : Activity.colorEven
                    draggable: false
                    shakeable: true
                    shaking: tokArea.containsMouse
                    visible: (items.dropBoard.tokBar.value !== mainArea.mainBase)
                }
                MouseArea {
                    id: tokArea
                    visible: theTok.visible
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        theTok.opacity = 0.0
                        items.dropBoard.tokBar.addOneToken.start()
                        theTok.showTok.start()
                    }
                }
            }
        }
        Rectangle {
            id: barPannel
            property alias theBar: theBar
            width:  mainArea.tokenSize * mainArea.mainBase
            height: mainArea.tokenSize * mainArea.mainBase * boardScale
            color: "transparent"
            visible: (digits > 1)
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
                    enabled: (items.dropBoard.tokTab.value !== mainArea.mainBase)
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        theBar.opacity = 0.0
                        items.dropBoard.tokTab.addOneBar.start()
                        theBar.showBar.start()
                    }
                }
            }
        }
        Rectangle {
            id: tabPannel
            property alias theTab: theTab
            width:  1.45 * (mainArea.tokenSize * mainArea.mainBase)
            height: mainArea.tokenSize * mainArea.mainBase * boardScale
            color: "transparent"
            visible: (digits > 2)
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
                    enabled: (items.dropBoard.tokCub.value !== mainArea.mainBase)
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        theTab.opacity = 0.0
                        items.dropBoard.tokCub.addOneTab.start()
                        theTab.showTab.start()
                    }
                }
            }
        }
    }
}
