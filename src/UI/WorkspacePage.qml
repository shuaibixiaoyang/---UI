/****************************************************************************
 *
 * Workspace page shell for custom ground station tools.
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

    property string pageTitle: qsTr("工作台")
    property string pageSubtitle: ""
    property string pageBadge: qsTr("独立窗口")
    property string emptyHint: qsTr("后续可以在这里接入真实数据和控制逻辑。")
    property var sections: []

    QGCPalette { id: qgcPal }

    Rectangle {
        anchors.fill: parent
        color: qgcPal.window
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: ScreenTools.defaultFontPixelWidth * 2
        spacing: ScreenTools.defaultFontPixelHeight

        RowLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelWidth

            ColumnLayout {
                Layout.fillWidth: true
                spacing: ScreenTools.defaultFontPixelHeight * 0.35

                QGCLabel {
                    text: root.pageTitle
                    font.bold: true
                    font.pointSize: ScreenTools.largeFontPointSize
                }

                QGCLabel {
                    Layout.fillWidth: true
                    text: root.pageSubtitle
                    wrapMode: Text.WordWrap
                    color: qgcPal.text
                }
            }

            Rectangle {
                Layout.alignment: Qt.AlignTop
                Layout.preferredWidth: badgeLabel.implicitWidth + (ScreenTools.defaultFontPixelWidth * 2)
                Layout.preferredHeight: ScreenTools.defaultFontPixelHeight * 2.2
                radius: ScreenTools.defaultFontPixelWidth * 0.35
                color: qgcPal.buttonHighlight

                QGCLabel {
                    id: badgeLabel
                    anchors.centerIn: parent
                    text: root.pageBadge
                    color: qgcPal.buttonHighlightText
                    font.bold: true
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: qgcPal.windowShadeLight
        }

        GridLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: width > ScreenTools.defaultFontPixelWidth * 90 ? 3 : 2
            columnSpacing: ScreenTools.defaultFontPixelWidth
            rowSpacing: ScreenTools.defaultFontPixelHeight

            Repeater {
                model: root.sections

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: ScreenTools.defaultFontPixelHeight * 10
                    radius: ScreenTools.defaultFontPixelWidth * 0.5
                    color: qgcPal.windowShade
                    border.width: 1
                    border.color: qgcPal.windowShadeLight

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: ScreenTools.defaultFontPixelWidth
                        spacing: ScreenTools.defaultFontPixelHeight * 0.45

                        QGCLabel {
                            Layout.fillWidth: true
                            text: modelData.title
                            font.bold: true
                            font.pointSize: ScreenTools.mediumFontPointSize
                        }

                        QGCLabel {
                            Layout.fillWidth: true
                            text: modelData.detail
                            wrapMode: Text.WordWrap
                            color: qgcPal.text
                        }

                        Item { Layout.fillHeight: true }

                        QGCLabel {
                            Layout.fillWidth: true
                            text: modelData.status
                            color: qgcPal.buttonHighlight
                            font.bold: true
                        }
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: footerLabel.implicitHeight + (ScreenTools.defaultFontPixelHeight * 1.1)
            radius: ScreenTools.defaultFontPixelWidth * 0.35
            color: qgcPal.windowShadeDark

            QGCLabel {
                id: footerLabel
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: ScreenTools.defaultFontPixelWidth
                anchors.rightMargin: ScreenTools.defaultFontPixelWidth
                text: root.emptyHint
                wrapMode: Text.WordWrap
                color: qgcPal.text
            }
        }
    }
}
