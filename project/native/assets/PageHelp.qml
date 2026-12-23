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
        title: "莓读更新啦（必看）"
    }
    Container { // 总体
        ScrollView {
            Container {
                leftPadding: 20.0
                topPadding: 20.0
                rightPadding: 20.0
                bottomPadding: 20.0
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
                layoutProperties: StackLayoutProperties {
                    spaceQuota: 1.0

                } // 正文
                
                Header {
                    title: "本版（2.1.3）更新内容"
                }
                
                Label {
                    text: "●  支持自定义背景，用你喜欢的图片做背景吧！"
                    multiline: true
                    textFormat: TextFormat.Html
                    textStyle.fontSize: FontSize.Small
                
                }
                Label {
                    text: "●  启动界面换了个图片。网上找的，如有雷同不要怪我"
                    multiline: true
                    textFormat: TextFormat.Html
                    textStyle.fontSize: FontSize.Small
                
                }
                Label {
                    text: "●  Q20的用户不要再问阅读时的蓝色高亮背景的问题了。我试了N种办法，都无法解决。个人认为是黑莓系统的Bug，不管你信不信，反正我是信了。"
                    multiline: true
                    textFormat: TextFormat.Html
                    textStyle.fontSize: FontSize.Small
                
                }


                
                Divider {
                    opacity: 0
                }                
                Divider {
                    opacity: 0
                }
                Header {
                    title: "上版（2.1.2）更新内容，没看过的补课"
                }
                
                Label {
                    text: "●  修复了PP上书名、阅读百分比显示不全的问题"
                    multiline: true
                    textFormat: TextFormat.Html
                    textStyle.fontSize: FontSize.Small
                
                }
                
                Label {
                    text: "● 修复跳转6.1%和6.9%结果一样的问题"
                    multiline: true
                    textFormat: TextFormat.Html
                    textStyle.fontSize: FontSize.Small
                
                }
                Label {
                    text: "● 最小化缩略图中加入图标美化"
                    multiline: true
                    textFormat: TextFormat.Html
                    textStyle.fontSize: FontSize.Small
                
                }
                Label {
                    text: "● 明亮主题下的标题栏电池图标清晰可见"
                    multiline: true
                    textFormat: TextFormat.Html
                    textStyle.fontSize: FontSize.Small
                
                }
                Label {
                    text: "●  下拉书库列表，点击拉出的按钮刷新书库"
                    multiline: true
                    textFormat: TextFormat.Html
                    textStyle.fontSize: FontSize.Small
                
                }
                
                Label {
                    text: "●  选项中的控件改为段式控件，操作更便捷"
                    multiline: true
                    textFormat: TextFormat.Html
                    textStyle.fontSize: FontSize.Small
                
                }
                Label {
                    text: "●  专业版中取消帮助，我知道你们都用过免费版"
                    multiline: true
                    textFormat: TextFormat.Html
                    textStyle.fontSize: FontSize.Small
                
                }
                
                Button {
                    text: "首开演示"
                    visible: false
                    onClicked: {
                        // 首开
                        var _page = idFeature.createObject();
                        navigationPane_1.push(_page);
                    }
                    
                    attachedObjects: [
                        ComponentDefinition {
                            id: idFeature
                            source: "PageFeature.qml"
                        }
                    ]
                    horizontalAlignment: HorizontalAlignment.Center
                }
                
                Divider {
                    opacity: 0.0
                }
                
                
                Header {
                    title: "终极提醒"
                }
                Label {
                    text: "● 把txt电子书放到手机或者存储卡的books文件夹就可以在软件中打开看书了。\n\n● 如果无法看到任何书籍，请检查是否允许了访问共享文件的权限。App在首次启动时会请求获取该权限，一定要点击确定按钮啊。"
                    multiline: true
                    textStyle.fontSize: FontSize.Small

                }


//                Header {
//                    title: "精品图文教程"
//                }
//                Label {
//                    text: "图文教程：" + "\n<a href='http://www.52blackberry.com/forum.php?mod=viewthreadtid=1584914'>52BB论坛上的教程帖 [精]</a>" + "\n或者\n<a href= 'http://iiberry.com/thread-42915-1-1.html'>爱尚论坛教程帖 [建设中]</a>"
//                    multiline: true
//                    textFormat: TextFormat.Html
//                    textStyle.fontSize: FontSize.Small
//                }
                Label {
                    text: "● 本软件的BBM频道\n     <a>C004A3F49</a>"
                    multiline: true
                    textFormat: TextFormat.Html
                    textStyle.fontSize: FontSize.Small

                    gestureHandlers: TapHandler {
                        onTapped: {
                            invokeSettings.trigger("bb.action.OPENBBMCHANNEL")
                        }
                    }

                    attachedObjects: [
                        Invocation {
                            id: invokeSettings
                            query.uri: "bbmc:C004A3F49"
                            query.invokeTargetId: "sys.bbm.channels.card.previewer"
                        }
                    ]
                }


            }
        }

    }

}
