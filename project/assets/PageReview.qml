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
        title: "请不要吝惜您的赞美"
    }
    Container { // 总体

        Container {
            leftPadding: 20.0
            rightPadding: 20.0
            topPadding: 20
            horizontalAlignment: HorizontalAlignment.Fill
            
//            Header {
//                title: "请不要吝惜您的赞美"
//            }
            Label {
                text: "  亲，我们花上百个小时来编写、调试和升级这个软件，力出精品，为依然眷恋黑莓手机的莓友们谋福利。不介意花1分钟的时间来鼓励一下吧？"
                multiline: true
                textStyle.fontSize: FontSize.Small

            }

            Container { //idCtnReview
                id: idCtnReview

                horizontalAlignment: HorizontalAlignment.Fill

                Button {
                    text: "必须哒，我要评论"

                    onClicked: {
                        idReview.trigger("bb.action.OPEN")
                    }

                    attachedObjects: [
                        Invocation {
                            id: idReview
                            query: InvokeQuery {
                                mimeType: "application/x-bb-appworld"
                                uri: "appworld://content/59991912" //  uri: "appworld://vendor/4450"
                            }
                        }
                    ]
                    horizontalAlignment: HorizontalAlignment.Center
                }
                
//                Header {
//                    title: "请作者喝咖啡"
//                }
//                Label {
//                    text: "  支付宝账号：zou_zh@163.com"
//                    multiline: true
//                    textStyle.fontSize: FontSize.Small
//                
//                }
//                Button {
//                    text: "复制支付宝账号"
//                    
//                    onClicked: {
//                        _app.copyText("zou_zh@163.com");
//                        idToast.show();
//                    }
//                    horizontalAlignment: HorizontalAlignment.Center
//
//                    attachedObjects: [
//                        SystemToast {
//                            id: idToast
//                            body: qsTr("支付宝账号已复制到剪贴板")
//                        }
//                    ]
//                }
//                Button {
//                    text: "请作者喝咖啡"
//                    horizontalAlignment: HorizontalAlignment.Fill
//                    
//                    onClicked: {
//                        var _page = idSponsor.createObject();
//                        Qt.navigationPane_1.push(_page);
//                    }
//                    
//                    
//                    attachedObjects: [
//                        ComponentDefinition {
//                            id: idSponsor
//                            source: "PageSponsor.qml"
//                        }
//                    ]
//                }

//Header {
//    title: "我们需要您的反馈"
//    subtitle: ""
//}
//                Button {
//                    text: "反馈问题或建议？"
//
//                    onClicked: {
//                        emailUs.trigger("bb.action.SENDEMAIL")
//                    }
//
//                    attachedObjects: [
//                        Invocation {
//                            id: emailUs
//                            query: InvokeQuery {
//                                invokeTargetId: "sys.pim.uib.email.hybridcomposer"
//                                mimeType: ""
//                                uri: "mailto:SamScott2012@hotmail.com?subject=BB10Reader反馈邮件"
//                                invokerIncluded: true
//                            }
//
//                        }
//                    ]
//                    horizontalAlignment: HorizontalAlignment.Center
//                }
                


            }

        }

    }

    onCreationCompleted: {
    }
    
    actions: [
        
        ActionItem {
            ActionBar.placement: ActionBarPlacement.Signature
            title: "反馈问题或建议？"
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
                        uri: "mailto:zou_zh@163.com?subject=BB10Reader反馈邮件"
                        invokerIncluded: true
                    }
                
                }
            ]
        }
//        ,
//        ActionItem {
//            ActionBar.placement: ActionBarPlacement.OnBar
//            title: "请作者喝咖啡 "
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
//                }
//            ]
//        }
    ]
}
