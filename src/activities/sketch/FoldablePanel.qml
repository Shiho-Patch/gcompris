/* GCompris - Sketch.qml
 *
 * SPDX-FileCopyrightText: 2024 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import GCompris 1.0

import "../../core"
import "qrc:/gcompris/src/core/core.js" as Core

Rectangle {
    id: foldablePanel

    color: items.panelColor
    width: items.panelHandleWidth
    height: items.panelHandleHeight
    border.color: items.panelBorderColor

    property real handleOffset
    property string icon1Source: ""
    property string icon2Source: ""
    property bool isOpen: false

    function toggleOpen() {
        foldablePanel.isOpen = !foldablePanel.isOpen
        if(foldablePanel.isOpen) {
            items.openPanel = foldablePanel
            if(items.isHorizontalLayout) {
                openAnimationX.start()
            } else {
                openAnimationY.start()
            }
        } else {
            items.openPanel = null
            if(items.isHorizontalLayout) {
                closeAnimationX.start()
            } else {
                closeAnimationY.start()
            }
        }
    }

    Rectangle {
        id: handle
        z: -1
        width: items.panelHandleWidth
        height: items.panelHandleHeight
        radius: items.baseMargins
        color: items.panelColor
        border.color: items.panelBorderColor

        Grid {
            x: items.baseMargins
            y: items.panelGridY
            spacing: items.baseMargins
            columns: items.panelHandleColumns
            rows: items.panelHandleRows

            Image {
                id: icon1
                source: foldablePanel.icon1Source
                height: items.buttonsSize
                width: items.buttonsSize
                sourceSize.width: items.buttonsSize
                sourceSize.height: items.buttonsSize
            }

            Image {
                id: icon2
                source: foldablePanel.icon2Source
                height: items.buttonsSize
                width: items.buttonsSize
                sourceSize.width: items.buttonsSize
                sourceSize.height: items.buttonsSize
            }
        }

        MouseArea {
            anchors.fill: parent
            enabled: items.openPanel == null || foldablePanel.isOpen
            onClicked: {
                    foldablePanel.toggleOpen()
            }
        }
    }

    Rectangle {
        id: borderMask
        color: items.panelColor
    }

    NumberAnimation {
        id: openAnimationX
        target: foldablePanel
        property: "x"
        to: background.width - foldablePanel.width
        duration: 200
        easing.type: Easing.InOutQuad
        onStarted: {
            foldablePanel.z = 10
            items.scrollSound.play()
        }
    }

    NumberAnimation {
        id: closeAnimationX
        target: foldablePanel
        property: "x"
        to: background.width
        duration: 200
        easing.type: Easing.InOutQuad
        onStarted: {
            items.scrollSound.play()
        }
        onStopped: {
            foldablePanel.z = 0
        }
    }

    NumberAnimation {
        id: openAnimationY
        target: foldablePanel
        property: "y"
        to: 0
        duration: 200
        easing.type: Easing.InOutQuad
        onStarted: {
            foldablePanel.z = 10
            items.scrollSound.play()
        }
    }

    NumberAnimation {
        id: closeAnimationY
        target: foldablePanel
        property: "y"
        to: -foldablePanel.height
        duration: 200
        easing.type: Easing.InOutQuad
        onStarted: {
            items.scrollSound.play()
        }
        onStopped: {
            foldablePanel.z = 0
        }
    }

    states: [
        State {
            name: "horizontalLayout"
            when: items.isHorizontalLayout
            PropertyChanges {
                foldablePanel.width: background.width * 0.7
                foldablePanel.height: layoutArea.height
                foldablePanel.x: background.width
                foldablePanel.y: 0
                handle.anchors.topMargin: foldablePanel.handleOffset
                handle.anchors.rightMargin: -items.baseMargins
                handle.anchors.leftMargin: 0
                borderMask.width: foldablePanel.border.width
                borderMask.height: handle.height - 2 * foldablePanel.border.width
            }
            AnchorChanges {
                target: handle
                anchors.top: foldablePanel.top
                anchors.right: foldablePanel.left
                anchors.left: undefined
            }
            AnchorChanges {
                target: borderMask
                anchors.horizontalCenter: undefined
                anchors.verticalCenter: handle.verticalCenter
                anchors.left: foldablePanel.left
                anchors.bottom: undefined
            }
        },
        State {
            name: "verticalLayout"
            when: !items.isHorizontalLayout
            PropertyChanges {
                foldablePanel.width: background.width
                foldablePanel.height: background.height * 0.6
                foldablePanel.x: 0
                foldablePanel.y: -foldablePanel.height
                handle.anchors.topMargin: -items.baseMargins
                handle.anchors.rightMargin: 0
                handle.anchors.leftMargin: foldablePanel.handleOffset
                borderMask.width: handle.width - 2 * foldablePanel.border.width
                borderMask.height: foldablePanel.border.width
            }
            AnchorChanges {
                target: handle
                anchors.top: foldablePanel.bottom
                anchors.right: undefined
                anchors.left: foldablePanel.left

            }
            AnchorChanges {
                target: borderMask
                anchors.horizontalCenter: handle.horizontalCenter
                anchors.verticalCenter: undefined
                anchors.left: undefined
                anchors.bottom: foldablePanel.bottom
            }
        }
    ]

}
