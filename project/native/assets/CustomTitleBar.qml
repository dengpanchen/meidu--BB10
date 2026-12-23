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
import bb.device 1.0

Container {
    // 属性定义
    property alias text: idTitle.text // 中央标题

    property alias leftText: idLeftText.text // 左侧文字
    property alias leftImageSource: idLeftImage.imageSource // 左侧图标
    property alias leftEnabled: idLeftImage.enabled
    property alias leftImagePreferredWidth: idLeftImage.preferredWidth
    property alias leftImagePreferredHeight: idLeftImage.preferredHeight

    property alias rightText: idRightText.text // 右侧文字
    property alias rightImageSource: idRightImage.imageSource // 右侧图标
    property alias rightEnabled: idRightImage.enabled
    property alias rightImagePreferredWidth: idRightImage.preferredWidth
    property alias rightImagePreferredHeight: idRightImage.preferredHeight
    
    
    //信号（消息）
    signal leftClicked()
    signal rightClicked()
    signal centerClicked()


    // 布局
    horizontalAlignment: HorizontalAlignment.Fill
    background: Color.create("#3fa6e8")

    layout: DockLayout {
    }

    leftPadding: 20.0
    rightPadding: 20.0

    topPadding: 20.0
    bottomPadding: 20.0
    // 左侧
    Container {
        verticalAlignment: VerticalAlignment.Fill
        horizontalAlignment: HorizontalAlignment.Left

        layout: StackLayout {
            orientation: LayoutOrientation.LeftToRight

        }

        ImageView {
            id: idLeftImage
            imageSource: "asset:///img/ic_return.png"
            preferredWidth: 32
            preferredHeight: 48
            verticalAlignment: VerticalAlignment.Center

        }
        Label {
            id: idLeftText
            text: ""

            textStyle.color: leftEnabled ? Color.White : Color.LightGray
            textStyle.fontSize: FontSize.Small

            verticalAlignment: VerticalAlignment.Center
        }

        onTouch: {
            if (event.isUp() && leftEnabled) {
                leftClicked();
            }
        }
    }

    // 右侧
    Container {
        verticalAlignment: VerticalAlignment.Fill
        horizontalAlignment: HorizontalAlignment.Right

        layout: StackLayout {
            orientation: LayoutOrientation.RightToLeft

        }

        ImageView {
            id: idRightImage
            verticalAlignment: VerticalAlignment.Center

        }
        Label {
            id: idRightText
            text: ""

            textStyle.color: rightEnabled ? Color.White : Color.LightGray
            textStyle.fontSize: FontSize.Small

            verticalAlignment: VerticalAlignment.Center
        }

        onTouch: {
            if (event.isUp() && rightEnabled) {
                rightClicked();
            }
        }
    }

    Label {
        id: idTitle
        text: ""
        verticalAlignment: VerticalAlignment.Center
        horizontalAlignment: HorizontalAlignment.Center
        textStyle.color: Color.White
        textStyle.fontSize: FontSize.Large
        textStyle.fontWeight: FontWeight.Bold

        onTouch: {
            if (event.isUp()) {
                centerClicked();
            }
        }
    }

}