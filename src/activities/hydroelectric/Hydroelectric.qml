/* GCompris - hydroelectric.qml
 *
 * Copyright (C) 2015 Sagar Chand Agarwal <atomsagar@gmail.com>
 *
 * Authors:
 *   Bruno Coudoin <bruno.coudoin@gcompris.net> (GTK+ version)
 *   Sagar Chand Agarwal <atomsagar@gmail.com> (Qt Quick port)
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
 *   along with this program; if not, see <http://www.gnu.org/licenses/>.
 */
import QtQuick 2.1
import GCompris 1.0
import "../../core"
import "hydroelectric.js" as Activity

ActivityBase {
    id: activity

    onStart: focus = true
    onStop: {}

    property string url: "qrc:/gcompris/src/activities/hydroelectric/resource/"

    property int  oldWidth: width
    onWidthChanged: {
        oldWidth: width
    }

    property int oldHeight: height
    onHeightChanged: {
        oldHeight: height
    }

    pageComponent: Item {
        id: background
        anchors.fill: parent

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
        }


        Image {
            id: sky
            anchors.top: parent.top
            sourceSize.width: parent.width
            source: activity.url + "sky.svg"
            height: (background.height - landscape.paintedHeight) / 2 + landscape.paintedHeight * 0.3
        }

        Image {
            id: sea
            anchors {
                left: parent.left
                bottom: parent.bottom
            }
            sourceSize.width: parent.width
            source: activity.url + "sea.svg"
            height : (background.height - landscape.paintedHeight) / 2 + landscape.paintedHeight * 0.7
        }

        Image {
            id: landscape
            anchors.fill: parent
            sourceSize.width: parent.width
            sourceSize.height: parent.height
            source: activity.url + "landscape.svg"
        }


        Image {
            id: stepdown
            source: activity.url + "transformer.svg"
            sourceSize.width: parent.width*0.06
            height: parent.height*0.09
            anchors {
                top: parent.top
                left: parent.left
                topMargin: parent.height*0.41
                leftMargin: parent.width*0.72
            }
            MouseArea {
                anchors.fill: stepdown
                onClicked: {
                    // console.log(Activity.count)
                    power()
                }
            }
        }

        Rectangle{
            width: parent.width*0.025
            height: parent.height*0.025
            border.color: "black"
            radius :5
            color:"red"
            anchors {
                top: stepdown.top
                left: stepdown.right
            }
            Text {
                id:stepdownvoltage
                anchors.centerIn: parent
                text: qsTr("0")
            }
        }

        Image {
            id: stepdownwire
            source: activity.url + "hydroelectric/stepdown.svg"
            sourceSize.width: parent.width
            anchors.fill: parent
            visible: false
        }

        // residents on and off section activated after step-down click

        Image {
            id: residentoff
            source: activity.url + "off.svg"
            sourceSize.height: parent.height*0.05
            sourceSize.width: parent.height*0.05
            anchors {
                left: parent.left
                top: parent.top
                leftMargin: parent.width*0.60
                topMargin: parent.height*0.65
            }
            MouseArea {
                id: resident_area
                visible: false
                anchors.fill: residentoff
                onClicked: {
                    residentlights.visible= true
                    residentoff.visible= false
                    residenton.visible= true
                }
            }
        }

        Image {
            id: residenton
            visible: false
            source: activity.url + "on.svg"
            sourceSize.height: parent.height*0.05
            sourceSize.width: parent.height*0.05
            anchors {
                left: parent.left
                top: parent.top
                leftMargin: parent.width*0.60
                topMargin: parent.height*0.65
            }
            MouseArea {
                anchors.fill: residenton
                onClicked: {
                    residentlights.visible= false
                    residenton.visible= false
                    residentoff.visible= true
                }
            }
        }


        Image {
            id: residentlights
            source: activity.url+ "residenton.svg"
            sourceSize.width: parent.width
            sourceSize.height: parent.height
            anchors.fill: parent
            visible: false
        }

        //tuxoff is visible when tuxboat animation stops and on is activated after stepdown is activated.

        Image {
            id: tuxoff
            source: activity.url + "lightsoff.svg"
            height: parent.height*0.2
            width: parent.width*0.15
            anchors {
                bottom: parent.bottom
                right: parent.right
                bottomMargin: parent.height* 0.3
                rightMargin: parent.width*0.02
            }
            visible: false
            Image {
                id: off
                source: activity.url + "off.svg"
                sourceSize.height: parent.height*0.20
                sourceSize.width: parent.height*0.20
                anchors {
                    right: tuxoff.right
                    top: tuxoff.top
                    rightMargin: tuxoff.width*0.20
                    topMargin: tuxoff.height*0.30
                }
                MouseArea {
                    id: off_area
                    visible: false
                    anchors.fill: off
                    onClicked: {
                        tuxoff.visible= false
                        tuxon.visible= true
                        Activity.win()
                    }
                }
            }
        }

        Image {
            id: tuxon
            source: activity.url + "lightson.svg"
            height: parent.height*0.2
            width: parent.width*0.15
            anchors {
                bottom: parent.bottom
                right: parent.right
                bottomMargin: parent.height* 0.3
                rightMargin: parent.width*0.02
            }
            Image {
                id: on
                source: activity.url + "on.svg"
                sourceSize.height: parent.height*0.20
                sourceSize.width: parent.height*0.20
                anchors {
                    right: tuxon.right
                    top: tuxon.top
                    rightMargin: tuxon.width*0.20
                    topMargin: tuxon.height*0.30
                }
                MouseArea {
                    anchors.fill: on
                    onClicked: {
                        tuxoff.visible= true
                        tuxon.visible= false
                    }
                }
            }
            visible: false
        }

        function initiate() {
            unload()
            reload()
        }

        Loader {
            id: hydro
            anchors.fill: parent
        }

        Loader {
            id: wind
            anchors.fill: parent
        }

        Loader {
            id: solar
            anchors.fill: parent
        }

        function unload( )
        {
            stepdownvoltage.text= qsTr("0")
            stepdownwire.visible= false
            resident_area.visible= false
            off_area.visible= false
            residenton.visible= false
            tuxon.visible= false
            residentoff.visible= true
            residentlights.visible= false
            wind.source = ""
            hydro.source =""
            solar.source= ""
        }

        function reload() {
            if(Activity.currentLevel == 0) {
                hydro.source = "Hydro.qml"
            }
            if(Activity.currentLevel == 1) {
                wind.source = "Wind.qml"
                hydro.source = "Hydro.qml"
            }
            if(Activity.currentLevel == 2) {
                solar.source = "Solar.qml"
                wind.source = "Wind.qml"
                hydro.source = "Hydro.qml"
            }
        }

        function power() {
            if(Activity.currentLevel == 0 && Activity.count == 1) {
                stepdownvoltage.text= qsTr("400")
                stepdownwire.visible= true
                resident_area.visible= true
                off_area.visible= true
            }
            if(Activity.currentLevel == 1 && Activity.count == 2) {
                stepdownvoltage.text= qsTr("400")
                stepdownwire.visible= true
                resident_area.visible= true
                off_area.visible= true
            }
            if(Activity.currentLevel == 2 && Activity.count == 3) {
                stepdownvoltage.text= qsTr("400")
                stepdownwire.visible= true
                resident_area.visible= true
                off_area.visible= true
            }
        }

        onStart: { Activity.start(items) }
        onStop: { Activity.stop() }

        DialogHelp {
            id: dialogHelp
            onClose: home()
        }

        Bar {
            id: bar
            content: BarEnumContent { value: help | home | level | reload }
            onHelpClicked: {
                displayDialog(dialogHelp)
            }
            onPreviousLevelClicked: Activity.previousLevel()
            onNextLevelClicked: Activity.nextLevel()
            onHomeClicked: activity.home()
            onReloadClicked: Activity.initLevel()
        }

        Bonus {
            id: bonus
            Component.onCompleted: win.connect(Activity.nextLevel)
        }
    }
}
