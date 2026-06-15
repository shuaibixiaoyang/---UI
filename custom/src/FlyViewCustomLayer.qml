/****************************************************************************
 *
 * (c) 2009-2019 QGROUNDCONTROL PROJECT <http://www.qgroundcontrol.org>
 *
 * QGroundControl is licensed according to the terms in the file
 * COPYING.md in the root of the source code directory.
 *
 * @file
 *   @author Gus Grubba <gus@auterion.com>
 */

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import QGroundControl
import QGroundControl.Controls
import QGroundControl.Palette
import QGroundControl.ScreenTools

import Custom.Widgets

Item {
    QGCPalette { id: qgcPal }

    Rectangle {
        id: beginnerGuidePanel
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.leftMargin: ScreenTools.defaultFontPixelWidth
        anchors.topMargin: ScreenTools.defaultFontPixelHeight
        width: ScreenTools.defaultFontPixelWidth * 30
        height: beginnerGuideColumn.implicitHeight + ScreenTools.defaultFontPixelHeight * 1.2
        radius: ScreenTools.defaultFontPixelWidth * 0.5
        color: Qt.rgba(0.06, 0.09, 0.13, 0.82)
        border.color: qgcPal.buttonHighlight
        border.width: 1
        visible: false

        Column {
            id: beginnerGuideColumn
            anchors.fill: parent
            anchors.margins: ScreenTools.defaultFontPixelWidth
            spacing: ScreenTools.defaultFontPixelHeight * 0.3

            QGCLabel {
                text: qsTr("飞行操作")
                color: "white"
                font.bold: true
            }

            QGCLabel {
                text: qsTr("这里放起飞、返航、降落和暂停任务。")
                color: "white"
                wrapMode: Text.WordWrap
            }

            QGCLabel {
                text: qsTr("先做飞前检查，再执行起飞。")
                color: "white"
                wrapMode: Text.WordWrap
            }

            QGCLabel {
                text: qsTr("飞行中常用返航、降落和暂停任务。")
                color: "white"
                wrapMode: Text.WordWrap
            }
        }
    }
    property var parentToolInsets                       // These insets tell you what screen real estate is available for positioning the controls in your overlay
    property var totalToolInsets:   _totalToolInsets    // The insets updated for the custom overlay additions
    property var mapControl

    readonly property string noGPS:         qsTr("无 GPS")
    readonly property real   indicatorValueWidth:   ScreenTools.defaultFontPixelWidth * 7

    property var    _activeVehicle:         QGroundControl.multiVehicleManager.activeVehicle
    property bool   _pilotMode:             !QGroundControl.corePlugin.showAdvancedUI
    property bool   _showNoviceHints:       mainWindow ? mainWindow.modeCenterShowNoviceHints : true
    property real   _indicatorDiameter:     ScreenTools.defaultFontPixelWidth * 18
    property real   _indicatorsHeight:      ScreenTools.defaultFontPixelHeight
    property var    _sepColor:              qgcPal.globalTheme === QGCPalette.Light ? Qt.rgba(0,0,0,0.5) : Qt.rgba(1,1,1,0.5)
    property color  _indicatorsColor:       qgcPal.text
    property bool   _isVehicleGps:          _activeVehicle ? _activeVehicle.gps.count.rawValue > 1 && _activeVehicle.gps.hdop.rawValue < 1.4 : false
    property string _altitude:              _activeVehicle ? (isNaN(_activeVehicle.altitudeRelative.value) ? "0.0" : _activeVehicle.altitudeRelative.value.toFixed(1)) + ' ' + _activeVehicle.altitudeRelative.units : "0.0"
    property string _distanceStr:           isNaN(_distance) ? "0" : _distance.toFixed(0) + ' ' + QGroundControl.unitsConversion.appSettingsHorizontalDistanceUnitsString
    property real   _heading:               _activeVehicle   ? _activeVehicle.heading.rawValue : 0
    property real   _distance:              _activeVehicle ? _activeVehicle.distanceToHome.rawValue : 0
    property string _messageTitle:          ""
    property string _messageText:           ""
    property real   _toolsMargin:           ScreenTools.defaultFontPixelWidth * 0.75
    property string _nextStepText: {
        if (!_activeVehicle) {
            return qsTr("未连接飞机，请先连接飞机或数传。")
        }
        if (_activeVehicle.armed) {
            if (_activeVehicle.flying) {
                return qsTr("当前正在飞行，可继续任务，或使用返航、降落结束飞行。")
            }
            return qsTr("飞机已解锁，请确认周围安全，再执行起飞或返航。")
        }
        if (_isVehicleGps) {
            return qsTr("状态正常，可先做飞前检查，再执行起飞。")
        }
        return qsTr("请检查 GPS、电量和飞行模式，确认飞机已就绪。")
    }
    property bool _showPilotCompassOverlay: false
    readonly property real _pilotLeftPanelWidth: ScreenTools.defaultFontPixelWidth * 8.2
    readonly property real _pilotRightPanelWidth: ScreenTools.defaultFontPixelWidth * 10.5
    readonly property real _pilotBottomPanelHeight: ScreenTools.defaultFontPixelHeight * 4.4

    function secondsToHHMMSS(timeS) {
        var sec_num = parseInt(timeS, 10);
        var hours   = Math.floor(sec_num / 3600);
        var minutes = Math.floor((sec_num - (hours * 3600)) / 60);
        var seconds = sec_num - (hours * 3600) - (minutes * 60);
        if (hours   < 10) {hours   = "0"+hours;}
        if (minutes < 10) {minutes = "0"+minutes;}
        if (seconds < 10) {seconds = "0"+seconds;}
        return hours+':'+minutes+':'+seconds;
    }

    QGCToolInsets {
        id:                     _totalToolInsets
        leftEdgeTopInset:       parentToolInsets.leftEdgeTopInset
        leftEdgeCenterInset:    exampleRectangle.leftEdgeCenterInset
        leftEdgeBottomInset:    parentToolInsets.leftEdgeBottomInset
        rightEdgeTopInset:      parentToolInsets.rightEdgeTopInset
        rightEdgeCenterInset:   parentToolInsets.rightEdgeCenterInset
        rightEdgeBottomInset:   parent.width - compassBackground.x
        topEdgeLeftInset:       parentToolInsets.topEdgeLeftInset
        topEdgeCenterInset:     compassArrowIndicator.y + compassArrowIndicator.height
        topEdgeRightInset:      parentToolInsets.topEdgeRightInset
        bottomEdgeLeftInset:    parentToolInsets.bottomEdgeLeftInset
        bottomEdgeCenterInset:  parentToolInsets.bottomEdgeCenterInset
        bottomEdgeRightInset:   parent.height - attitudeIndicator.y
    }

    // This is an example of how you can use parent tool insets to position an element on the custom fly view layer
    // - we use parent topEdgeLeftInset to position the widget below the toolstrip
    // - we use parent bottomEdgeLeftInset to dodge the virtual joystick if enabled
    // - we use the parent leftEdgeTopInset to size our element to the same width as the ToolStripAction
    // - we export the width of this element as the leftEdgeCenterInset so that the map will recenter if the vehicle flys behind this element
    Rectangle {
        id: exampleRectangle
        visible: false // to see this example, set this to true. To view insets, enable the insets viewer FlyView.qml
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.topMargin: parentToolInsets.topEdgeLeftInset + _toolsMargin
        anchors.bottomMargin: parentToolInsets.bottomEdgeLeftInset + _toolsMargin
        anchors.leftMargin: _toolsMargin
        width: parentToolInsets.leftEdgeTopInset - _toolsMargin
        color: 'red'

        property real leftEdgeCenterInset: visible ? x + width : 0
    }

    //-------------------------------------------------------------------------
    //-- Heading Indicator
    Rectangle {
        id:                         compassBar
        visible:                    _showPilotCompassOverlay
        height:                     ScreenTools.defaultFontPixelHeight * 1.5
        width:                      ScreenTools.defaultFontPixelWidth  * 50
        anchors.bottom:             parent.bottom
        anchors.bottomMargin:       _toolsMargin
        color:                      "#DEDEDE"
        radius:                     2
        clip:                       true
        anchors.horizontalCenter:   parent.horizontalCenter
        Repeater {
            model: 720
            QGCLabel {
                function _normalize(degrees) {
                    var a = degrees % 360
                    if (a < 0) a += 360
                    return a
                }
                property int _startAngle: modelData + 180 + _heading
                property int _angle: _normalize(_startAngle)
                anchors.verticalCenter: parent.verticalCenter
                x:              visible ? ((modelData * (compassBar.width / 360)) - (width * 0.5)) : 0
                visible:        _angle % 45 == 0
                color:          "#75505565"
                font.pointSize: ScreenTools.smallFontPointSize
                text: {
                    switch(_angle) {
                    case 0:     return "N"
                    case 45:    return "NE"
                    case 90:    return "E"
                    case 135:   return "SE"
                    case 180:   return "S"
                    case 225:   return "SW"
                    case 270:   return "W"
                    case 315:   return "NW"
                    }
                    return ""
                }
            }
        }
    }
    Rectangle {
        id:                         headingIndicator
        visible:                    _showPilotCompassOverlay
        height:                     ScreenTools.defaultFontPixelHeight
        width:                      ScreenTools.defaultFontPixelWidth * 4
        color:                      qgcPal.windowShadeDark
        anchors.top:                compassBar.top
        anchors.topMargin:          -headingIndicator.height / 2
        anchors.horizontalCenter:   parent.horizontalCenter
        QGCLabel {
            text:                   _heading
            color:                  qgcPal.text
            font.pointSize:         ScreenTools.smallFontPointSize
            anchors.centerIn:       parent
        }
    }
    Image {
        id:                         compassArrowIndicator
        visible:                    _showPilotCompassOverlay
        height:                     _indicatorsHeight
        width:                      height
        source:                     "/custom/img/compass_pointer.svg"
        fillMode:                   Image.PreserveAspectFit
        sourceSize.height:          height
        anchors.top:                compassBar.bottom
        anchors.topMargin:          -height / 2
        anchors.horizontalCenter:   parent.horizontalCenter
    }

    Rectangle {
        id:                     compassBackground
        visible:                _showPilotCompassOverlay
        anchors.bottom:         attitudeIndicator.bottom
        anchors.right:          attitudeIndicator.left
        anchors.rightMargin:    -attitudeIndicator.width / 2
        width:                  -anchors.rightMargin + compassBezel.width + (_toolsMargin * 2)
        height:                 attitudeIndicator.height * 0.75
        radius:                 2
        color:                  qgcPal.window

        Rectangle {
            id:                     compassBezel
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin:     _toolsMargin
            anchors.left:           parent.left
            width:                  height
            height:                 parent.height - (northLabelBackground.height / 2) - (headingLabelBackground.height / 2)
            radius:                 height / 2
            border.color:           qgcPal.text
            border.width:           1
            color:                  Qt.rgba(0,0,0,0)
        }

        Rectangle {
            id:                         northLabelBackground
            anchors.top:                compassBezel.top
            anchors.topMargin:          -height / 2
            anchors.horizontalCenter:   compassBezel.horizontalCenter
            width:                      northLabel.contentWidth * 1.5
            height:                     northLabel.contentHeight * 1.5
            radius:                     ScreenTools.defaultFontPixelWidth  * 0.25
            color:                      qgcPal.windowShade

            QGCLabel {
                id:                 northLabel
                anchors.centerIn:   parent
                text:               "N"
                color:              qgcPal.text
                font.pointSize:     ScreenTools.smallFontPointSize
            }
        }

        Image {
            id:                 headingNeedle
            anchors.centerIn:   compassBezel
            height:             compassBezel.height * 0.75
            width:              height
            source:             "/custom/img/compass_needle.svg"
            fillMode:           Image.PreserveAspectFit
            sourceSize.height:  height
            transform: [
                Rotation {
                    origin.x:   headingNeedle.width  / 2
                    origin.y:   headingNeedle.height / 2
                    angle:      _heading
                }]
        }

        Rectangle {
            id:                         headingLabelBackground
            anchors.top:                compassBezel.bottom
            anchors.topMargin:          -height / 2
            anchors.horizontalCenter:   compassBezel.horizontalCenter
            width:                      headingLabel.contentWidth * 1.5
            height:                     headingLabel.contentHeight * 1.5
            radius:                     ScreenTools.defaultFontPixelWidth  * 0.25
            color:                      qgcPal.windowShade

            QGCLabel {
                id:                 headingLabel
                anchors.centerIn:   parent
                text:               _heading
                color:              qgcPal.text
                font.pointSize:     ScreenTools.smallFontPointSize
            }
        }
    }

    Rectangle {
        id:                     attitudeIndicator
        visible:                _showPilotCompassOverlay
        anchors.bottomMargin:   _toolsMargin + parentToolInsets.bottomEdgeRightInset
        anchors.rightMargin:    _toolsMargin
        anchors.bottom:         parent.bottom
        anchors.right:          parent.right
        height:                 ScreenTools.defaultFontPixelHeight * 6
        width:                  height
        radius:                 height * 0.5
        color:                  qgcPal.windowShade

        CustomAttitudeWidget {
            size:               parent.height * 0.95
            vehicle:            _activeVehicle
            showHeading:        false
            anchors.centerIn:   parent
        }
    }
    Rectangle {
        id: beginnerStatusBar
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: ScreenTools.defaultFontPixelHeight * 3.7
        width: Math.min(parent.width * 0.44, Math.max(beginnerStatusText.contentWidth + ScreenTools.defaultFontPixelWidth * 4, ScreenTools.defaultFontPixelWidth * 38))
        height: ScreenTools.defaultFontPixelHeight * 2.25
        radius: ScreenTools.defaultFontPixelWidth * 0.5
        color: !_activeVehicle ? "#8A1F11" : (_activeVehicle.armed ? "#7A3E00" : "#0B5D3B")
        border.color: "white"
        border.width: 1
        opacity: 0.92
        z: 5
        visible: false

        QGCLabel {
            id: beginnerStatusText
            anchors.centerIn: parent
            color: "white"
            font.bold: true
            elide: Text.ElideRight
            width: parent.width - ScreenTools.defaultFontPixelWidth * 2
            horizontalAlignment: Text.AlignHCenter
            text: _nextStepText
        }
    }

    Rectangle {
        id: pilotLeftRegion
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.topMargin: ScreenTools.defaultFontPixelHeight * 3.05
        anchors.bottomMargin: _pilotBottomPanelHeight
        width: _pilotLeftPanelWidth
        color: Qt.rgba(0.02, 0.03, 0.04, 0.035)
        border.color: Qt.rgba(1, 1, 1, 0.10)
        border.width: 1
        visible: false
        z: 0
    }

    Rectangle {
        id: pilotLeftRegionTitle
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.leftMargin: ScreenTools.defaultFontPixelWidth * 0.55
        anchors.topMargin: ScreenTools.defaultFontPixelHeight * 0.35
        width: pilotLeftRegionTitleText.contentWidth + ScreenTools.defaultFontPixelWidth * 1.4
        height: ScreenTools.defaultFontPixelHeight * 1.7
        radius: ScreenTools.defaultFontPixelWidth * 0.3
        color: Qt.rgba(0.06, 0.09, 0.13, 0.68)
        border.color: Qt.rgba(1, 1, 1, 0.18)
        border.width: 1
        visible: false

        QGCLabel {
            id: pilotLeftRegionTitleText
            anchors.centerIn: parent
            color: "white"
            text: qsTr("飞行操作区")
            font.pointSize: ScreenTools.smallFontPointSize
        }
    }

    Rectangle {
        id: pilotRightRegion
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.topMargin: ScreenTools.defaultFontPixelHeight * 3.05
        anchors.bottomMargin: _pilotBottomPanelHeight
        width: _pilotRightPanelWidth
        color: Qt.rgba(0.02, 0.03, 0.04, 0.035)
        border.color: Qt.rgba(1, 1, 1, 0.10)
        border.width: 1
        visible: false
        z: 0
    }

    Rectangle {
        id: pilotRightRegionTitle
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.rightMargin: ScreenTools.defaultFontPixelWidth * 0.8
        anchors.topMargin: ScreenTools.defaultFontPixelHeight * 3.2
        width: pilotRightRegionTitleText.contentWidth + ScreenTools.defaultFontPixelWidth * 1.4
        height: ScreenTools.defaultFontPixelHeight * 1.7
        radius: ScreenTools.defaultFontPixelWidth * 0.3
        color: Qt.rgba(0.06, 0.09, 0.13, 0.68)
        border.color: Qt.rgba(1, 1, 1, 0.18)
        border.width: 1
        visible: false

        QGCLabel {
            id: pilotRightRegionTitleText
            anchors.centerIn: parent
            color: "white"
            text: qsTr("设备控制区")
            font.pointSize: ScreenTools.smallFontPointSize
        }
    }

    Rectangle {
        id: pilotBottomRegion
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: _pilotBottomPanelHeight
        color: Qt.rgba(0.02, 0.03, 0.04, 0.28)
        border.color: Qt.rgba(1, 1, 1, 0.18)
        border.width: 1
        visible: false
        z: 0
    }

    Rectangle {
        id: pilotBottomRegionTitle
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: ScreenTools.defaultFontPixelWidth * 0.65
        anchors.bottomMargin: ScreenTools.defaultFontPixelHeight * 0.65
        width: ScreenTools.defaultFontPixelWidth * 8.3
        height: _pilotBottomPanelHeight - ScreenTools.defaultFontPixelHeight * 1.3
        radius: ScreenTools.defaultFontPixelWidth * 0.35
        color: Qt.rgba(0.06, 0.09, 0.13, 0.72)
        border.color: Qt.rgba(1, 1, 1, 0.16)
        border.width: 1
        visible: false

        QGCLabel {
            id: pilotBottomRegionTitleText
            anchors.centerIn: parent
            color: "white"
            text: qsTr("飞行数据区")
            font.pointSize: ScreenTools.smallFontPointSize
        }
    }

    Rectangle {
        id: topStatusHint
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.leftMargin: ScreenTools.defaultFontPixelWidth * 18
        anchors.topMargin: ScreenTools.defaultFontPixelHeight * 0.6
        width: topStatusHintText.contentWidth + ScreenTools.defaultFontPixelWidth * 2.5
        height: ScreenTools.defaultFontPixelHeight * 1.7
        radius: ScreenTools.defaultFontPixelWidth * 0.4
        color: Qt.rgba(0.06, 0.09, 0.13, 0.78)
        border.color: qgcPal.windowShadeLight
        border.width: 1
        visible: _pilotMode && _showNoviceHints

        QGCLabel {
            id: topStatusHintText
            anchors.centerIn: parent
            color: "white"
            text: qsTr("状态区")
            font.pointSize: ScreenTools.smallFontPointSize
        }
    }

    Rectangle {
        id: rightControlHint
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: ScreenTools.defaultFontPixelHeight * 3.4
        anchors.rightMargin: ScreenTools.defaultFontPixelWidth * 8.5
        width: rightControlHintText.contentWidth + ScreenTools.defaultFontPixelWidth * 2
        height: ScreenTools.defaultFontPixelHeight * 1.7
        radius: ScreenTools.defaultFontPixelWidth * 0.4
        color: Qt.rgba(0.06, 0.09, 0.13, 0.78)
        border.color: qgcPal.windowShadeLight
        border.width: 1
        visible: false

        QGCLabel {
            id: rightControlHintText
            anchors.centerIn: parent
            color: "white"
            text: qsTr("设备控制")
            font.pointSize: ScreenTools.smallFontPointSize
        }
    }

    Rectangle {
        id: bottomDataHint
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: ScreenTools.defaultFontPixelHeight * 2.8
        width: bottomDataHintText.contentWidth + ScreenTools.defaultFontPixelWidth * 2
        height: ScreenTools.defaultFontPixelHeight * 1.7
        radius: ScreenTools.defaultFontPixelWidth * 0.4
        color: Qt.rgba(0.06, 0.09, 0.13, 0.78)
        border.color: qgcPal.windowShadeLight
        border.width: 1
        visible: false

        QGCLabel {
            id: bottomDataHintText
            anchors.centerIn: parent
            color: "white"
            text: qsTr("飞行数据")
            font.pointSize: ScreenTools.smallFontPointSize
        }
    }

    Rectangle {
        id: leftActionHint
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: ScreenTools.defaultFontPixelWidth
        anchors.bottomMargin: ScreenTools.defaultFontPixelHeight * 4
        width: leftActionHintText.contentWidth + ScreenTools.defaultFontPixelWidth * 2
        height: ScreenTools.defaultFontPixelHeight * 1.7
        radius: ScreenTools.defaultFontPixelWidth * 0.4
        color: Qt.rgba(0.06, 0.09, 0.13, 0.78)
        border.color: qgcPal.windowShadeLight
        border.width: 1
        visible: false

        QGCLabel {
            id: leftActionHintText
            anchors.centerIn: parent
            color: "white"
            text: qsTr("飞行操作")
            font.pointSize: ScreenTools.smallFontPointSize
        }
    }

}
