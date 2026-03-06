/* GCompris - DisplayTokens.qml
 *
 * Copyright (C) 2022 Bruno ANSELME <be.root@free.fr>
 *
 * Authors:
 *   Bruno ANSELME <be.root@free.fr> (Qt Quick native)
 *
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick 2.9

import "../../core"
import "montessori_numbers.js" as Activity

Rectangle {
    id: displayTokens
    property int digits: 3
    property alias tokBar: tokBar
    property alias tokTab: tokTab
    property alias tokCub: tokCub
    anchors.horizontalCenter: parent.horizontalCenter
    height: row1.height
    width: tokCub.width + tokTab.width + tokBar.width + 20

    radius: 10
    color: "transparent"
    Row {
        id: row1
        property int value: 0
        anchors.top: displayTokens.top
        anchors.horizontalCenter: parent.horizontalCenter
        layoutDirection: Qt.RightToLeft
        spacing: 10
        TokenBarNumbers {
            id: tokBar
            anchors.bottom: row1.bottom
            draggable: false
            width: 5 * mainArea.tokenSize
        }
        TokenTabNumbers {
            id: tokTab
            anchors.bottom: row1.bottom
            draggable: false
            visible: (digits > 1)
        }
        TokenCubeNumbers {
            id: tokCub
            anchors.bottom: row1.bottom
            visible: (digits > 2)
        }
    }
}
