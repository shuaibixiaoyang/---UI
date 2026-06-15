/****************************************************************************
 *
 * Communication workspace.
 *
 ****************************************************************************/

import QtQuick

WorkspacePage {
    pageTitle: qsTr("通信连接")
    pageSubtitle: qsTr("参考串口配置页思路，把连接方式、链路质量和 MAVLink 数据收发集中到一个维护页面。")
    pageBadge: qsTr("维护模式")
    emptyHint: qsTr("建议先把串口、UDP、TCP、心跳状态和收发统计接进来。飞手模式只看连接结果，维护模式再看完整调试信息。")
    sections: [
        { "title": qsTr("连接方式"), "detail": qsTr("串口、UDP、TCP、数传电台、USB 或蓝牙连接。"), "status": qsTr("维护模式入口") },
        { "title": qsTr("MAVLink 心跳"), "detail": qsTr("显示心跳状态、系统 ID、组件 ID 和在线时长。"), "status": qsTr("后续接入 LinkManager") },
        { "title": qsTr("收发统计"), "detail": qsTr("接收包、发送包、丢包率、错误包和带宽占用。"), "status": qsTr("调试链路问题") },
        { "title": qsTr("通信日志"), "detail": qsTr("保存原始通信事件，便于排查连接问题。"), "status": qsTr("可导出") },
        { "title": qsTr("连接预设"), "detail": qsTr("为常用设备保存串口号、波特率和 UDP 端口。"), "status": qsTr("移动端很重要") },
        { "title": qsTr("安全状态"), "detail": qsTr("连接中断、弱信号、高延迟、返航保护状态。"), "status": qsTr("飞行页联动") }
    ]
}
