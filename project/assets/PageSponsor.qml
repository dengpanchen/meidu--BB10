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
import bb.system 1.0

import qapps.library 1.0

import "Common.js" as CommonJs

Page {
    property variant pgNaviPane: null

    titleBar: TitleBar {
        title: "额额"
    }
    Container { // 总体

        Container {
            leftPadding: 20.0
            topPadding: 20.0
            rightPadding: 20.0
            bottomPadding: 20.0 // 正文
            horizontalAlignment: HorizontalAlignment.Fill
            Label {
                text: "    这是一款免费软件，初衷是为被黑莓遗忘的中国莓友们谋福利。如果您有意赞助，"
                multiline: true
                textStyle.fontSize: FontSize.XSmall

            }
            Label {
                text: "    支付宝账号：zou_zh@163.com"
                multiline: true
                textStyle.fontSize: FontSize.XSmall
            
            }

            Container { //idCtnReview
                id: idCtnReview

                horizontalAlignment: HorizontalAlignment.Fill

                Button {
                    text: "复制支付宝账号"
                    horizontalAlignment: HorizontalAlignment.Fill

                    onClicked: {
                        _app.copyText("zou_zh@163.com");
                    }
                    
                }
                
                Button {
                    visible:false
                    text: "什么都没看到，默默的关闭窗口"
                    horizontalAlignment: HorizontalAlignment.Fill
                    
                    onClicked: {
                        Qt.navigationPane_1.pop();
                    }
                }

            }

        }

    }

    onCreationCompleted: {
    }
}
