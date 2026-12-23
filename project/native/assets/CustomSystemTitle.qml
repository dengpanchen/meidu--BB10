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

import bb.cascades 1.2
import bb.device 1.0
import qapps.library 1.0

Container {
    property alias title: idTitle.text
    property alias progress: idProgress.text
    
    horizontalAlignment: HorizontalAlignment.Fill
    layout: DockLayout {
    
    }
    leftPadding: 10.0
    rightPadding: 20.0
//    background: Color.create("#00")
//    background: (CommonJs.themeStyleToString() == "Theme:Dark") ? Color.Black : Color.create("#efefef")
    topPadding: 5

    implicitLayoutAnimationsEnabled: false
    
    Container {
        verticalAlignment: VerticalAlignment.Center
        horizontalAlignment: HorizontalAlignment.Left
        
        layout: StackLayout {
            orientation: LayoutOrientation.LeftToRight
        
        }
        implicitLayoutAnimationsEnabled: false
        
        Container {
            horizontalAlignment: HorizontalAlignment.Left
            verticalAlignment: VerticalAlignment.Center
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            
            }
            
            implicitLayoutAnimationsEnabled: false
            
            ImageView {
                implicitLayoutAnimationsEnabled: false
                
                imageSource:  (Application.themeSupport.theme.colorTheme.style == VisualStyle.Dark) ? ( idBatteryInfo.level < 20 ? "asset:///img/battery_00.png" : idBatteryInfo.level < 40 ? "asset:///img/battery_20.png" : idBatteryInfo.level < 60 ? "asset:///img/battery_40.png" : idBatteryInfo.level < 80 ? "asset:///img/battery_60.png" : idBatteryInfo.level < 90 ? "asset:///img/battery_80.png" : idBatteryInfo.level < 100 ? "asset:///img/battery_90.png" : "asset:///img/battery_100.png" ) : (idBatteryInfo.level < 20 ? "asset:///img/battery_00_dark.png" : idBatteryInfo.level < 40 ? "asset:///img/battery_20_dark.png" : idBatteryInfo.level < 60 ? "asset:///img/battery_40_dark.png" : idBatteryInfo.level < 80 ? "asset:///img/battery_60_dark.png" : idBatteryInfo.level < 90 ? "asset:///img/battery_80_dark.png" : idBatteryInfo.level < 100 ? "asset:///img/battery_90_dark.png" : "asset:///img/battery_100_dark.png")
                preferredWidth: 56.0
                preferredHeight: 26.0
                verticalAlignment: VerticalAlignment.Center
            }
            ImageView {
                implicitLayoutAnimationsEnabled: false
                
                imageSource: idBatteryInfo.chargingState == BatteryChargingState.Unknown ? "asset:///img/battery_plugged_error.png" : idBatteryInfo.chargingState == BatteryChargingState.NotCharging ? "" : idBatteryInfo.chargingState == BatteryChargingState.Charging ? "asset:///img/battery_charging.png" : idBatteryInfo.chargingState == BatteryChargingState.Discharging ? "" : idBatteryInfo.chargingState == BatteryChargingState.Full ? "asset:///img/battery_charging.png" : ""
                verticalAlignment: VerticalAlignment.Center
            }
        }
        
        Label {
            id: idRecBatteryText
            text: idBatteryInfo.level + "%"
            
//            textStyle.color: Color.White
            textStyle.fontSize: FontSize.XSmall
            implicitLayoutAnimationsEnabled: false
            verticalAlignment: VerticalAlignment.Center
        }
    }
    
    
    Container {
        verticalAlignment: VerticalAlignment.Center
        horizontalAlignment: HorizontalAlignment.Right

        layout: StackLayout {
            orientation: LayoutOrientation.RightToLeft

        }
//        ImageView {
//            imageSource: "asset:///img/ic_time.png"
//            preferredHeight: 26.0
//            preferredWidth: 26.0
//            verticalAlignment: VerticalAlignment.Center
//
//        }
        
        Label {
            id: idRecSysTime
            text: ((new Date()).toTimeString()).substring(0, 5); // 23:15
//            textStyle.color: Color.White
            textStyle.fontSize: FontSize.XSmall
            implicitLayoutAnimationsEnabled: false
            verticalAlignment: VerticalAlignment.Center

        }
    }
    
    
    Container {
        implicitLayoutAnimationsEnabled: false
        verticalAlignment: VerticalAlignment.Center
        horizontalAlignment: HorizontalAlignment.Center

        layout: StackLayout {

        }
        Container {
            verticalAlignment: VerticalAlignment.Center
            Label {
                id: idTitle
                text: "dfdsf"
                //        textStyle.color: Color.White
                textStyle.fontSize: FontSize.XSmall
                
                multiline: true
                textStyle.textAlign: TextAlign.Center
            
            }
        }

Container {
            horizontalAlignment: HorizontalAlignment.Center
            Label {
        id: idProgress
        text: "dfdsf"
        //        textStyle.color: Color.White
        textStyle.fontSize: FontSize.XXSmall
        
        multiline: true
        textStyle.textAlign: TextAlign.Center
    
    } 
}

    }

    
    
    onCreationCompleted: {
        __timerSys.start();
    }
    
    
    attachedObjects: [
        QTimer {
            id: __timerSys
            interval: 10000
            onTimeout: {
                idRecSysTime.text = ((new Date()).toTimeString()).substring(0, 5);
            }
        },
        BatteryInfo {
            id: idBatteryInfo
        }
    ]
    verticalAlignment: VerticalAlignment.Center
    bottomPadding: 10.0
}