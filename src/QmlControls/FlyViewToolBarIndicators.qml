/****************************************************************************
 *
 * (c) 2009-2020 QGROUNDCONTROL PROJECT <http://www.qgroundcontrol.org>
 *
 * QGroundControl is licensed according to the terms in the file
 * COPYING.md in the root of the source code directory.
 *
 ****************************************************************************/

import QtQuick

import QGroundControl
import QGroundControl.ScreenTools
import QGroundControl.Toolbar
import QGroundControl.Controls
//-------------------------------------------------------------------------
//-- Toolbar Indicators
Row {
    id:                 indicatorRow
    anchors.top:        parent.top
    anchors.bottom:     parent.bottom
    anchors.margins:    _toolIndicatorMargins
    spacing:            ScreenTools.defaultFontPixelWidth * 1.75

    property var  _activeVehicle:           QGroundControl.multiVehicleManager.activeVehicle
    property real _toolIndicatorMargins:    ScreenTools.defaultFontPixelHeight * 0.66


    Repeater {
        id:     appRepeater
        model:  QGroundControl.corePlugin.toolBarIndicators
        Loader {
            anchors.top:        parent.top
            anchors.bottom:     parent.bottom
            source:             modelData
            visible:            item.showIndicator
        }
    }

    Repeater {
        id:     toolIndicatorsRepeater
        model:  _activeVehicle ? _activeVehicle.toolIndicators : []

        Loader {
            anchors.top:        parent.top
            anchors.bottom:     parent.bottom
            source:             modelData
            visible:            item.showIndicator
        }
    }

    Repeater {
        model: _activeVehicle ? _activeVehicle.modeIndicators : []
        Loader {
            anchors.top:        parent.top
            anchors.bottom:     parent.bottom
            source:             modelData
            visible:            item.showIndicator
        }
    }
    QGCButton {
        text: qsTr("飞行帮助")
        height: parent.height
        heightFactor: 0.25
        visible: !QGroundControl.corePlugin.showAdvancedUI

        onClicked: {
            mainWindow.showMessageDialog(
                qsTr("飞行帮助"),
                qsTr("顶部是状态区，用来看当前飞行状态、电量和模式。\n\n" +
                     "左侧是飞行操作区，可执行起飞、返航、降落和暂停任务。\n\n" +
                     "右侧是设备控制区，可执行录像、拍照和设备附加操作。\n\n" +
                     "底部和右下角是飞行数据区，用来查看高度、速度、距离和航向。\n\n" +
                     "建议顺序：先连接，再检查状态，然后执行飞前检查，最后起飞。")
            )
        }
    }
}
