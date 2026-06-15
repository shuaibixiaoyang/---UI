/****************************************************************************
 *
 * Simplified connection workspace for the custom ground station layout.
 *
 ****************************************************************************/

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import QGroundControl
import QGroundControl.Controls
import QGroundControl.Palette
import QGroundControl.ScreenTools

Item {
    id: root

    property var activeVehicle: QGroundControl.multiVehicleManager.activeVehicle
    property var vehicleModel: QGroundControl.multiVehicleManager.vehicles
    property int vehicleCount: vehicleModel ? vehicleModel.count : 0
    property bool connected: vehicleCount > 0
    property var pendingConfig: null
    property int udpLinkType: QGroundControl.linkManager.linkTypeStrings.indexOf("UDP")

    function connectedVehicleIdsText() {
        if (!vehicleModel || vehicleModel.count === 0) {
            return ""
        }

        var ids = []
        for (var i = 0; i < vehicleModel.count; i++) {
            ids.push(vehicleModel.get(i).id)
        }
        ids.sort(function(a, b) { return a - b })
        return ids.join("、")
    }

    function vehicleDisplayName(vehicle) {
        if (!vehicle || !vehicle.vehicleLinkManager) {
            return qsTr("未知")
        }

        return vehicle.vehicleLinkManager.primaryLinkName !== "" ? vehicle.vehicleLinkManager.primaryLinkName : qsTr("飞机 %1").arg(vehicle.id)
    }

    function openUdpSimulationDialog() {
        udpSimulationDialogComponent.createObject(mainWindow).open()
    }

    function connectUdpSimulation(configName, localPort, remoteHost, remotePort) {
        var config = QGroundControl.linkManager.createConfiguration(udpLinkType, configName)
        if (!config) {
            mainWindow.showMessageDialog(qsTr("连接失败"), qsTr("当前版本没有可用的 UDP 连接类型。"))
            return
        }

        config.dynamic = true
        config.autoConnect = false
        config.localPort = localPort

        if (remoteHost !== "") {
            config.addHost(remoteHost, remotePort)
        }

        pendingConfig = config
        QGroundControl.linkManager.endCreateConfiguration(config)
        QGroundControl.linkManager.createConnectedLink(config)
    }

    function disconnectAll() {
        QGroundControl.linkManager.disconnectAll()
    }

    QGCPalette {
        id: qgcPal
        colorGroupEnabled: true
    }

    Component {
        id: udpSimulationDialogComponent

        QGCPopupDialog {
            title: qsTr("连接 UDP 仿真")
            buttons: Dialog.Ok | Dialog.Cancel
            acceptButtonEnabled: nameField.text.trim() !== "" &&
                                 localPortField.acceptableInput &&
                                 ((remoteHostField.text.trim() === "" && remotePortField.text.trim() === "") ||
                                  (remoteHostField.text.trim() !== "" && remotePortField.text.trim() !== "" && remotePortField.acceptableInput))

            onAccepted: {
                root.connectUdpSimulation(
                    nameField.text.trim(),
                    parseInt(localPortField.text),
                    remoteHostField.text.trim(),
                    parseInt(remotePortField.text)
                )
            }

            ColumnLayout {
                width: ScreenTools.defaultFontPixelWidth * 44
                spacing: ScreenTools.defaultFontPixelHeight

                QGCLabel {
                    Layout.fillWidth: true
                    text: qsTr("填写要连接的仿真信息。本机 PX4/ArduPilot SITL 通常只需要保留默认端口 14550；连接其他电脑时，可以填写对方 IP 和端口。")
                    wrapMode: Text.WordWrap
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    columnSpacing: ScreenTools.defaultFontPixelWidth
                    rowSpacing: ScreenTools.defaultFontPixelHeight * 0.5

                    QGCLabel { text: qsTr("名称") }
                    QGCTextField {
                        id: nameField
                        Layout.fillWidth: true
                        text: qsTr("UDP 仿真连接")
                        placeholderText: qsTr("例如：同学的 PX4 仿真")
                    }

                    QGCLabel { text: qsTr("本地监听端口") }
                    QGCTextField {
                        id: localPortField
                        Layout.fillWidth: true
                        text: "14550"
                        numericValuesOnly: true
                        validator: IntValidator { bottom: 1; top: 65535 }
                    }

                    QGCLabel { text: qsTr("对方 IP/主机名") }
                    QGCTextField {
                        id: remoteHostField
                        Layout.fillWidth: true
                        placeholderText: qsTr("可选，例如：192.168.1.20")
                        inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhUrlCharactersOnly
                    }

                    QGCLabel { text: qsTr("对方端口") }
                    QGCTextField {
                        id: remotePortField
                        Layout.fillWidth: true
                        placeholderText: qsTr("按对方实际端口填写")
                        numericValuesOnly: true
                        validator: IntValidator { bottom: 1; top: 65535 }
                    }
                }
            }
        }
    }

    Component {
        id: connectedVehiclesDialogComponent

        QGCPopupDialog {
            title: qsTr("已连接飞机")
            buttons: Dialog.Close

            ColumnLayout {
                width: ScreenTools.defaultFontPixelWidth * 54
                spacing: ScreenTools.defaultFontPixelHeight * 0.7

                QGCLabel {
                    Layout.fillWidth: true
                    text: qsTr("当前共连接 %1 架飞机。点击飞行监控页右上角多机面板可切换/选择飞机。").arg(vehicleCount)
                    wrapMode: Text.WordWrap
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: ScreenTools.defaultFontPixelHeight * 0.45

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: ScreenTools.defaultFontPixelWidth

                        QGCLabel { Layout.preferredWidth: ScreenTools.defaultFontPixelWidth * 5; text: qsTr("ID"); font.bold: true }
                        QGCLabel { Layout.preferredWidth: ScreenTools.defaultFontPixelWidth * 18; text: qsTr("名称"); font.bold: true }
                        QGCLabel { Layout.preferredWidth: ScreenTools.defaultFontPixelWidth * 12; text: qsTr("飞行模式"); font.bold: true }
                        QGCLabel { Layout.fillWidth: true; text: qsTr("状态"); font.bold: true }
                    }

                    Repeater {
                        model: vehicleModel

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: ScreenTools.defaultFontPixelWidth

                            property var vehicle: object

                            QGCLabel {
                                Layout.preferredWidth: ScreenTools.defaultFontPixelWidth * 5
                                text: vehicle.id
                            }

                            QGCLabel {
                                Layout.preferredWidth: ScreenTools.defaultFontPixelWidth * 18
                                text: root.vehicleDisplayName(vehicle)
                                elide: Text.ElideRight
                            }

                            QGCLabel {
                                Layout.preferredWidth: ScreenTools.defaultFontPixelWidth * 12
                                text: vehicle.flightMode
                                elide: Text.ElideRight
                            }

                            QGCLabel {
                                Layout.fillWidth: true
                                text: vehicle.vehicleLinkManager.communicationLost ? qsTr("通信丢失") : qsTr("正常")
                                color: vehicle.vehicleLinkManager.communicationLost ? "red" : qgcPal.text
                            }
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0.06, 0.09, 0.12, 1)
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: ScreenTools.defaultFontPixelWidth * 2
        spacing: ScreenTools.defaultFontPixelHeight

        RowLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelWidth

            QGCLabel {
                text: qsTr("连接配置")
                color: "white"
                font.bold: true
                font.pointSize: ScreenTools.largeFontPointSize
            }

            Item { Layout.fillWidth: true }

            Rectangle {
                radius: 4
                color: connected ? Qt.rgba(0.02, 0.55, 0.28, 1) : Qt.rgba(0.55, 0.12, 0.12, 1)
                Layout.preferredWidth: connected ? ScreenTools.defaultFontPixelWidth * 28 : ScreenTools.defaultFontPixelWidth * 14
                Layout.preferredHeight: ScreenTools.defaultFontPixelHeight * 2

                QGCLabel {
                    anchors.centerIn: parent
                    text: connected ? qsTr("已连接 %1 架：ID %2").arg(vehicleCount).arg(root.connectedVehicleIdsText()) : qsTr("未连接")
                    color: "white"
                    font.bold: true
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: connected
                    cursorShape: Qt.PointingHandCursor
                    onClicked: connectedVehiclesDialogComponent.createObject(mainWindow).open()
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: ScreenTools.defaultFontPixelHeight * 5.5
            color: Qt.rgba(1, 1, 1, 0.06)
            border.color: Qt.rgba(1, 1, 1, 0.18)
            radius: 4

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: ScreenTools.defaultFontPixelWidth
                spacing: ScreenTools.defaultFontPixelHeight * 0.35

                QGCLabel {
                    Layout.fillWidth: true
                    text: connected ? qsTr("当前已经识别到 %1 架仿真飞机或真实飞机。").arg(vehicleCount) : qsTr("当前没有识别到飞机，请先启动仿真，然后点击 UDP 仿真连接。")
                    color: "white"
                    wrapMode: Text.WordWrap
                }

                QGCLabel {
                    Layout.fillWidth: true
                    text: connected && activeVehicle ? qsTr("当前活动飞机 ID：%1    飞行模式：%2    已连接飞机 ID：%3").arg(activeVehicle.id).arg(activeVehicle.flightMode).arg(root.connectedVehicleIdsText()) : qsTr("常用仿真端口：UDP 14550。PX4/ArduPilot SITL 通常会向这个端口发送 MAVLink。")
                    color: Qt.rgba(1, 1, 1, 0.72)
                    wrapMode: Text.WordWrap
                }
            }
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 3
            columnSpacing: ScreenTools.defaultFontPixelWidth
            rowSpacing: ScreenTools.defaultFontPixelHeight * 0.6

            QGCButton {
                Layout.fillWidth: true
                text: connected ? qsTr("添加 UDP 仿真") : qsTr("连接 UDP 仿真")
                enabled: udpLinkType >= 0
                onClicked: root.openUdpSimulationDialog()
            }

            QGCButton {
                Layout.fillWidth: true
                text: qsTr("断开连接")
                enabled: connected
                onClicked: root.disconnectAll()
            }

            QGCButton {
                Layout.fillWidth: true
                text: qsTr("高级通信设置")
                onClicked: mainWindow.showSettingsTool(qsTr("Comm Links"))
            }
        }

        QGCLabel {
            text: qsTr("已有连接配置")
            color: "white"
            font.bold: true
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: Qt.rgba(1, 1, 1, 0.04)
            border.color: Qt.rgba(1, 1, 1, 0.15)
            radius: 4

            ListView {
                anchors.fill: parent
                anchors.margins: ScreenTools.defaultFontPixelWidth
                clip: true
                model: QGroundControl.linkManager.linkConfigurations

                delegate: Rectangle {
                    width: ListView.view.width
                    height: ScreenTools.defaultFontPixelHeight * 3.2
                    color: index % 2 === 0 ? Qt.rgba(1, 1, 1, 0.05) : Qt.rgba(1, 1, 1, 0.025)

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: ScreenTools.defaultFontPixelWidth
                        anchors.rightMargin: ScreenTools.defaultFontPixelWidth
                        spacing: ScreenTools.defaultFontPixelWidth

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            QGCLabel {
                                Layout.fillWidth: true
                                text: object.name
                                color: "white"
                                font.bold: true
                                elide: Text.ElideRight
                            }

                            QGCLabel {
                                Layout.fillWidth: true
                                text: qsTr("类型：%1    自动连接：%2").arg(QGroundControl.linkManager.linkTypeStrings[object.linkType]).arg(object.autoConnect ? qsTr("是") : qsTr("否"))
                                color: Qt.rgba(1, 1, 1, 0.65)
                                elide: Text.ElideRight
                            }
                        }

                        QGCButton {
                            text: object.link ? qsTr("已连接") : qsTr("连接")
                            enabled: !object.link
                            onClicked: QGroundControl.linkManager.createConnectedLink(object)
                        }
                    }
                }
            }
        }
    }
}
