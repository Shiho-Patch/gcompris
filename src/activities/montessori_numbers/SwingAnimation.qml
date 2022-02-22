/* GCompris - SwingAnimation.qml
 *
 * Copyright (C) 2022 Bruno ANSELME <be.root@free.fr>
 *
 * Authors:
 *   Bruno ANSELME <be.root@free.fr> (Qt Quick native)
 *
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick 2.9
import GCompris 1.0

import "../../core"

SequentialAnimation {
    id: swing
    property int amplitude: 10
    property var target: undefined
    running: false
    loops: Animation.Infinite
    alwaysRunToEnd: true
    NumberAnimation {
        target: swing.target
        property: "rotation"
        from: 0; to: amplitude
        duration: 200
        easing.type: Easing.OutQuad
    }
    NumberAnimation {
        target: swing.target
        property: "rotation"
        from: amplitude; to: -amplitude
        duration: 400
        easing.type: Easing.InOutQuad
    }
    NumberAnimation {
        target: swing.target
        property: "rotation"
        from: -amplitude; to: 0
        duration: 200
        easing.type: Easing.InQuad
    }
}
