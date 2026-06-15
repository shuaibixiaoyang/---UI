// 版权声明
/****************************************************************************
 * (c) 2009-2020 QGROUNDCONTROL PROJECT
 ****************************************************************************/
//这是 QGC 飞行界面右侧的 “动作菜单按钮”
//点击后会弹出：悬停、返航、锁定、执行自定义命令 等操作选项。
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import QGroundControl
import QGroundControl.Controls
import QGroundControl.FlightDisplay
import QGroundControl.Controllers

// 飞行界面右侧的【动作按钮】(三条杠菜单)
ToolStripAction {
    id:         action
    text:       qsTr("更多")  // 按钮文字：动作
    iconSource: "qrc:/qmlimages/HamburgerThin.svg"  // 按钮图标：菜单图标

    // 有可用动作时才显示
    visible:    _additionalActions.anyActionAvailable || _mavlinkActions.anyActionAvailable || _customActions.anyActionAvailable
    enabled:    true

    // 绑定飞行控制器
    property var _guidedController: globals.guidedControllerFlyView

    // 内置额外动作（悬停、返航、锁定等）
    property var _additionalActions: FlyViewAdditionalActionsList {
        guidedController: _guidedController
    }

    // 自定义MAVLink命令动作
    property var _mavlinkActions: MavlinkActionManager {
        actionFileNameFact: QGroundControl.settingsManager.mavlinkActionsSettings.flyViewActionsFile
        property bool anyActionAvailable: QGroundControl.multiVehicleManager.activeVehicle && actions.count > 0
    }

    // 用户自定义动作
    property var _customActions: FlyViewAdditionalCustomActionsList {
        guidedController: _guidedController
    }

    // 点击后弹出的面板
    dropPanelComponent: Component {
        FlyViewAdditionalActionsPanel {
            additionalActions:  _additionalActions
            mavlinkActions:     _mavlinkActions.actions
            customActions:      _customActions
        }
    }
}
