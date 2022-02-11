/* GCompris - TokenDisplayNumbers.qml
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

import "../../core"
import "montessori_numbers.js" as Activity

Rectangle {
    id: tokenDisplay
    property int digits: 3
    property alias tbar: tbar
    property alias ttab: ttab
    property alias tcub: tcub
    anchors.horizontalCenter: parent.horizontalCenter
    height: row1.height
    width: tcub.width + ttab.width + tbar.width + 20

    radius: 10
    color: "transparent"
    Row {
        id: row1
        property int value: 0
        anchors.top: tokenDisplay.top
        anchors.horizontalCenter: parent.horizontalCenter
        layoutDirection: Qt.RightToLeft
        spacing: 10
        TokenBarNumbers {
            id: tbar
            anchors.bottom: row1.bottom
            draggable: false
            width: 5 * mainArea.tokenSize
        }
        TokenTabNumbers {
            id: ttab
            anchors.bottom: row1.bottom
            draggable: false
            visible: (digits > 1)
        }
        TokenCubeNumbers {
            id: tcub
            anchors.bottom: row1.bottom
            visible: (digits > 2)
        }
    }
}
