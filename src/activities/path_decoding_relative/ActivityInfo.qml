/* GCompris - ActivityInfo.qml
 *
 * SPDX-FileCopyrightText: 2021 Harsh Kumar <hadron43@yahoo.com>
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import GCompris 1.0

ActivityInfo {
  name: "path_decoding_relative/PathDecodingRelative.qml"
  difficulty: 1
  icon: "path_decoding_relative/path_decoding_relative.svg"
  author: "Harsh Kumar &lt;hadron43@yahoo.com&gt;"
  //: Activity title
  title: qsTr("Path Decoding Relative")
  //: Help title
  description: qsTr("Help Tux to reach the target.")
  //intro: "Click on the grid blocks to help Tux move ahead and reach the target."
  //: Help goal
  goal: ""
  //: Help prerequisite
  prerequisite: ""
  //: Help manual
  manual: qsTr("Click on the grid blocks to move Tux to help him reach the target. There can be multiple paths to reach the target, however instructions corresponding to the correct path are indicated in the right pane, which Tux must follow.") + "<br><br>" +
          qsTr("The instructions are relative, and do depend on the current direction of Tux.")
  credit: ""
  section: "fun maze"
  createdInVersion: 20000
  levels: "1,2,3,4"
}
