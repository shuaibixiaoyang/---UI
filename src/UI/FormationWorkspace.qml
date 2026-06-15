/****************************************************************************
 *
 * Formation workspace.
 *
 ****************************************************************************/

import QtQuick

WorkspacePage {
    pageTitle: qsTr("编队控制")
    pageSubtitle: qsTr("借鉴编队地面站项目，把多机列表、队形选择、编队命令和避碰状态独立出来，避免干扰飞手主界面。")
    pageBadge: qsTr("扩展窗口")
    emptyHint: qsTr("编队功能建议独立开发，不要直接塞进飞手主界面。后续可以先做多机列表，再做队形选择和编队命令。")
    sections: [
        { "title": qsTr("多机列表"), "detail": qsTr("显示主机、从机、在线状态、电量和模式。"), "status": qsTr("第一阶段 UI 骨架") },
        { "title": qsTr("队形选择"), "detail": qsTr("一字、三角、矩形、圆形、自定义队形。"), "status": qsTr("后续接入算法") },
        { "title": qsTr("编队命令"), "detail": qsTr("编队起飞、队形切换、暂停、返航、解散编队。"), "status": qsTr("需要安全确认") },
        { "title": qsTr("目标点分配"), "detail": qsTr("根据任务点和队形为每架飞机分配目标位置。"), "status": qsTr("规划页联动") },
        { "title": qsTr("避碰状态"), "detail": qsTr("显示间距、冲突预警、避碰算法状态。"), "status": qsTr("高级功能") },
        { "title": qsTr("编队日志"), "detail": qsTr("记录队形变化、多机命令和异常事件。"), "status": qsTr("日志页联动") }
    ]
}
