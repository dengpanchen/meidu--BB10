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

import "Common.js" as CommonJs

Container {
    layout: StackLayout {
        orientation: LayoutOrientation.LeftToRight

    }
//    background: ListItem.selected || ListItem.active ? Color.create("#AA00A8DF") : Color.Transparent

    Container { // listitem主体
        layoutProperties: StackLayoutProperties {
            spaceQuota: 1.0
        }
        verticalAlignment: VerticalAlignment.Center
        //        background: Color.DarkGreen

        Container { // 除分割线以外的部分
            horizontalAlignment: HorizontalAlignment.Fill
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight

            }

            leftPadding: 20.0
            topPadding: 5.0
            bottomPadding: 5.0
            rightPadding: 20.0
            ImageView { // icon
                imageSource: "asset:///img/aic_voice_note_color_96b800.png" //"asset:///img/aic_folder_color_" + ListItemData.color.toString(16) + ".png"
                preferredWidth: 64.0
                preferredHeight: 64.0
                verticalAlignment: VerticalAlignment.Center

            }

            Container { // title and description
                layout: DockLayout {

                }

                verticalAlignment: VerticalAlignment.Center
                horizontalAlignment: HorizontalAlignment.Fill
                leftPadding: 10.0
                rightPadding: 10.0
                layoutProperties: StackLayoutProperties {
                    spaceQuota: 1.0
                }
                topPadding: 10
                bottomPadding: 10
                preferredHeight: 110.0
                Label {
                    text: ListItemData.title
                    textStyle.color: Color.create("#444444")

                }

                Label {
                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Bottom

                    text: CommonJs.formatSeconds2(ListItemData.duration / 1000) + "  " + CommonJs.formatNoteAndTagOfVoiceCount(ListItemData.noteCount, ListItemData.tagCount)
                    textStyle.fontSize: FontSize.Small
                    textStyle.color: Color.DarkGray
                    layoutProperties: StackLayoutProperties {
                        spaceQuota: 1.0

                    }
                }

                //                Container {
                //                    layout: StackLayout {
                //                        orientation: LayoutOrientation.LeftToRight
                //
                //                    }
                //                    horizontalAlignment: HorizontalAlignment.Fill
                //                    verticalAlignment: VerticalAlignment.Bottom
                //
                //
                //                    Label {
                //                        text: CommonJs.formatSeconds2(ListItemData.duration / 1000) + "  " + CommonJs.formatNoteAndTagOfVoiceCount(ListItemData.noteCount, ListItemData.tagCount)
                //                        textStyle.fontSize: FontSize.Small
                //                        textStyle.color: Color.DarkGray
                //                        layoutProperties: StackLayoutProperties {
                //                            spaceQuota: 1.0
                //
                //                        }
                //                    }
                //
                //
                //                    Label {
                //                        text: CommonJs.formatSeconds2(ListItemData.duration / 1000) // ms to sec
                //                        textStyle.fontSize: FontSize.Small
                //                        textStyle.color: Color.DarkGray
                //                        layoutProperties: StackLayoutProperties {
                //                            spaceQuota: 1.0
                //
                //                        }
                //                    }
                //
                //
                //                    Label {
                //                        text: Qt._app.toTimeString(parseInt(ListItemData.timeStamp), "dd MMM")
                //                        textStyle.fontSize: FontSize.Small
                //                        textStyle.color: Color.DarkGray
                //                        layoutProperties: StackLayoutProperties {
                //                            spaceQuota: 1.0
                //
                //                        }
                //                    }
                //                }

            }

            Container { // right: flag and size
                layout: DockLayout {

                }

                verticalAlignment: VerticalAlignment.Fill
                horizontalAlignment: HorizontalAlignment.Right

                Container {
                    layout: StackLayout {
                        orientation: LayoutOrientation.RightToLeft

                    }
                    horizontalAlignment: HorizontalAlignment.Right
                    verticalAlignment: VerticalAlignment.Fill

                    Container { // size and flag
                        layout: DockLayout {

                        }

                        verticalAlignment: VerticalAlignment.Fill
                        horizontalAlignment: HorizontalAlignment.Right

                        topPadding: 10.0
                        bottomPadding: 10.0
                        rightPadding: 4.0
                        leftPadding: 4.0
                        Label {
                            text: Qt._app.toTimeString(parseInt(ListItemData.timeStamp), "hh:mm dd, MMM") //CommonJs.formatSize(ListItemData.size)
                            verticalAlignment: VerticalAlignment.Top
                            horizontalAlignment: HorizontalAlignment.Right
                            textStyle.color: Color.DarkGray
                            textStyle.fontSize: FontSize.XSmall

                        }

                        ImageView {
                            imageSource: "asset:///img/flag_small_red.png"
                            visible: (ListItemData.flag) 
                            verticalAlignment: VerticalAlignment.Bottom
                            horizontalAlignment: HorizontalAlignment.Right
                            preferredWidth: 36.0
                            preferredHeight: 36.0
                        }
                    }

                }

            }

        }

        Container { // 分割线
            horizontalAlignment: HorizontalAlignment.Fill
            background: Color.create("#eeeeee")
            preferredHeight: 2.0
        }
    }

}
