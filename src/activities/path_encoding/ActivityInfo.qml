/* GCompris - ActivityInfo.qml
 *
 * SPDX-FileCopyrightText: 2021 Harsh Kumar <hadron43@yahoo.com>
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import GCompris 1.0

ActivityInfo {
  name: "path_encoding/PathEncoding.qml"
  difficulty: 1
  icon: "path_encoding/path_encoding.svg"
  author: "Harsh Kumar &lt;hadron43@yahoo.com&gt;"
  //: Activity title
  title: qsTr("Path Encoding")
  //: Help title
  description: qsTr("Help Tux to reach the target.")
  //intro: "Use the arrow keys to help Tux reach the target."
  //: Help goal
  goal: ""
  //: Help prerequisite
  prerequisite: ""
  //: Help manual
  manual: qsTr("Use the arrow keys or the on screen buttons to give instructions to Tux to help him reach the target, via the path marked on the grid.") + "<br><br>" +
          qsTr("The instructions are absolute, and do not depend on the current direction of Tux.") + "<br><br>" +
          qsTr("<b>Keyboard controls:</b>") + ("<ul><li>") +
          qsTr("Arrows: navigate") + ("</li></ul>")
  credit: ""
  section: "fun maze"
  createdInVersion: 20000
  levels: "1,2,3,4"
}
