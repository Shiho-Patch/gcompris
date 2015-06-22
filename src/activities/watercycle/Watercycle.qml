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
import "watercycle_text.js" as Dataset

ActivityBase {
    id: activity

    onStart: focus = true
    onStop: {}

    property int  oldWidth: width
    onWidthChanged: {
        oldWidth: width
    }

    property int oldHeight: height
    onHeightChanged: {
        oldHeight: height
    }



    pageComponent: Image {
        id: background
        source:"resource/background.svg"
        anchors.fill: parent

        signal start
        signal stop

        QtObject {
            id: items
            property Item main: activity.main
            property alias background: background
            property alias bar: bar
            property int count: 0
            property alias bonus: bonus
            property alias trigger: trigger
            property var dataset: Dataset.dataset
            property GCAudio audioEffects: activity.audioEffects
        }

        IntroMessage {
            id: message

            intro: [""+
                qsTr(" The Water Cycle (also known as the hydrologic cycle) is the journey water takes "
                     +" as it circulates from the land to the sky and back again. "
                     +" The Sun's heat provides energy to evaporate water from water bodies like oceans. ") ,
                qsTr(" Plants also lose water to the air through transpiration.The water vapor eventually, "
                     +" cools forming tiny droplets in clouds.When the clouds meet cool air over land , "
                     +" precipitation is triggered and fall down as rain. ") ,
                qsTr(" Some of the  water is trapped between rock or clay layers,called groundwater. "
                     +" But most of the water flows as runoff, eventually returning to the seas via rivers. "),
                qsTr(" Your goal is to complete water cycle before Tux reaches home. "
                     +" Click on the different components which make up the Water Cycle. "
                     +" First click on sun,then cloud ,then motor near the river and "
                     +" at last regulate the switch to provide water to Tux's bathroom. "),
                qsTr(" There is text guide to help you in understanding the course of water cycle. "
                     +" Learn and Enjoy. ")
            ]
            anchors {
                top: parent.top
                topMargin: 10
                right: parent.right
                rightMargin: 5
                left: parent.left
                leftMargin: 5
            }

            z: 20
        }

        Timer {
            id: trigger
            onTriggered: {
                anim.running = true
                info.visible = true
                sun_area.visible = true
            }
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
            x:0
            z:20

            NumberAnimation on x {
                id: anim
                running: false
                to: root.width - tuxboat.width
                duration: 15000
                onRunningChanged: {
                    if(!anim.running)
                    {
                        tuxboat.opacity = 0
                        tuxparked.opacity = 1
                        shower.visible = true
                        tuxoff.visible = true
                    }
                }
            }
        }


        Image {
            id: tuxparked
            source: "resource/boat_parked.svg"
            sourceSize.width: parent.width*0.15
            sourceSize.height: parent.height*0.15
            opacity: 0
            anchors {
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
                topMargin: parent.height*0.30
            }

            MouseArea{
                id: sun_area
                visible: false
                anchors.fill: sun
                onClicked: {
                    sun_info.running = true
                    background.state = "up"
                    sun.anchors.top = undefined
                    sun.anchors.left = undefined
                    vapor.anchors.top = undefined
                    vapor.anchors.left = undefined
                    cloud.anchors.top = undefined
                    cloud.anchors.left = undefined
                }
            }
        }



        SequentialAnimation  {
            id: sun_info
            running: false

            ScriptAction {
                script: background.next()
            }

            PauseAnimation {
                duration: 3000
            }

            ScriptAction {
                script: background.next()
            }

            PauseAnimation {
                duration: 5000
            }

            ScriptAction {
                script: background.next()
            }

            onRunningChanged: {
                if(!sun_info.running)
                {
                    cloud_area.visible = true
                }
            }
        }


        Image {
            id: mask
            source: "resource/mask.svg"
            width: parent.width*0.1
            height: parent.height*0.1
            anchors{
                left: parent.left
                top: cloud.bottom
                leftMargin: parent.width*0.03
                topMargin: parent.height*0.28
            }
        }

        Image {
            id: vapor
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

        }

        Image {
            id: cloud
            opacity: 0
            source: "resource/cloud.svg"
            height: sun.height
            width: sun.width*3
            anchors {
                left: parent.left
                top: parent.top
                leftMargin: 0.05*parent.width
            }
            MouseArea {
                id: cloud_area
                visible: false
                anchors.fill: cloud
                onClicked: {
                    sun_area.visible = false
                    cloud_area.visible = false
                    rain.visible = true
                    river.visible = true
                    cloud_info.running = true
                }
            }
            Image {
                id: rain
                source: "resource/rain.svg"
                height:cloud.height*2
                width: cloud.width
                anchors {
                    top: cloud.bottom
                }
                visible: false
            }
        }

        SequentialAnimation{
            id: cloud_info
            running: false
            ScriptAction {
                script: background.next()
            }
            onRunningChanged: {
                if(!cloud_info.running)
                {
                    motor_area.visible = true
                }
            }
        }


        Image {
            id: river
            source: "resource/river.svg"
            height: parent.height*0.745
            width: parent.width*0.46
            anchors {
                top: parent.top
                left: parent.left
                topMargin: parent.height*0.175
                leftMargin: parent.width*0.250
            }
            visible: false
        }

        Image {
            id: motor
            source: "resource/motor.svg"
            height: parent.width*0.05
            width: parent.width*0.05
            anchors {
                top: parent.top
                left: parent.left
                leftMargin: parent.width*0.41
                topMargin: parent.height*0.35
            }
            MouseArea {
                id: motor_area
                visible: false
                anchors.fill: motor
                onClicked: {
                    motor_info.running = true
                    motor_area.visible = false
                    fillwater.opacity = 1
                    towerfull.visible = true
                    tower.visible = false
                    shower_area.visible = true
                }
            }
        }

        SequentialAnimation{
            id: motor_info
            running: false
            ScriptAction {
                script: background.next()
            }

            onRunningChanged: {
                if(!motor_info.running && fillwater.opacity == 1)
                {
                    motor_area.visible = false
                }
            }
        }

        Image {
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
            visible: true
        }

        Image {
            id: towerfull
            source: "resource/watertowerfill.svg"
            height: parent.height*0.08
            width: motor.height
            anchors {
                top: parent.top
                right: parent.right
                topMargin: parent.height*0.27
                rightMargin: parent.width*0.18
            }
            visible: false
        }


        Image {
            id: shower
            source: "resource/shower.svg"
            height: parent.height*0.2
            width: parent.width*0.15
            anchors {
                bottom: parent.bottom
                right: parent.right
                bottomMargin: parent.height* 0.32
                rightMargin: parent.width*0.012
            }

        }

        Image {
            id: tuxoff
            source:"resource/tuxoff.svg"
            height: shower.height*0.4
            width: shower.width*0.2
            anchors {
                horizontalCenter: shower.horizontalCenter
                verticalCenter: shower.verticalCenter
                verticalCenterOffset: shower.height*0.1
                horizontalCenterOffset: -shower.width*0.05
            }
            visible: false
        }

        Image {
            id: tuxbath
            source: "resource/tuxbath.svg"
            height: shower.height*0.5
            width: shower.width*0.3
            anchors {
                horizontalCenter: shower.horizontalCenter
                verticalCenter: shower.verticalCenter
                verticalCenterOffset: shower.height*0.1
                horizontalCenterOffset: -shower.width*0.05
            }
            visible: false
        }

        Image {
            id: showerhot
            source: "resource/showerhot.svg"
            anchors {
                right: shower.right
                top: shower.top
                rightMargin: shower.width*0.15
                topMargin: shower.height*0.25
            }
            MouseArea {
                anchors.fill: showerhot
                onClicked: {
                    showerhot.visible = false
                    showercold.visible = true
                    tuxoff.visible = true
                    tuxbath.visible = false
                }
            }
            visible: false
        }

        Image {
            id: showercold
            source: "resource/showercold.svg"
            anchors {
                right: shower.right
                top: shower.top
                rightMargin: shower.width*0.15
                topMargin: shower.height*0.25
            }
            MouseArea {
                id: shower_area
                visible: false
                anchors.fill: showercold
                onClicked: {
                    shower_info.running = true
                    showerhot.visible = true
                    showercold.visible = false
                    tuxoff.visible = false
                    tuxbath.visible = true
                    towerfull.visible = false
                    tower.visible = true
                }
            }
            visible: true
        }


        SequentialAnimation{
            id: shower_info
            running: false
            ScriptAction {
                script: background.next()
            }
            PauseAnimation {
                duration: 200
            }

            ScriptAction {
                script:cyclecomplete()
            }

            PauseAnimation {
                duration: 10000
            }

            ScriptAction {
                script: background.next()
            }
            onRunningChanged: {
                if(!shower_info.running)
                {
                    waste_area.visible = true
                    shower_area.visible = true
                }
            }
        }


        Image {
            id: resident
            source: "resource/resident.svg"
            height: parent.height*0.25
            width: parent.width*0.40
            anchors {
                bottom: parent.bottom
                right: parent.right
                rightMargin: parent.width*0.18
                bottomMargin: parent.height*0.33
            }
        }

        Image {
            id:fillwater
            source: "resource/fillwater.svg"
            height: parent.height*0.2
            width: parent.width*0.4
            anchors {
                right: parent.right
                top: tower.bottom
                rightMargin: parent.width*0.15
            }
            opacity: 0.1
        }

        Image {
            id:wastewater
            source: "resource/waste.svg"
            height: parent.height*0.1
            width: parent.width*0.35
            anchors {
                bottom: waste.top
                right: parent.right
                rightMargin: parent.width*0.12
            }
            opacity: 0.1
        }

        Image {
            id: waste
            source: "resource/wastewater.svg"
            height: motor.height*2
            width:  motor.width*2
            anchors {
                bottom: parent.bottom
                right: parent.right
                rightMargin: parent.width*0.23
                bottomMargin: parent.height*0.10
            }
            MouseArea {
                id: waste_area
                visible: false
                anchors.fill: waste
                onClicked: {
                    waste_info.running = true
                    waste_area.visible = false
                    wastewater.opacity = 1
                }
            }
        }

        SequentialAnimation{
            id: waste_info
            running: false
            ScriptAction {
                script: background.next()
            }

            PauseAnimation {
                duration: 10000
            }
            ScriptAction {
                script: background.next()
            }

        }





        states: [ State {
                name:"up"
                AnchorChanges {
                    target: sun
                    anchors {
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

                AnchorChanges {
                    target:vapor
                    anchors {
                        left: parent.left
                        top: parent.top
                    }
                }
                PropertyChanges {
                    target: vapor
                    opacity: 1
                    anchors {
                        leftMargin: parent.width*0.05
                        topMargin: parent.height*0.10
                    }
                }
                AnchorChanges {
                    target: cloud
                    anchors {
                        top: parent.top
                        left: parent.left
                    }
                }
                PropertyChanges {
                    target: cloud
                    opacity: 1
                    anchors {
                        leftMargin: parent.width*0.35
                    }
                }
            }
        ]

        transitions: [
            Transition {
                to: "up"
                SequentialAnimation {

                    AnchorAnimation {
                        targets: sun
                        duration: 3000

                    }
                    NumberAnimation {
                        target: vapor
                        property: "opacity"
                        duration:100
                    }

                    AnchorAnimation {
                        targets: vapor
                        loops: 5
                        duration: 1000
                    }
                    NumberAnimation {
                        target: cloud
                        property: "opacity"
                        duration: 100
                    }
                    AnchorAnimation {
                        targets: cloud
                        duration: 3000
                    }

                }
            }
        ]

        GCText {
            id: info
            visible: false
            fontSize: smallSize
            font.weight: Font.DemiBold
            horizontalAlignment: Text.AlignHCenter
            anchors {
                top: parent.top
                topMargin: 10 *ApplicationInfo.ratio
                right: parent.right
                rightMargin: 5 * ApplicationInfo.ratio
                left: parent.left
                leftMargin: parent.width*0.50
            }
            width: parent.width
            wrapMode: Text.WordWrap
            text: items.dataset[items.count].text
        }

        //functions to check the sequence of the events occuring.

        function next() {
            if(items.count <= items.dataset.length - 1)
            {
                items.count++
            }
            else {
                items.bonus.good("smiley")
            }
        }

        function cyclecomplete(){
            items.bonus.good("smiley")
        }




        Component.onCompleted: {
            activity.start.connect(start)
            activity.stop.connect(stop)
        }


        DialogHelp {
            id: dialogHelp
            onClose: home()
        }

        Bar {
            id: bar
            content: BarEnumContent { value: help | home }
            onHelpClicked: {
                displayDialog(dialogHelp)
            }
            onHomeClicked: activity.home()
        }

        Bonus {
            id:bonus
        }
    }
}
