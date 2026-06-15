/****************************************************************************
 *
 * (c) 2009-2020 QGROUNDCONTROL PROJECT <http://www.qgroundcontrol.org>
 *
 * QGroundControl is licensed according to the terms in the file
 * COPYING.md in the root of the source code directory.
 *
 ****************************************************************************/

// 导入Qt Quick基础布局与控件
import QtQuick
import QtQuick.Layouts

// 导入QGC自定义控件与核心模块
import QGroundControl
import QGroundControl.Controls

/**
 * FlyViewAdditionalActionsPanel
 * 飞行视图-附加动作面板
 * 功能：在飞行界面下拉弹出的“动作菜单”面板
 *       包含三类按钮：预设引导动作、自定义硬件动作、用户Mavlink动作
 * 布局：垂直列布局，按钮从上到下排列
 */
ColumnLayout {
    // ==== 外部传入的模型数据 ====
    property var additionalActions  // 预设引导动作列表（如起飞、改高度、返航等）
    property var mavlinkActions     // 用户自定义Mavlink动作列表（从配置文件加载）
    property var customActions       // 自定义硬件动作列表（如夹爪、灯光等）

    // ==== 内部快捷引用 ====
    property var _activeVehicle:    QGroundControl.multiVehicleManager.activeVehicle  // 当前激活的无人机
    property var _guidedController: globals.guidedControllerFlyView                     // 引导动作控制器（C++逻辑入口）

    // ==============================================
    // 第一组：预设引导动作按钮（Repeater动态生成）
    // 来自 FlyViewAdditionalActionsList 里的 model
    // ==============================================
    Repeater {
        model: additionalActions.model  // 绑定预设动作模型
        QGCButton {
            Layout.fillWidth: true        // 按钮宽度充满父布局
            text: modelData.title         // 按钮文字（如“开始任务”）
            visible: modelData.visible    // 是否显示（由动作状态决定）

            onClicked: {
                dropPanel.hide()            // 点击后关闭下拉面板
                _guidedController.confirmAction(modelData.action)  // 通知控制器执行对应动作
            }
        }
    }

    // ==============================================
    // 第二组：自定义硬件动作按钮
    // 来自 FlyViewAdditionalCustomActionsList
    // ==============================================
    Repeater {
        model: customActions.model      // 绑定自定义动作模型

        QGCButton {
            Layout.fillWidth: true
            text: modelData.title
            visible: modelData.visible

            onClicked: {
                dropPanel.hide()
                _guidedController.confirmAction(modelData.action)  // 同样走引导控制器流程
            }
        }
    }

    // ==============================================
    // 第三组：用户定义的Mavlink动作按钮
    // 从配置文件加载，直接发送Mavlink命令给无人机
    // ==============================================
    Repeater {
        // 只有存在激活无人机时，才加载Mavlink动作列表
        model: _activeVehicle ? mavlinkActions : undefined

        QGCButton {
            Layout.fillWidth: true
            text: object.label  // 按钮文字（来自Mavlink动作配置的label）

            onClicked: {
                dropPanel.hide()
                object.sendTo(_activeVehicle)  // 直接发送Mavlink指令给当前无人机
            }
        }
    }
}
