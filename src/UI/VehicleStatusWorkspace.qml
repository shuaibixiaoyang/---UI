/****************************************************************************
 *
 * Vehicle status table workspace.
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

    property var columns: [
        qsTr("ID"),
        qsTr("连接状态"),
        qsTr("当前经度"),
        qsTr("当前纬度"),
        qsTr("当前高度"),
        qsTr("当前速度E"),
        qsTr("当前速度N"),
        qsTr("当前速度D"),
        qsTr("目标经度"),
        qsTr("目标纬度"),
        qsTr("目标高度"),
        qsTr("电量")
    ]

    property var vehicleModel: QGroundControl.multiVehicleManager.vehicles
    property int onlineCount: vehicleModel ? vehicleModel.count : 0

    function fmt(value, digits) {
        if (value === undefined || value === null || isNaN(value)) {
            return "--"
        }
        return Number(value).toFixed(digits)
    }

    function factValue(fact, digits) {
        if (!fact || fact.value === undefined || fact.value === null || isNaN(fact.value)) {
            return "--"
        }
        return Number(fact.value).toFixed(digits)
    }

    function batteryText(vehicle) {
        var battery = vehicle ? vehicle.getFactGroup("battery0") : null
        if (battery && battery.percentRemaining && !isNaN(battery.percentRemaining.rawValue)) {
            return battery.percentRemaining.valueString + battery.percentRemaining.units
        }
        return "--"
    }

    QGCPalette { id: qgcPal }

    Rectangle {
        anchors.fill: parent
        color: qgcPal.window
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: ScreenTools.defaultFontPixelWidth * 1.5
        spacing: ScreenTools.defaultFontPixelHeight * 0.8

        RowLayout {
            Layout.fillWidth: true

            QGCLabel {
                text: qsTr("飞行器状态")
                font.bold: true
                font.pointSize: ScreenTools.mediumFontPointSize
            }

            Item { Layout.fillWidth: true }

            QGCLabel {
                text: qsTr("在线：%1").arg(root.onlineCount)
                color: qgcPal.text
            }

            QGCButton {
                text: qsTr("刷新状态")
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: qgcPal.window
            border.width: 1
            border.color: qgcPal.windowShadeLight

            Flickable {
                id: tableFlickable
                anchors.fill: parent
                contentWidth: tableColumn.width
                contentHeight: tableColumn.height
                clip: true

                Column {
                    id: tableColumn
                    width: Math.max(tableFlickable.width, ScreenTools.defaultFontPixelWidth * 140)

                    Row {
                        height: ScreenTools.defaultFontPixelHeight * 2.2

                        Repeater {
                            model: root.columns

                            StatusCell {
                                width: modelData === qsTr("ID") ? ScreenTools.defaultFontPixelWidth * 5 : ScreenTools.defaultFontPixelWidth * 13
                                height: parent.height
                                text: modelData
                                header: true
                            }
                        }
                    }

                    Repeater {
                        model: root.vehicleModel

                        Row {
                            height: ScreenTools.defaultFontPixelHeight * 2.05

                            property var vehicle: object

                            StatusCell { width: ScreenTools.defaultFontPixelWidth * 5;  height: parent.height; text: vehicle.id }
                            StatusCell { width: ScreenTools.defaultFontPixelWidth * 13; height: parent.height; text: vehicle.initialConnectComplete ? "Y" : "N"; alert: !vehicle.initialConnectComplete }
                            StatusCell { width: ScreenTools.defaultFontPixelWidth * 13; height: parent.height; text: root.fmt(vehicle.longitude, 6) }
                            StatusCell { width: ScreenTools.defaultFontPixelWidth * 13; height: parent.height; text: root.fmt(vehicle.latitude, 6) }
                            StatusCell { width: ScreenTools.defaultFontPixelWidth * 13; height: parent.height; text: root.factValue(vehicle.altitudeRelative, 2) }
                            StatusCell { width: ScreenTools.defaultFontPixelWidth * 13; height: parent.height; text: root.factValue(vehicle.groundSpeed, 2) }
                            StatusCell { width: ScreenTools.defaultFontPixelWidth * 13; height: parent.height; text: root.factValue(vehicle.airSpeed, 2) }
                            StatusCell { width: ScreenTools.defaultFontPixelWidth * 13; height: parent.height; text: root.factValue(vehicle.climbRate, 2) }
                            StatusCell { width: ScreenTools.defaultFontPixelWidth * 13; height: parent.height; text: "--" }
                            StatusCell { width: ScreenTools.defaultFontPixelWidth * 13; height: parent.height; text: "--" }
                            StatusCell { width: ScreenTools.defaultFontPixelWidth * 13; height: parent.height; text: "--" }
                            StatusCell { width: ScreenTools.defaultFontPixelWidth * 13; height: parent.height; text: root.batteryText(vehicle) }
                        }
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true

            QGCLabel { text: qsTr("提示：当前数据来自 QGC 仿真/真实连接的飞行器列表。") }
            Item { Layout.fillWidth: true }
            QGCLabel { text: qsTr("横向滚动可查看更多字段") }
        }
    }

    component StatusCell: Rectangle {
        property var text: ""
        property bool header: false
        property bool alert: false

        color: header ? qgcPal.windowShade : qgcPal.window
        border.width: 1
        border.color: qgcPal.windowShadeLight

        QGCLabel {
            id: cellLabel
            anchors.fill: parent
            anchors.leftMargin: ScreenTools.defaultFontPixelWidth * 0.45
            anchors.rightMargin: ScreenTools.defaultFontPixelWidth * 0.45
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: header ? Text.AlignHCenter : Text.AlignLeft
            text: String(parent.text)
            color: alert ? "red" : qgcPal.text
            font.bold: header
            elide: Text.ElideRight
        }
    }
}
