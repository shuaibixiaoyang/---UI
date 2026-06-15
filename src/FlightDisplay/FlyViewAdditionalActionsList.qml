// 版权声明
/****************************************************************************
 * (c) 2009-2020 QGROUNDCONTROL PROJECT
 ****************************************************************************/

import QtQml

// 飞行界面 辅助动作列表（悬停、改高度、返航、开 gripper 等）
QtObject {
    // 绑定引导控制器
    property var guidedController

    // 只要有一个动作可用，就显示整个菜单
    property bool anyActionAvailable:
        guidedController.showStartMission ||
        guidedController.showContinueMission ||
        guidedController.showChangeAlt ||
        guidedController.showChangeLoiterRadius ||
        guidedController.showLandAbort ||
        guidedController.showChangeSpeed ||
        guidedController.showGripper

    // 动作菜单列表（标题、提示、执行函数、是否显示）
    property var model: [
        // 开始任务
        {
            title:      guidedController.startMissionTitle,
            text:       guidedController.startMissionMessage,
            action:     guidedController.actionStartMission,
            visible:    guidedController.showStartMission
        },
        // 继续任务
        {
            title:      guidedController.continueMissionTitle,
            text:       guidedController.continueMissionMessage,
            action:     guidedController.actionContinueMission,
            visible:    guidedController.showContinueMission
        },
        // 改变高度
        {
            title:      guidedController.changeAltTitle,
            text:       guidedController.changeAltMessage,
            action:     guidedController.actionChangeAlt,
            visible:    guidedController.showChangeAlt
        },
        // 改变悬停半径
        {
            title:      guidedController.changeLoiterRadiusTitle,
            text:       guidedController.changeLoiterRadiusMessage,
            action:     guidedController.actionChangeLoiterRadius,
            visible:    guidedController.showChangeLoiterRadius
        },
        // 取消降落
        {
            title:      guidedController.landAbortTitle,
            text:       guidedController.landAbortMessage,
            action:     guidedController.actionLandAbort,
            visible:    guidedController.showLandAbort
        },
        // 改变速度
        {
            title:      guidedController.changeSpeedTitle,
            text:       guidedController.changeSpeedMessage,
            action:     guidedController.actionChangeSpeed,
            visible:    guidedController.showChangeSpeed
        },
        // 机械手/抓取器控制
        {
            title:      guidedController.gripperTitle,
            text:       guidedController.gripperMessage,
            action:     guidedController.actionGripper,
            visible:    guidedController.showGripper
        }
    ]
}
