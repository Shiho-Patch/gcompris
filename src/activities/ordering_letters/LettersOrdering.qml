/* GCompris - LettersOrdering.qml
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
import "ordering_letters.js" as Activity

ActivityBase {
    id: activity

    onStart: focus = true
    onStop: {}

    pageComponent: Image {
        id: background
        anchors.fill: parent
        anchors.horizontalCenter: parent.horizontalCenter
        source: Activity.resUrl + "hillside.svg"
        sourceSize.width: parent.width
        signal start
        signal stop

        Component.onCompleted: {
            activity.start.connect(start)
            activity.stop.connect(stop)
        }

        // Add here the QML items you need to access in javascript
        QtObject {
            id: items
            property Item main: activity.main
            property alias background: background
            property alias bar: bar
            property alias bonus: bonus
            property GCSfx audioEffects: activity.audioEffects
            property alias maintext: maintext
            property alias smodel: smodel
            property alias lettersboard: lettersboard
        }

        onStart: {
            Activity.start(items)
            items.audioEffects.play("qrc:/gcompris/src/core/resource/sounds/water.wav")
        }
        onStop: { Activity.stop() }

        GCText {
            id: maintext
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            text: ""
            fontSize: lettersboard.tileheight / 3
            visible: false
            MouseArea {
                anchors.fill: parent
                onClicked: maintext.visible = false
            }
        }

        ListModel {
            id: smodel
            // model's functions
            function randcharpos() {                        // choose a random char position
                return (Math.floor(Math.random() * count))
            }
            function shuffleModel() {                       // shuffle elements
                for (var i = 0 ; i < count; i++) {
                    move(randcharpos(), randcharpos(), 1)
                }
            }
            function pushSpaces() {                         // Push space to the end
                for (var i = 0 ; i < count; i++) {
                    if (get(i).letter === " ") {
                        move(i, count - 1, 1)
                    }
                }
            }
            function model2string() {                       // convert model to string
                var s = ""
                for (var i = 0; i < count; i++) {
                    s += get(i).letter
                }
                return s
            }
        }

        ListView {
            id: lettersboard
            property int tilewidth:  (parent.width / maxStringLength) - spacing
            property int tileheight: tilewidth * 1.5
            property int maxStringLength: 10
            orientation: ListView.Horizontal
            layoutDirection: Qt.LeftToRight
            anchors.centerIn: parent
            spacing: 3
            width: (tilewidth + spacing) * smodel.count
            focus: true
            model: smodel
            delegate: DraggableCard {
                id: lettertile
                property string lettername
                lettername: letter
                draggedItemParent: lettersboard
                width: lettersboard.tilewidth
                Rectangle {
                    id: tile
                    width: lettersboard.tilewidth
                    anchors.horizontalCenter: parent.horizontalCenter
                    height: lettersboard.tileheight
                    radius: height / 10
                    color: "#f0d578"

                    GCText {
                        anchors.centerIn: parent
                        fontSize: lettersboard.tileheight / 4
                        text: lettername
                    }
                }
                onMoveItemRequested: {
                    smodel.move(from, to, 1)
                    Activity.checkresult()
                }
            }
        }

        DialogHelp {
            id: dialogHelp
            onClose: home()
        }

        Bar {
            id: bar
            content: BarEnumContent { value: help | home | level }
            onHelpClicked: {
                displayDialog(dialogHelp)
            }
            onPreviousLevelClicked: Activity.previousLevel()
            onNextLevelClicked: Activity.nextLevel()
            onHomeClicked: activity.home()
        }

        Bonus {
            id: bonus
            Component.onCompleted: win.connect(Activity.nextLevel)
        }
    }
}
