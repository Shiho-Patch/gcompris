/* GCompris - watercycle.qml
 *
 * Copyright (C) 2015 Sagar Chand Agarwal <atomsagar@gmail.com>
 *
 * Authors:
 *   Bruno Coudoin <bruno.coudoin@gcompris.net>(GTK+ version)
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
import "."
import "watercycle.js" as Activity

ActivityBase {
    id: activity

    onStart: focus = true
    onStop: {}

    pageComponent: Image {
        id: background
        source: "resource/background.svg"
        sourceSize.width: parent.width
        sourceSize.height: parent.height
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
            property alias tux: tux
            property alias bar: bar
        }

        onStart: Activity.start(items,message)
        onStop: Activity.stop()

        Message {
            id: message
            z: 20
            anchors {
                top: parent.top
                topMargin: 10
                right: parent.right
                rightMargin: 5
                left: parent.left
                leftMargin: 5
            }
        }

        Timer{
            id:tux
            onTriggered: anim.running=true
        }

        Image {
            id: tuxboat
            opacity: 1
            source:"resource/boat.svg"
            sourceSize.width: root.width*0.15
            sourceSize.height: root.height*0.15
            anchors{
                bottom: parent.bottom
                bottomMargin: 15
            }
            x:20

            NumberAnimation on x{
                id: anim
                running: false
                to: root.width
                duration: 10000
                onRunningChanged: {
                    if(!anim.running)
                    {
                        tuxbath.opacity= 0
                        tuxparked.opacity=1
                        shower.visible=true
                        tuxoff.visible=true
                        check()
                    }
                }
            }
        }


        Image {
            id:tuxparked
            source:"resource/boat_parked.svg"
            sourceSize.width:Math.min(120 * ApplicationInfo.ratio , parent.width*0.15)
            sourceSize.height:Math.min(120 * ApplicationInfo.ratio , parent.height*0.15)
            opacity: 0
            anchors{
                right: parent.right
                bottom: parent.bottom
                bottomMargin: 20
            }
        }

        Image {
            id: sun
            source: "resource/sun.svg"
            width: background.width*0.05
            height: sun.width
            anchors {
                left: parent.left
                top: parent.top
                leftMargin: parent.width*0.05
                topMargin: parent.height*0.25
            }

            MouseArea{
                anchors.fill:sun
                onClicked:{
                    background.state="up"
                    sun.anchors.top=undefined
                    sun.anchors.left=undefined
                    vapor.anchors.top= undefined
                    vapor.anchors.left= undefined
                    cloud.anchors.top= undefined
                    cloud.anchors.left= undefined
                }
            }
            ToolTipArea{
                tip {
                    text: "Sun heats up water"
                    x: sun.width + 10
                    y: sun.height/2 - tip.height/2
                }
            }
        }


        Image {
            id: mask
            source: "resource/mask.svg"
            width: sun.width
            height: sun.height/2
            anchors{
                left: parent.left
                top: cloud.bottom
                leftMargin: parent.width*0.05
                topMargin: parent.height*0.20
            }
        }

        Image {
            id:vapor
            opacity: 0
            state: "vapor"
            source: "resource/vapor.svg"
            height: sun.height
            width: sun.width
            anchors {
                top: mask.bottom
                left: parent.left
                leftMargin: parent.width*0.05
            }

            ToolTipArea{
                tip {
                    text:qsTr( "Water vapors forms ")
                    x: vapor.width + 10
                    y: vapor.height/2 - tip.height/2
                }
            }
        }

        Image {
            id: cloud
            opacity: 0
            source: "resource/cloud.svg"
            height: sun.height
            width: sun.width*3
            anchors {
                left:parent.left
                top:parent.top
                leftMargin: 0.05*parent.width
            }
            MouseArea{
                anchors.fill: cloud
                onClicked:{
                    rain.visible= true
                    river.visible= true
                }
                ToolTipArea{
                    tip {
                        text:qsTr("Water vapor condense to form cloud")
                        x: cloud.width
                        y: cloud.height/2 - tip.height/2
                    }
                }
            }

            Image {
                id: rain
                source: "resource/rain.svg"
                height:cloud.height*2
                width: cloud.width
                anchors{
                    top: cloud.bottom
                }
                visible:false
            }
        }

        Image {
            id:river
            source: "resource/river.svg"
            height: parent.height*0.745
            width: parent.width*0.46
            anchors {
                top: parent.top
                left: parent.left
                topMargin:parent.height*0.175
                leftMargin: parent.width*0.250
            }
            visible:false
        }

        Image {
            id: motor
            source:"resource/motor.svg"
            height: parent.width*0.05
            width: parent.width*0.05
            anchors {
                top:parent.top
                left: parent.left
                leftMargin: parent.width*0.41
                topMargin: parent.height*0.35
            }
            MouseArea{
                anchors.fill:motor
                onClicked: {
                    check();

                }
            }
            ToolTipArea{
                tip {
                    text: qsTr("Power Station Motor")
                    x: motor.width + 10
                    y: motor.height/2 - tip.height/2
                }
            }
        }

        function check(){
            if(river.visible==true)
            {
                fillwater.opacity=true
            }
            if(fillwater.opacity==1 && tuxparked.opacity==1)
            {
                knob.visible=true
            }
        }

        Image{
            id: tower
            source: "resource/watertower.svg"
            height: parent.height*0.08
            width: motor.height
            anchors {
                top: parent.top
                right: parent.right
                topMargin: parent.height*0.27
                rightMargin: parent.width*0.18
            }
            ToolTipArea{
                tip {
                    text: qsTr("Water Supply Tower")
                    x: tower.width + 10
                    y: tower.height/2 - tip.height/2
                }
            }
        }

        Image {
            id: resident
            source:"resource/resident.svg"
            height:parent.height*0.25
            width: parent.width*0.40
            anchors {
                bottom:parent.bottom
                right:parent.right
                rightMargin: parent.width*0.18
                bottomMargin: parent.height*0.33
            }
        }

        Image {
            id: shower
            source:"resource/shower.svg"
            height:parent.height*0.2
            width: parent.width*0.15
            anchors{
                bottom: parent.bottom
                right: parent.right
                bottomMargin: parent.height* 0.32
                rightMargin: parent.width*0.012

            }
            Image {
                id:tuxoff
                source:"resource/tuxoff.svg"
                height: shower.height*0.4
                width: shower.width*0.2
                anchors {
                    horizontalCenter: shower.horizontalCenter
                    verticalCenter: shower.verticalCenter
                    verticalCenterOffset: shower.height*0.1
                    horizontalCenterOffset: -shower.width*0.05
                }
                visible:false
            }
            Image {
                id:tuxbath
                source:"resource/tuxbath.svg"
                height: shower.height*0.5
                width: shower.width*0.3
                anchors {
                    horizontalCenter: shower.horizontalCenter
                    verticalCenter: shower.verticalCenter
                    verticalCenterOffset: shower.height*0.1
                    horizontalCenterOffset: -shower.width*0.05
                }
                visible:false
            }
            visible:false
        }

        Rectangle {
            id: knob
            color:"white"
            radius: 10
            height: parent.height*0.05
            width: parent.width*0.05
            anchors{
                bottom:parent.bottom
                right:shower.left
                bottomMargin: parent.height*0.35
            }

            Image {
                id: showeroff
                source: "resource/showeroff.svg"
                anchors.horizontalCenter: knob.horizontalCenter
                anchors.verticalCenter: knob.verticalCenter
                MouseArea {
                    anchors.fill: showeroff
                    onClicked: {
                        tuxbath.visible=true
                        tuxoff.visible= false
                        showeron.visible= true
                        showeroff.visible= false
                        wastewater.opacity= 1
                    }
                }
                visible: true
            }
            Image {
                id:showeron
                source: "resource/showeron.svg"
                anchors.horizontalCenter: knob.horizontalCenter
                anchors.verticalCenter: knob.verticalCenter
                MouseArea {
                    anchors.fill: showeron
                    onClicked: {
                        tuxoff.visible= true
                        tuxbath.visible= false
                        showeron.visible= false
                        showeroff.visible= true
                    }
                }
                visible:false
            }
            visible: false
        }

        Image {
            id: waste
            source: "resource/wastewater.svg"
            height:motor.height*2
            width: motor.width*2
            anchors{
                bottom: parent.bottom
                right: parent.right
                rightMargin: parent.width*0.23
                bottomMargin: parent.height*0.10
            }

            ToolTipArea{
                tip {
                    text: qsTr("Waste Water Plant")
                    x: waste.width + 10
                    y: waste.height/2 - tip.height/2
                }
            }
        }

        Image {
            id:fillwater
            source: "resource/fillwater.svg"
            height: parent.height*0.2
            width :parent.width*0.4
            anchors{
                right: parent.right
                top: tower.bottom
                rightMargin: parent.width*0.15
            }
            opacity:0.1
            ToolTipArea{
                tip {
                    text:qsTr( "Drinking Water")
                    x: fillwater.width + 10
                    y: fillwater.height/2 - tip.height/2
                }
            }
        }

        Image {
            id:wastewater
            source: "resource/waste.svg"
            height: parent.height*0.1
            width: parent.width*0.35
            anchors {
                bottom:waste.top
                right:parent.right
                rightMargin: parent.width*0.12
            }
            opacity: 0.1
            ToolTipArea{
                tip {
                    text: qsTr("Waste Water")
                    x: wastewater.width + 10
                    y: wastewater.height/2 - tip.height/2
                }
            }
        }

        states: [ State{
                name:"up"
                AnchorChanges{
                    target: sun
                    anchors{
                        left: parent.left
                        top: parent.top
                    }
                }
                PropertyChanges {
                    target: sun
                    anchors
                    {
                        leftMargin: parent.width*0.05
                        topMargin: parent.height*0.05
                    }
                }

                AnchorChanges{
                    target:vapor
                    anchors{
                        left:parent.left
                        top:parent.top
                    }
                }
                PropertyChanges {
                    target: vapor
                    opacity:1
                    anchors {
                        leftMargin: parent.width*0.05
                        topMargin: parent.width*0.10
                    }
                }
                AnchorChanges{
                    target:cloud
                    anchors{
                        top:parent.top
                        left:parent.left
                    }
                }
                PropertyChanges {
                    target:cloud
                    opacity: 1
                    anchors{
                        leftMargin: parent.width*0.35
                    }
                }
            }
        ]

        transitions:[
            Transition {
                to:"up"
                SequentialAnimation {

                    AnchorAnimation {
                        targets: sun
                        duration:3000
                    }
                    NumberAnimation{
                        target: vapor
                        property:"opacity"
                        duration:100
                    }

                    AnchorAnimation {
                        targets: vapor
                        loops: 5
                        duration:1000
                    }
                    NumberAnimation {
                        target:cloud
                        property: "opacity"
                        duration:100
                    }
                    AnchorAnimation {
                        targets:cloud
                        duration:3000
                    }

                }
            }
        ]


        DialogHelp {
            id: dialogHelp
            onClose: home()
        }

        Bar {
            id: bar
            content: BarEnumContent { value: help | home  }
            onHelpClicked: {
                displayDialog(dialogHelp)
            }
            onHomeClicked: activity.home()
        }
    }
}
