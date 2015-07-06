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


        Rectangle {
            id: check
            visible: false
            width: 500 * ApplicationInfo.ratio
            height: 350 * ApplicationInfo.ratio
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            z: 3
            border.width: 2
            radius: 5
            color: "#00d635"

            GCText {
                id: warning
                anchors.fill: parent
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: qsTr( "It is not possible to consume more electricity "+
                           "than what is produced. This is a key limitation in the "+
                           "distribution of electricity, with minor exceptions, "+
                           "electrical energy cannot be stored, and therefore it "+
                           "must be generated as it is needed. A sophisticated "+
                           "system of control is therefore required to ensure electric "+
                           "generation very closely matches the demand. If supply and demand "+
                           "are not in balance, generation plants and transmission equipment "+
                           "can shut down which, in the worst cases, can lead to a major "+
                           "regional blackout.")
                fontSizeMode: Text.Fit
                minimumPointSize: 10
                fontSize: 20
                wrapMode: Text.WordWrap
            }

            Behavior on opacity {
                NumberAnimation {
                    duration: 200
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: check.visible= false
            }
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
                    power()
                    if( Activity.power > 0 ) {
                        stepdownwire.visible= true
                    }
                    else {
                        stepdownwire.visible= false
                    }
                }
            }
        }

        Rectangle{
            width: pow.width*1.5
            height: pow.height*1.1
            border.color: "black"
            radius :5
            color:"yellow"
            anchors {
                top: stepdown.top
                right: stepdown.left
                leftMargin: parent.width*0.05
                topMargin: parent.height*0.05
            }
            Text {
                id: pow
                anchors.centerIn: parent
            }
        }

        Rectangle{
            width: stepdown_info.width*1.5
            height: stepdown_info.height*1.1
            border.color: "black"
            radius :5
            color:"red"
            anchors {
                top: stepdown.top
                left: stepdown.right
            }
            Text {
                id: stepdown_info
                anchors.centerIn: parent
            }
        }

        Image {
            id: stepdownwire
            source: activity.url + "hydroelectric/stepdown.svg"
            sourceSize.width: parent.width
            anchors.fill: parent
            visible: false
        }

        Image {
            id: residentsmalloff
            visible: false
            source: activity.url + "off.svg"
            sourceSize.height: parent.height*0.03
            sourceSize.width: parent.height*0.03
            anchors {
                left: parent.left
                top: parent.top
                leftMargin: parent.width*0.55
                topMargin: parent.height*0.65
            }
            MouseArea {
                id: small_area
                visible: false
                anchors.fill: residentsmalloff
                onClicked: {
                    if( Activity.power >= 300 && stepdownwire.visible == true) {
                        Activity.add(-300)
                        resident_smalllights.visible= true
                        residentsmalloff.visible= false
                        residentsmallon.visible= true
                        Activity.consume(300)
                        stepdown_info.text = Activity.count.toString()
                        checkbonus()
                    }
                    else {
                        if(stepdownwire.visible == true)
                        {
                            check.visible= true
                        }
                    }
                }
            }
        }


        Image {
            id: residentsmallon
            visible: false
            source: activity.url + "on.svg"
            sourceSize.height: parent.height*0.03
            sourceSize.width: parent.height*0.03
            anchors {
                left: parent.left
                top: parent.top
                leftMargin: parent.width*0.55
                topMargin: parent.height*0.65
            }
            MouseArea {
                anchors.fill: residentsmallon
                onClicked: {
                    Activity.add(300)
                    Activity.consume(-300)
                    resident_smalllights.visible= false
                    residentsmallon.visible= false
                    residentsmalloff.visible= true
                    stepdown_info.text = Activity.count.toString()
                }
            }
        }



        Image {
            id: residentbigoff
            visible: false
            source: activity.url + "off.svg"
            sourceSize.height: parent.height*0.03
            sourceSize.width: parent.height*0.03
            anchors {
                left: parent.left
                top: parent.top
                leftMargin: parent.width*0.60
                topMargin: parent.height*0.65
            }
            MouseArea {
                id: big_area
                visible: false
                anchors.fill: residentbigoff
                onClicked: {
                    if( Activity.power >= 600 && stepdownwire.visible == true) {
                        Activity.add(-600)
                        resident_biglights.visible= true
                        residentbigoff.visible= false
                        residentbigon.visible= true
                        Activity.consume(600)
                        stepdown_info.text = Activity.count.toString()
                        checkbonus()
                    }
                    else {
                        if(stepdownwire.visible == true)
                        {
                            check.visible= true
                        }
                    }
                }
            }
        }

        Image {
            id: residentbigon
            visible: false
            source: activity.url + "on.svg"
            sourceSize.height: parent.height*0.03
            sourceSize.width: parent.height*0.03
            anchors {
                left: parent.left
                top: parent.top
                leftMargin: parent.width*0.60
                topMargin: parent.height*0.65
            }
            MouseArea {
                anchors.fill: residentbigon
                onClicked: {
                    Activity.add(600)
                    Activity.consume(-600)
                    residentbigon.visible= false
                    residentbigoff.visible= true
                    resident_biglights.visible= false
                    stepdown_info.text = Activity.count.toString()
                }
            }
        }

        Image {
            id: resident_smalllights
            source: activity.url+ "resident_smallon.svg"
            sourceSize.width: parent.width
            sourceSize.height: parent.height
            anchors.fill: parent
            visible: false
        }


        Image {
            id: resident_biglights
            source: activity.url+ "resident_bigon.svg"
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
                        if( Activity.power >= 100 && stepdownwire.visible == true) {
                            Activity.add(-100)
                            tuxon.visible= true
                            tuxoff.visible= false
                            Activity.consume(100)
                            stepdown_info.text = Activity.count.toString()
                            checkbonus()
                        }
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
                        Activity.add(100)
                        Activity.consume(-100)
                        tuxon.visible= false
                        tuxoff.visible= true
                        stepdown_info.text = Activity.count.toString()
                    }
                }
            }
            visible: false
        }

        function initiate() {
            unload()
            reload()
            power()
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
            pow.text =qsTr("0")
            stepdown_info.text= qsTr("0")
            stepdownwire.visible= false
            off_area.visible= false
            small_area.visible= false
            big_area.visible= false
            tuxon.visible= false
            tuxoff.visible= false
            residentsmalloff.visible= false
            residentsmallon.visible= false
            residentbigoff.visible= false
            residentbigon.visible= false
            resident_smalllights.visible= false
            resident_biglights.visible= false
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
                residentsmalloff.visible= true

            }
            if(Activity.currentLevel == 2) {
                solar.source = "Solar.qml"
                wind.source = "Wind.qml"
                hydro.source = "Hydro.qml"
                residentsmalloff.visible= true
                residentbigoff.visible= true
            }
        }

        function power() {
            if(Activity.currentLevel == 0 && Activity.power >= 0 ) {
                off_area.visible = true
            }
            if(Activity.currentLevel == 1 && Activity.power >= 0) {
                off_area.visible= true
                small_area.visible= true
            }
            if(Activity.currentLevel == 2 && Activity.count >= 0 ) {
                off_area.visible= true
                small_area.visible= true
                big_area.visible= true
            }
        }

        function tux() {
            Activity.add(100)
            Activity.consume(-100)
            tuxon.visible= false
            tuxoff.visible= true
            Activity.update()
            stepdown_info.text = Activity.count.toString()
        }

        function small() {
            resident_smalllights.visible= false
            residentsmalloff.visible= true
            residentsmallon.visible=false
            Activity.add(300)
            Activity.consume(-300)
            Activity.update()
            stepdown_info.text = Activity.count.toString()
        }

        function big() {
            resident_biglights.visible= false
            residentbigoff.visible= true
            residentbigon.visible= false
            Activity.add(600)
            Activity.consume(-600)
            Activity.update()
            stepdown_info.text = Activity.count.toString()
        }

        function reset() {
            if(Activity.currentLevel == 0 ) {
                stepdownwire.visible= false
                tux()
            }
            if(Activity.currentLevel == 1) {
                if(Activity.voltage == 0  && residentsmallon.visible == true && tuxon.visible == true)
                {
                    tux()
                    small()
                    stepdownwire.visible= false
                }
                if(Activity.voltage == 0  && residentsmallon.visible != true && tuxon.visible == true)
                {
                    tux()
                    stepdownwire.visible= false
                }
                if(Activity.voltage == 0  && residentsmallon.visible == true && tuxon.visible != true)
                {
                    small()
                    stepdownwire.visible= false
                }
                if(Activity.voltage == 100  && residentsmallon.visible == true )
                {
                    small()
                }
            }
            if(Activity.currentLevel == 2) {
                if(Activity.voltage == 0  && residentsmallon.visible == true && tuxon.visible == true && residentbigon.visible == true)
                {
                    tux()
                    small()
                    big()
                    stepdownwire.visible= false
                }
                if(Activity.voltage == 0  && residentsmallon.visible == true && tuxon.visible == true && residentbigon.visible != true)
                {
                    tux()
                    small()
                    stepdownwire.visible= false
                }
                if(Activity.voltage == 0  && residentsmallon.visible != true && tuxon.visible == true && residentbigon.visible != true)
                {
                    tux()
                    stepdownwire.visible= false
                }
                if (Activity.voltage == 100 && residentsmallon.visible == true && residentbigon.visible == true)
                {
                    small()
                    big()
                }
                if (Activity.voltage == 100 && residentsmallon.visible == true && residentbigon.visible != true)
                {
                    small()
                }
                if (Activity.voltage ==400 && residentbigon.visible == true)
                {
                    big()
                }
            }
        }

        function checkbonus() {
            if(Activity.currentLevel == 0 && tuxon.visible == true)
            {
                Activity.win()
            }
            if(Activity.currentLevel == 1 && tuxon.visible == true && residentsmallon.visible == true)
            {
                Activity.win()
            }
            if(Activity.currentLevel == 2 && tuxon.visible == true && residentbigon.visible == true && residentsmallon.visible == true)
            {
                Activity.win()
            }
        }

        onStart: { Activity.start(items,pow) }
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
