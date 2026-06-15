/****************************************************************************
 *
 * Log and replay workspace.
 *
 ****************************************************************************/

import QtQuick

WorkspacePage {
    pageTitle: qsTr("日志回放")
    pageSubtitle: qsTr("保存飞行和通信过程，用于测试复盘、故障分析和后期数据导出。")
    pageBadge: qsTr("分析窗口")
    emptyHint: qsTr("日志回放适合放到维护模式，先做事件列表和轨迹回放，再扩展导出报告、故障复盘和测试数据分析。")
    sections: [
        { "title": qsTr("飞行日志"), "detail": qsTr("记录起飞、返航、降落、模式切换和任务事件。"), "status": qsTr("待接入日志源") },
        { "title": qsTr("轨迹回放"), "detail": qsTr("在地图上回放历史轨迹和关键事件。"), "status": qsTr("后续接入地图") },
        { "title": qsTr("告警记录"), "detail": qsTr("集中查看飞控告警、链路异常和电池异常。"), "status": qsTr("维护诊断") },
        { "title": qsTr("通信记录"), "detail": qsTr("保存连接、断开、心跳和数据包统计。"), "status": qsTr("通信页联动") },
        { "title": qsTr("导出数据"), "detail": qsTr("导出 CSV、日志文件或测试报告。"), "status": qsTr("测试阶段有用") },
        { "title": qsTr("任务复盘"), "detail": qsTr("对比规划航线、实际轨迹和任务完成情况。"), "status": qsTr("规划页联动") }
    ]
}
