/* GCompris - TokenCubeNumbers.qml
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
import "montessori_numbers.js" as Activity

Rectangle {
    id: tokencube
    property int    value: mainArea.mainBase
    property bool   droppable: true
    width:  1.45 * (mainArea.tokenSize * mainArea.mainBase)
    height: 1.45 * (mainArea.tokenSize * mainArea.mainBase)
    color: "#88888888"
    radius: 3

    Row {               // A Tokencube is an overlapping row of Tokentabs
        id: cubrow
        spacing: (mainArea.tokenSize / 2) - (mainArea.tokenSize * mainArea.mainBase)    // Negative spacing to overlap
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        Repeater {
            id: cube
            model: tokencube.value
            TokenTabNumbers {
                value: mainArea.mainBase
                droppable: false
                y: -(mainArea.tokenSize / 2) * index
                color: "transparent"
            }
        }
    }

    // Drop into tokencub
    DropArea {
        id: dropcub
        anchors.fill: (droppable) ? parent : undefined      // Active if droppable
        keys: [ "dropcub" ]
    }
}
