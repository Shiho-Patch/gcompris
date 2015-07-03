/* GCompris - wind.qml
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
import "hydroelectric.js" as Activity

Item {
    id: wind

    Image {
        id: cloud_quiet
        opacity: 1
        source: activity.url + "wind/cloud_quiet.svg"
        sourceSize.width: parent.width * 0.20
        sourceSize.height: parent.height*0.10
        anchors {
            right: parent.right
            top: parent.top
            rightMargin: 0.05*parent.width
        }
        MouseArea {
            anchors.fill: cloud_quiet
            onClicked: {
                cloud_fury.opacity= 1
                cloud_quiet.visible= false
                wind_anim.running= true
                wind_transformer_area.visible= true
            }
        }
    }

    Image {
        id: cloud_fury
        opacity: 0
        source: activity.url + "wind/cloud_fury.svg"
        sourceSize.width: parent.width * 0.20
        sourceSize.height: parent.height*0.10
        anchors {
            right: parent.right
            top: parent.top
            rightMargin: 0.05*parent.width
        }
    }

    Image {
        id: wind_transformer
        source: activity.url + "transformer.svg"
        sourceSize.width: parent.width*0.035
        height: parent.height*0.06
        anchors {
            top: parent.top
            right: parent.right
            topMargin: parent.height*0.2
            rightMargin: parent.width*0.18
        }
        MouseArea {
            id: wind_transformer_area
            anchors.fill: wind_transformer
            visible: false
            onClicked: {
                wind_poweroff.opacity= 0
                wind_poweron.opacity= 1
                wind_transformer_area.visible= false
                Activity.activate_power()
            }
        }
    }

    Image {
        id: wind_poweroff
        source: activity.url + "wind/windpoweroff.svg"
        sourceSize.width: parent.width
        sourceSize.height: parent.height
        anchors.fill: parent
        opacity: 1
    }

    Image {
        id: wind_poweron
        source: activity.url + "wind/windpoweron.svg"
        sourceSize.width: parent.width
        sourceSize.height: parent.height
        anchors.fill: parent
        opacity: 0
    }

    Image {
        id:turbine1
        source: activity.url + "wind/turbine1.svg"
        opacity: 1
        sourceSize.width: parent.width*0.15
        height: parent.height*0.15
        anchors {
            top: parent.top
            right: parent.right
            topMargin: parent.height*0.13
            rightMargin: parent.width*0.03
        }
    }


    Image {
        id:turbine2
        source: activity.url + "wind/turbine2.svg"
        opacity: 0
        sourceSize.width: parent.width*0.15
        height: parent.height*0.15
        anchors {
            top: parent.top
            right: parent.right
            topMargin: parent.height*0.13
            rightMargin: parent.width*0.03
        }
    }


    SequentialAnimation {
        id: wind_anim
        running: false
        loops: Animation.Infinite

        PropertyAnimation {
            target:turbine1
            property: "opacity"
            to: 1
        }


        PropertyAnimation {
            target:turbine2
            property: "opacity"
            to: 1
        }
    }
}
