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
    property int  selectedColor : 0//xFFFFFF

    id: idPicker
    
    horizontalAlignment: HorizontalAlignment.Fill
    leftPadding: 10.0
    topPadding: 10.0 
    rightPadding: 10.0
    bottomPadding: 10.0
    
    layout: StackLayout {

    }

    function updateSelection(id){
//        console.log("updateSelection IN:" + id);
        idClorPicker_0.checked = (idClorPicker_0 == id);
        idClorPicker_1.checked = (idClorPicker_1 == id);
        idClorPicker_2.checked = (idClorPicker_2 == id);
        idClorPicker_3.checked = (idClorPicker_3 == id);
        idClorPicker_4.checked = (idClorPicker_4 == id);
        idClorPicker_5.checked = (idClorPicker_5 == id);
        idClorPicker_6.checked = (idClorPicker_6 == id);
        idClorPicker_7.checked = (idClorPicker_7 == id);
        idClorPicker_8.checked = (idClorPicker_8 == id);
        idClorPicker_9.checked = (idClorPicker_9 == id);
//        console.log("updateSelection OUT");
    }
    
    

    Container {
        layout: StackLayout {
            orientation: LayoutOrientation.LeftToRight
         
        }
        horizontalAlignment: HorizontalAlignment.Center
        bottomMargin: 5.0
        CustomColorCheckBox {
            id: idClorPicker_0
            color: 0x00A8DF
            leftMargin: 10.0
            rightMargin: 10.0
            
            checked: selectedColor == color
            
            onCheckedChanged: {
                if(checked){
                    updateSelection(idClorPicker_0);
                    selectedColor = color;
                }
            }
        }
        CustomColorCheckBox {
            id: idClorPicker_1
            color: 0xD60000
            leftMargin: 10.0
            rightMargin: 10.0
            
            checked: selectedColor == color
            
            onCheckedChanged: {
                if(checked){
                    updateSelection(idClorPicker_1);
                    selectedColor = color;
                }
            }
        }
        CustomColorCheckBox {
            id: idClorPicker_2
            color: 0x0055FF
            leftMargin: 10.0
            rightMargin: 10.0
            
            checked: selectedColor == color
            
            onCheckedChanged: {
                if(checked){
                    updateSelection(idClorPicker_2);
                    selectedColor = color;
                }
            }
        }
        CustomColorCheckBox {
            id: idClorPicker_3
            color: 0xE6B400
            leftMargin: 10.0
            rightMargin: 10.0
            
            checked: selectedColor == color
            
            onCheckedChanged: {
                if(checked){
                    updateSelection(idClorPicker_3);
                    selectedColor = color;
                }
            }
        }
        CustomColorCheckBox {
            id: idClorPicker_4
            color: 0xCC3F10
            leftMargin: 10.0
            rightMargin: 10.0
            
            checked: selectedColor == color
            
            onCheckedChanged: {
                if(checked){
                    updateSelection(idClorPicker_4);
                    selectedColor = color;
                }
            }
        }
    }
    Container {
        layout: StackLayout {
            orientation: LayoutOrientation.LeftToRight
        
        }
        horizontalAlignment: HorizontalAlignment.Center
        
        topPadding: 5.0
        CustomColorCheckBox {
            id: idClorPicker_5
            color: 0x00B800
            leftMargin: 10.0
            rightMargin: 10.0
            
            checked: selectedColor == color
            
            onCheckedChanged: {
                if(checked){
                    updateSelection(idClorPicker_5);
                    selectedColor = color;
                }
            }
        }
        CustomColorCheckBox {
            id: idClorPicker_6
            color: 0xA30D7E
            leftMargin: 10.0
            rightMargin: 10.0
            
            checked: selectedColor == color
            
            onCheckedChanged: {
                if(checked){
                    updateSelection(idClorPicker_6);
                    selectedColor = color;
                }
            }
        }
        CustomColorCheckBox {
            id: idClorPicker_7
            color: 0x777777
            leftMargin: 10.0
            rightMargin: 10.0
            
            checked: selectedColor == color
            
            onCheckedChanged: {
                if(checked){
                    updateSelection(idClorPicker_7);
                    selectedColor = color;
                }
            }
        }
        CustomColorCheckBox {
            id: idClorPicker_8
            color: 0x00AAAA
            leftMargin: 10.0
            rightMargin: 10.0
            
            checked: selectedColor == color
            
            onCheckedChanged: {
                if(checked){
                    updateSelection(idClorPicker_8);
                    selectedColor = color;
                }
            }
        }
        CustomColorCheckBox {
            id: idClorPicker_9
            color: 0x96B800
            leftMargin: 10.0
            rightMargin: 10.0
            
            checked: selectedColor == color
            
            onCheckedChanged: {
                if(checked){
                    updateSelection(idClorPicker_9);
                    selectedColor = color;
                }
            }
        }
    }

}