/* Copyright (c) 2012, 2013  BlackBerry Limited.
 * 
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 * 
 * http://www.apache.org/licenses/LICENSE-2.0
 * 
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import bb.cascades 1.0

Container {
    property variant  bkgnd : Color.Blue
    property int  color : 0//xFFFFFF
    property bool checked: false


    preferredWidth: 128.0
    preferredHeight: 128.0

    leftPadding: 10.0
    topPadding: 10.0
    rightPadding: 10.0
    bottomPadding: 10.0
    layout: DockLayout {

    }
    background: Color.create("#" + color.toString(16))


    onTouch: {
        if (event.isDown()) {
            // 允许由未选中进入选中状态
            if(!checked)
                checked = true;
        }
    }
    minWidth: 64.0
    minHeight: 64.0
    ImageView {
        imageSource: "asset:///img/ic_round_check.png"
        horizontalAlignment: HorizontalAlignment.Right
        verticalAlignment: VerticalAlignment.Bottom
        preferredWidth: 42.0
        preferredHeight: 42.0
        visible: checked

    }

}