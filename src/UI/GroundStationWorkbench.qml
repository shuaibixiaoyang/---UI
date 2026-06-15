/****************************************************************************
 *
 * Left-side navigation shell for the custom ground station layout.
 *
 ****************************************************************************/

import QtQuick
import QtQuick.Layouts

import QGroundControl
import QGroundControl.Controls
import QGroundControl.Palette
import QGroundControl.ScreenTools

Item {
    id: root

    signal serialConfigRequested
    signal modeCenterRequested
    signal planViewRequested
    signal flyViewRequested
    signal statusViewRequested
    signal analyzeRequested
    signal vehicleConfigRequested
    signal settingsRequested

    property int currentIndex: 0
    property var pages: [
        { "title": qsTr("串口配置"), "icon": "USB", "advanced": false, "action": function() { root.serialConfigRequested() } },
        { "title": qsTr("航线规划"), "icon": "⌖",   "advanced": false, "action": function() { root.planViewRequested() } },
        { "title": qsTr("飞行监控"), "icon": "◉",   "advanced": false, "action": function() { root.flyViewRequested() } },
        { "title": qsTr("状态"),     "icon": "i",   "advanced": false, "action": function() { root.statusViewRequested() } },
        { "title": qsTr("数据分析"), "icon": "▤",   "advanced": true,  "action": function() { root.analyzeRequested() } },
        { "title": qsTr("飞机配置"), "icon": "◆",   "advanced": true,  "action": function() { root.vehicleConfigRequested() } },
        { "title": qsTr("系统设置"), "icon": "☰",   "advanced": true,  "action": function() { root.settingsRequested() } }
    ]

    QGCPalette { id: qgcPal }

    width: Math.max(ScreenTools.defaultFontPixelWidth * 12, 106)

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0.92, 0.93, 0.94, 1)
        border.width: 1
        border.color: Qt.rgba(0.72, 0.74, 0.76, 1)
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: ScreenTools.defaultFontPixelWidth
        spacing: ScreenTools.defaultFontPixelHeight * 0.65

        Item { Layout.preferredHeight: ScreenTools.defaultFontPixelHeight * 0.4 }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: ScreenTools.defaultFontPixelHeight * 5.2
            radius: ScreenTools.defaultFontPixelWidth * 0.25
            color: Qt.rgba(0.96, 0.97, 0.98, 1)
            border.width: 1
            border.color: Qt.rgba(0.72, 0.74, 0.76, 1)

            ColumnLayout {
                anchors.centerIn: parent
                width: parent.width - (ScreenTools.defaultFontPixelWidth * 0.8)
                spacing: ScreenTools.defaultFontPixelHeight * 0.15

                QGCLabel {
                    Layout.fillWidth: true
                    text: QGroundControl.corePlugin.showAdvancedUI ? "⚙" : "✈"
                    color: Qt.rgba(0.25, 0.52, 0.75, 1)
                    font.pointSize: ScreenTools.largeFontPointSize
                    horizontalAlignment: Text.AlignHCenter
                }

                QGCLabel {
                    Layout.fillWidth: true
                    text: qsTr("模式")
                    color: Qt.rgba(0.05, 0.05, 0.05, 1)
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                }

                QGCLabel {
                    Layout.fillWidth: true
                    text: QGroundControl.corePlugin.showAdvancedUI ? qsTr("维护模式") : qsTr("飞手模式")
                    color: Qt.rgba(0.20, 0.22, 0.24, 1)
                    font.pointSize: ScreenTools.smallFontPointSize
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.modeCenterRequested()
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: Qt.rgba(0.72, 0.74, 0.76, 1)
        }

        Repeater {
            model: root.pages

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: ScreenTools.defaultFontPixelHeight * 4.9
                radius: ScreenTools.defaultFontPixelWidth * 0.25
                visible: !modelData.advanced || QGroundControl.corePlugin.showAdvancedUI
                color: root.currentIndex === index ? Qt.rgba(0.78, 0.88, 1.0, 1) : Qt.rgba(0.96, 0.97, 0.98, 1)
                border.width: 1
                border.color: root.currentIndex === index ? Qt.rgba(0.32, 0.57, 0.86, 1) : Qt.rgba(0.72, 0.74, 0.76, 1)

                ColumnLayout {
                    anchors.centerIn: parent
                    width: parent.width - (ScreenTools.defaultFontPixelWidth * 0.8)
                    spacing: ScreenTools.defaultFontPixelHeight * 0.15

                    QGCLabel {
                        Layout.fillWidth: true
                        text: modelData.icon
                        color: root.currentIndex === index ? Qt.rgba(0.07, 0.28, 0.48, 1) : Qt.rgba(0.25, 0.52, 0.75, 1)
                        font.pointSize: ScreenTools.largeFontPointSize
                        horizontalAlignment: Text.AlignHCenter
                    }

                    QGCLabel {
                        Layout.fillWidth: true
                        text: modelData.title
                        color: Qt.rgba(0.05, 0.05, 0.05, 1)
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root.currentIndex = index
                        modelData.action()
                    }
                }
            }
        }

        Item { Layout.fillHeight: true }

        Rectangle {
            Layout.fillWidth:       true
            Layout.preferredHeight: ScreenTools.defaultFontPixelHeight * 4.2
            radius:                 ScreenTools.defaultFontPixelWidth * 0.25
            color:                  Qt.rgba(1, 1, 1, 0.55)
            border.width:           1
            border.color:           Qt.rgba(0.72, 0.74, 0.76, 1)

            ColumnLayout {
                anchors.fill:       parent
                anchors.margins:    ScreenTools.defaultFontPixelWidth * 0.7
                spacing:            ScreenTools.defaultFontPixelHeight * 0.1

                QGCLabel {
                    Layout.fillWidth:   true
                    text:               QGroundControl.corePlugin.showAdvancedUI ? qsTr("维护模式") : qsTr("飞手模式")
                    color:              Qt.rgba(0.05, 0.05, 0.05, 1)
                    font.bold:          true
                    horizontalAlignment: Text.AlignHCenter
                    elide:              Text.ElideRight
                }

                QGCLabel {
                    Layout.fillWidth:   true
                    text:               QGroundControl.corePlugin.showAdvancedUI ? qsTr("显示全部工具") : qsTr("仅显示常用入口")
                    color:              Qt.rgba(0.20, 0.22, 0.24, 1)
                    font.pointSize:     ScreenTools.smallFontPointSize
                    horizontalAlignment: Text.AlignHCenter
                    elide:              Text.ElideRight
                }
            }
        }
    }
}
