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
        title: Qt.en ? "About" : "关于"
    }

    ScrollView { // 总体

    Container {
        leftPadding: 20.0
        topPadding: 0.0
        rightPadding: 20.0
        bottomPadding: 20.0
        layout: StackLayout {

        }
        horizontalAlignment: HorizontalAlignment.Fill

        Container {
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight

            }
            topPadding: 20
            leftPadding: 20.0
            rightPadding: 20.0
            bottomPadding: 20
            horizontalAlignment: HorizontalAlignment.Left
            ImageView {
                imageSource: "asset:///img/icon.png"
                verticalAlignment: VerticalAlignment.Center
                preferredWidth: 72
                preferredHeight: 72

            }

            Container {
                layout: StackLayout {

                }

                leftPadding: 20.0
                rightPadding: 20.0
                verticalAlignment: VerticalAlignment.Center
                Container {
                    layout: StackLayout {

                    }
                    Label {
                        text: "莓读 专业版" //Application.applicationName
                        textStyle.fontWeight: FontWeight.W300
                        textStyle.fontSize: FontSize.Large
                    }
                }
                Container {
                    layout: StackLayout {

                    }

                    Label {
                        text: "Ver " + Application.applicationVersion
                        textStyle.fontSize: FontSize.XSmall
                        textStyle.color: Color.DarkGray
                    }
                }

            }
        }

        //                Label {
        //                    text: "开发者"
        //                    textStyle.fontSize: FontSize.Small
        //                    textStyle.color: Color.DarkRed
        //                }
        Header {
            visible: ! Qt.en
            title: "开发者"
        }
        Container {

            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight

            }
            bottomPadding: 50.0
            Container {

                layout: StackLayout {
                    orientation: LayoutOrientation.TopToBottom

                }

                layoutProperties: StackLayoutProperties {
                    spaceQuota: 1.0

                }
                verticalAlignment: VerticalAlignment.Center
                Label {
                    visible: ! Qt.en
                    text: "<a href='mailto:zou_zh@163.com?subject=BB10Reader反馈邮件'>酸菜鱼 </a>（程序猿）"
                    textFormat: TextFormat.Html
                    textStyle.fontSize: FontSize.Small
                    multiline: true
                }
                Label {
                    visible: ! Qt.en
                    text: "<a href='mailto:13734202404@163.com'>WinField</a>（UI设计、测试）"
                    textFormat: TextFormat.Html
                    textStyle.fontSize: FontSize.Small
                    multiline: true
                }
                Label {
                    text: "<a href='mailto:anphorea@gmail.com?subject=bb10reader'>狮子头SAMA</a>（后期维护）"
                    textFormat: TextFormat.Html
                    textStyle.fontSize: FontSize.Small
                    multiline: true
                }
            }
            Container {
                verticalAlignment: VerticalAlignment.Center
                topPadding: 10
                rightPadding: 20.0
                horizontalAlignment: HorizontalAlignment.Center
                Label {
                    visible: ! Qt.en
                    //visible: false
                    text: "在线BBM帮助"
                    multiline: true
                    textFormat: TextFormat.Auto
                    textStyle.fontSize: FontSize.XXSmall

                    horizontalAlignment: HorizontalAlignment.Center
                }
                ImageView {
                    imageSource: "asset:///img/bbm_barcode.png"
                    verticalAlignment: VerticalAlignment.Center
                    preferredWidth: 128
                    preferredHeight: 128
                    horizontalAlignment: HorizontalAlignment.Center

                }
                Label {
                    visible: ! Qt.en
                    text: "2BE09E53"
                    multiline: true
                    textFormat: TextFormat.Html
                    textStyle.fontSize: FontSize.XXSmall

                    horizontalAlignment: HorizontalAlignment.Center
                }
            }
        }

       Header {
           title: "这么大片的空白，说点什么呢？"
           subtitle: ""
       }
       Label {
           multiline: true
           text: "\tHi,大家好，我是程序猿酸菜。\n\t做黑莓开发这几年，亲眼见证了黑莓的手机业务在作死的路上一路狂飙，现在已经接近圆满了（以死为圆满标准）。然而，总会有那么些人，还是喜欢黑莓的，比如你们，比如我。"
       }

    }

    }  //scrollview

    onCreationCompleted: {
    }

    actions: [
        ActionItem {
            ActionBar.placement: ActionBarPlacement.Signature
            title: Qt.en ? "Feedback" : "反馈问题或建议"
            imageSource: "asset:///img/ic_email.png"
            onTriggered: {
                emailUs.trigger("bb.action.SENDEMAIL")
            }

            attachedObjects: [
                Invocation {
                    id: emailUs
                    query: InvokeQuery {
                        invokeTargetId: "sys.pim.uib.email.hybridcomposer"
                        mimeType: ""
                        uri: "mailto:SamScott2012@hotmail.com?subject=BB10Reader-反馈邮件"
                        invokerIncluded: true
                    }

                }
            ]
        }
        //        ,
        //        ActionItem {
        //            enabled: !Qt.en
        //            ActionBar.placement: ActionBarPlacement.OnBar
//            title: Qt.en?"":"请作者喝咖啡 "
//            imageSource: "asset:///img/coffee.png"
//            onTriggered: {
//                _app.copyText("zou_zh@163.com");
//                idToast.show();
//            }
//
//            attachedObjects: [
//                SystemToast {
//                    id: idToast
//                    body: qsTr("支付宝账号 zou_zh@163.com \n已复制到剪贴板\n金额随意")
//                    position: SystemUiPosition.BottomCenter
//                }
//            ]
//        }
    ]
}
