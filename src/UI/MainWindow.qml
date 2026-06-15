/****************************************************************************
 *
 * (c) 2009-2020 QGROUNDCONTROL PROJECT <http://www.qgroundcontrol.org>
 *
 * QGroundControl is licensed according to the terms in the file
 * COPYING.md in the root of the source code directory.
 *
 ****************************************************************************/

import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Layouts
import QtQuick.Window
import QtCore

import QGroundControl
import QGroundControl.Palette
import QGroundControl.Controls
import QGroundControl.FactControls
import QGroundControl.ScreenTools
import QGroundControl.FlightDisplay
import QGroundControl.FlightMap

import QGroundControl.UTMSP

/// @brief Native QML top level window
/// All properties defined here are visible to all QML pages.
ApplicationWindow {
    id:             mainWindow
    visible:        true
    property bool   _utmspSendActTrigger: false
    property bool   _utmspStartTelemetry
    property bool   _showModeCenter: false
    property bool   modeCenterShowNoviceHints: modeCenterSettings.showNoviceHints
    property bool   modeCenterHideCustomButton: modeCenterSettings.hideCustomButton

    Settings {
        id: modeCenterSettings
        category: "ModeCenter"

        property bool rememberLastMode: true
        property bool showNoviceHints: true
        property bool hideCustomButton: true
        property bool savedAdvancedMode: false
    }

    Component.onCompleted: {
        if (modeCenterSettings.rememberLastMode) {
            QGroundControl.corePlugin.showAdvancedUI = modeCenterSettings.savedAdvancedMode
        }
        // Start the sequence of first run prompt(s)
        firstRunPromptManager.nextPrompt()
    }

    /// Saves main window position and size and re-opens it in the same position and size next time
    //MainWindowSavedState = 让窗口记住位置和大小，下次启动自动恢复。
    MainWindowSavedState {
        window: mainWindow
    }

    QtObject {
        id: firstRunPromptManager

        property var currentDialog:     null
        property var rgPromptIds:       QGroundControl.corePlugin.firstRunPromptsToShow()
        property int nextPromptIdIndex: 0

        function clearNextPromptSignal() {
            if (currentDialog) {
                currentDialog.closed.disconnect(nextPrompt)
            }
        }

        function nextPrompt() {
            if (nextPromptIdIndex < rgPromptIds.length) {
                var component = Qt.createComponent(QGroundControl.corePlugin.firstRunPromptResource(rgPromptIds[nextPromptIdIndex]));
                currentDialog = component.createObject(mainWindow)
                currentDialog.closed.connect(nextPrompt)
                currentDialog.open()
                nextPromptIdIndex++
            } else {
                currentDialog = null
                showPreFlightChecklistIfNeeded()
            }
        }
    }

    readonly property real      _topBottomMargins:          ScreenTools.defaultFontPixelHeight * 0.5

    //-------------------------------------------------------------------------
    //-- Global Scope Variables

    QtObject {
        id: globals

        readonly property var       activeVehicle:                  QGroundControl.multiVehicleManager.activeVehicle
        readonly property real      defaultTextHeight:              ScreenTools.defaultFontPixelHeight
        readonly property real      defaultTextWidth:               ScreenTools.defaultFontPixelWidth
        readonly property var       planMasterControllerFlyView:    flyView.planController
        readonly property var       guidedControllerFlyView:        flyView.guidedController

        // Number of QGCTextField's with validation errors. Used to prevent closing panels with validation errors.
        property int                validationErrorCount:           0 

        // Property to manage RemoteID quick access to settings page
        property bool               commingFromRIDIndicator:        false
    }

    /// Default color palette used throughout the UI
    QGCPalette { id: qgcPal; colorGroupEnabled: true }

    //-------------------------------------------------------------------------
    //-- Actions

    signal armVehicleRequest
    signal forceArmVehicleRequest
    signal disarmVehicleRequest
    signal vtolTransitionToFwdFlightRequest
    signal vtolTransitionToMRFlightRequest
    signal showPreFlightChecklistIfNeeded

    //-------------------------------------------------------------------------
    //-- Global Scope Functions

    // This function is used to prevent view switching if there are validation errors
    function allowViewSwitch(previousValidationErrorCount = 0) {
        // Run validation on active focus control to ensure it is valid before switching views
        if (mainWindow.activeFocusControl instanceof FactTextField) {
            mainWindow.activeFocusControl._onEditingFinished()
        }
        return globals.validationErrorCount <= previousValidationErrorCount
    }

    function showPlanView() {
        toolDrawer.visible = false
        groundStationShell.currentIndex = 1
        flyView.visible = false
        planView.visible = true
        planView.simplifiedMissionUi = true
        missionSketchOverlay.visible = true
    }

    function showAdvancedPlanEditor() {
        toolDrawer.visible = false
        groundStationShell.currentIndex = 1
        flyView.visible = false
        planView.visible = true
        planView.simplifiedMissionUi = false
        missionSketchOverlay.visible = false
    }

    function showFlyView() {
        toolDrawer.visible = false
        groundStationShell.currentIndex = 2
        flyView.visible = true
        planView.visible = false
        missionSketchOverlay.visible = false
    }

    function showTool(toolTitle, toolSource, toolIcon) {
        toolDrawer.backIcon     = flyView.visible ? "/qmlimages/PaperPlane.svg" : "/qmlimages/Plan.svg"
        toolDrawer.toolTitle    = toolTitle
        toolDrawer.toolSource   = toolSource
        toolDrawer.toolIcon     = toolIcon
        toolDrawer.visible      = true
    }

    function showAnalyzeTool() {
        showTool(qsTr("飞行数据分析"), "qrc:/qml/QGroundControl/AnalyzeView/AnalyzeView.qml", "/qmlimages/Analyze.svg")
    }

    function showGroundStationWorkbench() {
        groundStationShell.currentIndex = 0
        mainWindow.showTool(qsTr("连接配置"), "qrc:/qml/QGroundControl/MainWindow/ConnectionWorkspace.qml", "/qmlimages/Connect.svg")
    }

    function showVehicleStatusWorkspace() {
        showTool(qsTr("状态监控"), "qrc:/qml/QGroundControl/MainWindow/VehicleStatusWorkspace.qml", "/qmlimages/Analyze.svg")
    }

    function showCommunicationWorkspace() {
        showTool(qsTr("通信连接"), "qrc:/qml/QGroundControl/MainWindow/CommunicationWorkspace.qml", "/qmlimages/Connect.svg")
    }

    function showFormationWorkspace() {
        showTool(qsTr("编队控制"), "qrc:/qml/QGroundControl/MainWindow/FormationWorkspace.qml", "/qmlimages/Plan.svg")
    }

    function showLogReplayWorkspace() {
        showTool(qsTr("日志回放"), "qrc:/qml/QGroundControl/MainWindow/LogReplayWorkspace.qml", "/qmlimages/Analyze.svg")
    }

    function showVehicleConfig() {
        showTool(qsTr("飞机配置"), "qrc:/qml/QGroundControl/VehicleSetup/SetupView.qml", "/qmlimages/Gears.svg")
    }

    function showVehicleConfigParametersPage() {
        showVehicleConfig()
        toolDrawerLoader.item.showParametersPanel()
    }

    function showKnownVehicleComponentConfigPage(knownVehicleComponent) {
        showVehicleConfig()
        let vehicleComponent = globals.activeVehicle.autopilotPlugin.findKnownVehicleComponent(knownVehicleComponent)
        if (vehicleComponent) {
            toolDrawerLoader.item.showVehicleComponentPanel(vehicleComponent)
        }
    }

    function showSettingsTool(settingsPage = "") {
        showTool(qsTr("系统设置"), "qrc:/qml/QGroundControl/Controls/AppSettings.qml", "/res/QGCLogoWhite")
        if (settingsPage !== "") {
            toolDrawerLoader.item.showSettingsPage(settingsPage)
        }
    }

    //-------------------------------------------------------------------------
    //-- Global simple message dialog

    function showMessageDialog(dialogTitle, dialogText, buttons = Dialog.Ok, acceptFunction = null, closeFunction = null) {
        simpleMessageDialogComponent.createObject(mainWindow, { title: dialogTitle, text: dialogText, buttons: buttons, acceptFunction: acceptFunction, closeFunction: closeFunction }).open()
    }

    function confirmSketchAction(dialogTitle, dialogText, acceptFunction) {
        showMessageDialog(dialogTitle, dialogText, Dialog.Yes | Dialog.No, acceptFunction)
    }

    // This variant is only meant to be called by QGCApplication
    function _showMessageDialog(dialogTitle, dialogText) {
        showMessageDialog(dialogTitle, dialogText)
    }

    Component {
        id: simpleMessageDialogComponent

        QGCSimpleMessageDialog {
        }
    }

    component SketchButton: Rectangle {
        property alias text: buttonLabel.text
        property string icon: ""
        property string disabledReason: ""
        property bool highlight: false
        property bool danger: false
        signal clicked

        Layout.fillWidth:       true
        Layout.preferredHeight: ScreenTools.defaultFontPixelHeight * 2.75
        radius:                 ScreenTools.defaultFontPixelWidth * 0.35
        color:                  !enabled ? Qt.rgba(1, 1, 1, 0.06) :
                                danger ? (mouseArea.containsMouse ? Qt.rgba(0.78, 0.18, 0.16, 1) : Qt.rgba(0.62, 0.12, 0.12, 1)) :
                                highlight ? (mouseArea.containsMouse ? Qt.rgba(0.03, 0.70, 0.56, 1) : Qt.rgba(0.02, 0.62, 0.50, 1)) :
                                mouseArea.containsMouse ? Qt.rgba(1, 1, 1, 0.18) : Qt.rgba(1, 1, 1, 0.10)
        border.width:           1
        border.color:           !enabled ? Qt.rgba(1, 1, 1, 0.12) :
                                danger ? Qt.rgba(1, 0.48, 0.43, 0.7) :
                                highlight ? Qt.rgba(0.35, 1, 0.85, 0.7) : Qt.rgba(1, 1, 1, 0.22)
        opacity:                enabled ? 1 : 0.55
        ToolTip.visible:        !enabled && disabledReason !== "" && mouseArea.containsMouse
        ToolTip.text:           disabledReason
        ToolTip.delay:          350

        MouseArea {
            id:                 mouseArea
            anchors.fill:       parent
            hoverEnabled:       true
            cursorShape:        parent.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: {
                if (parent.enabled) {
                    parent.clicked()
                }
            }
        }

        RowLayout {
            anchors.fill:       parent
            anchors.leftMargin:  ScreenTools.defaultFontPixelWidth * 1.0
            anchors.rightMargin: ScreenTools.defaultFontPixelWidth * 1.0
            spacing:            ScreenTools.defaultFontPixelWidth * 0.65

            QGCLabel {
                visible:            icon !== ""
                text:               icon
                color:              "white"
                font.bold:          true
                horizontalAlignment: Text.AlignHCenter
                Layout.preferredWidth: ScreenTools.defaultFontPixelWidth * 1.4
            }

            QGCLabel {
                id:                 buttonLabel
                Layout.fillWidth:   true
                color:              "white"
                font.bold:          highlight || danger
                horizontalAlignment: icon === "" ? Text.AlignHCenter : Text.AlignLeft
                elide:              Text.ElideRight
            }
        }
    }

    component SketchInfoRow: RowLayout {
        property string label: ""
        property string value: ""
        property color valueColor: "white"

        Layout.fillWidth: true

        QGCLabel {
            Layout.fillWidth:   true
            text:               label
            color:              Qt.rgba(1, 1, 1, 0.68)
        }

        QGCLabel {
            text:               value
            color:              valueColor
            font.bold:          true
        }
    }

    component SketchNotice: Rectangle {
        property alias text: noticeLabel.text
        property string icon: "i"
        property color accentColor: Qt.rgba(0.20, 0.52, 0.86, 1)

        Layout.fillWidth:       true
        Layout.preferredHeight: noticeLabel.implicitHeight + ScreenTools.defaultFontPixelHeight * 1.2
        radius:                 ScreenTools.defaultFontPixelWidth * 0.35
        color:                  Qt.rgba(accentColor.r, accentColor.g, accentColor.b, 0.16)
        border.width:           1
        border.color:           Qt.rgba(accentColor.r, accentColor.g, accentColor.b, 0.48)

        RowLayout {
            anchors.fill:       parent
            anchors.margins:    ScreenTools.defaultFontPixelWidth * 0.8
            spacing:            ScreenTools.defaultFontPixelWidth * 0.7

            Rectangle {
                Layout.preferredWidth:  ScreenTools.defaultFontPixelHeight * 1.55
                Layout.preferredHeight: ScreenTools.defaultFontPixelHeight * 1.55
                radius:                 width / 2
                color:                  accentColor

                QGCLabel {
                    anchors.centerIn:   parent
                    text:               icon
                    color:              "white"
                    font.bold:          true
                    font.pointSize:     ScreenTools.smallFontPointSize
                }
            }

            QGCLabel {
                id:                 noticeLabel
                Layout.fillWidth:   true
                color:              "white"
                wrapMode:           Text.WordWrap
            }
        }
    }

    component SketchSectionHeader: QGCLabel {
        Layout.fillWidth:   true
        color:              Qt.rgba(1, 1, 1, 0.88)
        font.bold:          true
        font.pointSize:     ScreenTools.smallFontPointSize
    }

    component SketchStepRow: RowLayout {
        property int number: 1
        property string title: ""
        property string detail: ""
        property bool active: false
        property bool complete: false

        Layout.fillWidth: true
        spacing:          ScreenTools.defaultFontPixelWidth * 0.75

        Rectangle {
            Layout.preferredWidth:  ScreenTools.defaultFontPixelHeight * 1.65
            Layout.preferredHeight: ScreenTools.defaultFontPixelHeight * 1.65
            radius:                 width / 2
            color:                  complete ? Qt.rgba(0.02, 0.62, 0.50, 1) : active ? Qt.rgba(0.20, 0.52, 0.86, 1) : Qt.rgba(1, 1, 1, 0.12)
            border.width:           1
            border.color:           active || complete ? Qt.rgba(1, 1, 1, 0.45) : Qt.rgba(1, 1, 1, 0.18)

            QGCLabel {
                anchors.centerIn:   parent
                text:               complete ? "✓" : number.toString()
                color:              "white"
                font.bold:          true
                font.pointSize:     ScreenTools.smallFontPointSize
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing:          0

            QGCLabel {
                Layout.fillWidth:   true
                text:               title
                color:              "white"
                font.bold:          active || complete
                elide:              Text.ElideRight
            }

            QGCLabel {
                Layout.fillWidth:   true
                text:               detail
                color:              Qt.rgba(1, 1, 1, 0.60)
                font.pointSize:     ScreenTools.smallFontPointSize
                wrapMode:           Text.WordWrap
            }
        }
    }

    property bool _forceClose: false

    function finishCloseProcess() {
        _forceClose = true
        // For some reason on the Qml side Qt doesn't automatically disconnect a signal when an object is destroyed.
        // So we have to do it ourselves otherwise the signal flows through on app shutdown to an object which no longer exists.
        firstRunPromptManager.clearNextPromptSignal()
        QGroundControl.linkManager.shutdown()
        QGroundControl.videoManager.stopVideo();
        mainWindow.close()
    }

    // Check for things which should prevent the app from closing
    //  Returns true if it is OK to close
    readonly property int _skipUnsavedMissionCheckMask: 0x01
    readonly property int _skipPendingParameterWritesCheckMask: 0x02
    readonly property int _skipActiveConnectionsCheckMask: 0x04
    property int _closeChecksToSkip: 0
    function performCloseChecks() {
        if (!(_closeChecksToSkip & _skipUnsavedMissionCheckMask) && !checkForUnsavedMission()) {
            return false
        }
        if (!(_closeChecksToSkip & _skipPendingParameterWritesCheckMask) && !checkForPendingParameterWrites()) {
            return false
        }
        if (!(_closeChecksToSkip & _skipActiveConnectionsCheckMask) && !checkForActiveConnections()) {
            return false
        }
        finishCloseProcess()
        return true
    }

    property string closeDialogTitle: qsTr("Close %1").arg(QGroundControl.appName)

    function checkForUnsavedMission() {
        if (planView._planMasterController.dirty) {
            showMessageDialog(closeDialogTitle,
                              qsTr("You have a mission edit in progress which has not been saved/sent. If you close you will lose changes. Are you sure you want to close?"),
                              Dialog.Yes | Dialog.No,
                              function() { _closeChecksToSkip |= _skipUnsavedMissionCheckMask; performCloseChecks() })
            return false
        } else {
            return true
        }
    }

    function checkForPendingParameterWrites() {
        for (var index=0; index<QGroundControl.multiVehicleManager.vehicles.count; index++) {
            if (QGroundControl.multiVehicleManager.vehicles.get(index).parameterManager.pendingWrites) {
                mainWindow.showMessageDialog(closeDialogTitle,
                    qsTr("You have pending parameter updates to a vehicle. If you close you will lose changes. Are you sure you want to close?"),
                    Dialog.Yes | Dialog.No,
                    function() { _closeChecksToSkip |= _skipPendingParameterWritesCheckMask; performCloseChecks() })
                return false
            }
        }
        return true
    }

    function checkForActiveConnections() {
        if (QGroundControl.multiVehicleManager.activeVehicle) {
            mainWindow.showMessageDialog(closeDialogTitle,
                qsTr("There are still active connections to vehicles. Are you sure you want to exit?"),
                Dialog.Yes | Dialog.No,
                function() { _closeChecksToSkip |= _skipActiveConnectionsCheckMask; performCloseChecks() })
            return false
        } else {
            return true
        }
    }

    onClosing: (close) => {
        if (!_forceClose) {
            _closeChecksToSkip = 0
            close.accepted = performCloseChecks()
        }
    }

    background: Rectangle {
        anchors.fill:   parent
        color:          QGroundControl.globalPalette.window
    }

    FlyView {
        id:                     flyView
        anchors.left:           groundStationShell.right
        anchors.right:          parent.right
        anchors.top:            parent.top
        anchors.bottom:         parent.bottom
        visible:                false
        utmspActTrigger:        _utmspSendActTrigger
        externalPlanController: planView._planMasterController
    }

    PlanView {
        id:             planView
        anchors.left:   groundStationShell.right
        anchors.right:  parent.right
        anchors.top:    parent.top
        anchors.bottom: parent.bottom
        visible:        false
        simplifiedMissionUi: true
    }

    Rectangle {
        id:             missionSketchOverlay
        anchors.left:   groundStationShell.right
        anchors.top:    parent.top
        anchors.bottom: parent.bottom
        width:          ScreenTools.defaultFontPixelWidth * 23
        visible:        false
        z:              50
        color:          Qt.rgba(0.06, 0.08, 0.10, 0.92)
        border.width:   1
        border.color:   Qt.rgba(1, 1, 1, 0.20)

        property bool missionHasPoints: planView.simplifiedWaypointCount > 0
        property string nextStepText: !missionHasPoints ? qsTr("先拖动地图到任务起点，然后添加起飞点或航点。") :
                                      planView.simplifiedDirty ? qsTr("任务已有修改，保存后再上传到飞机。") :
                                      planView.simplifiedCanUpload ? qsTr("任务已就绪，可以上传到飞机。") :
                                      qsTr("继续检查连接状态或完善航点。")

        Flickable {
            id:                 missionSketchFlickable
            anchors.fill:       parent
            anchors.margins:    ScreenTools.defaultFontPixelWidth
            contentWidth:       width
            contentHeight:      missionSketchColumn.implicitHeight
            clip:               true
            boundsBehavior:     Flickable.StopAtBounds

            MouseArea {
                anchors.fill:       parent
                acceptedButtons:    Qt.NoButton
                hoverEnabled:       true
                z:                  10

                onWheel: (wheel) => {
                    var maxContentY = Math.max(0, missionSketchFlickable.contentHeight - missionSketchFlickable.height)
                    missionSketchFlickable.contentY = Math.max(0, Math.min(maxContentY, missionSketchFlickable.contentY - wheel.angleDelta.y))
                    wheel.accepted = true
                }
            }

        ColumnLayout {
            id:                 missionSketchColumn
            width:              parent.width
            spacing:            ScreenTools.defaultFontPixelHeight * 0.65

            RowLayout {
                Layout.fillWidth:   true

                QGCLabel {
                    Layout.fillWidth:   true
                    text:               qsTr("航线规划")
                    color:              "white"
                    font.bold:          true
                    font.pointSize:     ScreenTools.mediumFontPointSize
                    elide:              Text.ElideRight
                }

                Rectangle {
                    Layout.preferredWidth:  statusText.implicitWidth + ScreenTools.defaultFontPixelWidth * 1.4
                    Layout.preferredHeight: ScreenTools.defaultFontPixelHeight * 1.65
                    radius:                 ScreenTools.defaultFontPixelWidth * 0.25
                    color:                  planView.simplifiedCanDownload ? Qt.rgba(0.02, 0.62, 0.50, 0.20) : Qt.rgba(1, 0.73, 0.22, 0.18)
                    border.width:           1
                    border.color:           planView.simplifiedCanDownload ? Qt.rgba(0.35, 1, 0.85, 0.45) : Qt.rgba(1, 0.73, 0.22, 0.45)

                    QGCLabel {
                        id:                 statusText
                        anchors.centerIn:   parent
                        text:               planView.simplifiedCanDownload ? qsTr("已连接") : qsTr("离线")
                        color:              "white"
                        font.bold:          true
                        font.pointSize:     ScreenTools.smallFontPointSize
                    }
                }
            }

            Rectangle {
                Layout.fillWidth:       true
                Layout.preferredHeight: ScreenTools.defaultFontPixelHeight * 2.2
                radius:                 ScreenTools.defaultFontPixelWidth * 0.25
                color:                  Qt.rgba(0.20, 0.52, 0.86, 0.18)
                border.width:           1
                border.color:           Qt.rgba(0.20, 0.52, 0.86, 0.45)

                RowLayout {
                    anchors.fill:       parent
                    anchors.leftMargin: ScreenTools.defaultFontPixelWidth * 0.8
                    anchors.rightMargin: ScreenTools.defaultFontPixelWidth * 0.8
                    spacing:            ScreenTools.defaultFontPixelWidth * 0.5

                    QGCLabel {
                        text:               qsTr("规划目标")
                        color:              Qt.rgba(1, 1, 1, 0.70)
                        font.pointSize:     ScreenTools.smallFontPointSize
                    }

                    QGCLabel {
                        Layout.fillWidth:   true
                        text:               planView.simplifiedVehicleName
                        color:              "white"
                        font.bold:          true
                        horizontalAlignment: Text.AlignRight
                        elide:              Text.ElideRight
                    }
                }
            }

            QGCLabel {
                Layout.fillWidth:   true
                text:               missionSketchOverlay.nextStepText
                color:              Qt.rgba(1, 1, 1, 0.72)
                wrapMode:           Text.WordWrap
            }

            SketchNotice {
                visible:        !planView.simplifiedCanDownload
                icon:           "!"
                accentColor:    Qt.rgba(1, 0.63, 0.18, 1)
                text:           qsTr("当前是离线编辑。可以先规划和保存任务，连接飞机后再下载或上传。")
            }

            SketchNotice {
                visible:        planView.simplifiedDirty
                icon:           "*"
                accentColor:    Qt.rgba(0.20, 0.52, 0.86, 1)
                text:           qsTr("任务有未保存更改。建议先保存，再上传到飞机。")
            }

            SketchNotice {
                visible:        planView.simplifiedCanUpload && !planView.simplifiedDirty
                icon:           "✓"
                accentColor:    Qt.rgba(0.02, 0.62, 0.50, 1)
                text:           qsTr("任务已准备好。上传前请确认飞机在安全区域，螺旋桨附近无人。")
            }

            SketchNotice {
                visible:        QGroundControl.multiVehicleManager.vehicles.count > 1
                icon:           "2"
                accentColor:    Qt.rgba(0.20, 0.52, 0.86, 1)
                text:           qsTr("多机模式下，右侧选中的当前飞机就是航线规划目标。请先选飞机，再规划或上传。")
            }

            Rectangle {
                Layout.fillWidth:       true
                Layout.preferredHeight: ScreenTools.defaultFontPixelHeight * 8.2
                radius:                 ScreenTools.defaultFontPixelWidth * 0.35
                color:                  Qt.rgba(1, 1, 1, 0.07)
                border.width:           1
                border.color:           Qt.rgba(1, 1, 1, 0.16)

                ColumnLayout {
                    anchors.fill:       parent
                    anchors.margins:    ScreenTools.defaultFontPixelWidth
                    spacing:            ScreenTools.defaultFontPixelHeight * 0.45

                    SketchStepRow {
                        number:     1
                        title:      qsTr("定位任务区域")
                        detail:     qsTr("拖动地图，让目标位置在地图中心。")
                        active:     !missionSketchOverlay.missionHasPoints
                        complete:   missionSketchOverlay.missionHasPoints
                    }
                    SketchStepRow {
                        number:     2
                        title:      qsTr("添加航点")
                        detail:     qsTr("先设置起飞点，再按顺序添加航点。")
                        active:     missionSketchOverlay.missionHasPoints && planView.simplifiedDirty
                        complete:   missionSketchOverlay.missionHasPoints && !planView.simplifiedDirty
                    }
                    SketchStepRow {
                        number:     3
                        title:      qsTr("保存并上传")
                        detail:     planView.simplifiedCanUpload ? qsTr("连接正常时上传到飞机。") : qsTr("需要连接飞机后才能上传。")
                        active:     missionSketchOverlay.missionHasPoints && !planView.simplifiedDirty && !planView.simplifiedCanUpload
                        complete:   planView.simplifiedCanUpload && !planView.simplifiedDirty
                    }
                }
            }

            SketchSectionHeader { text: qsTr("航点编辑") }

            SketchButton {
                text: qsTr("添加航点")
                icon: "+"
                onClicked: planView.simplifiedAddWaypoint()
            }
            SketchButton {
                text: qsTr("添加起飞点")
                icon: "⇧"
                enabled: planView.simplifiedCanInsertTakeoff
                disabledReason: qsTr("当前图层或任务状态下不能添加起飞点")
                onClicked: planView.simplifiedAddTakeoff()
            }
            SketchButton {
                text: qsTr("添加降落/返航点")
                icon: "⌂"
                enabled: planView.simplifiedCanInsertLand
                disabledReason: qsTr("请先添加起飞点和航点")
                onClicked: planView.simplifiedAddLand()
            }
            SketchButton {
                text: qsTr("删除当前点")
                icon: "−"
                enabled: planView.simplifiedCanDeleteCurrent
                disabledReason: qsTr("请先选择一个航点")
                danger: true
                onClicked: planView.simplifiedDeleteCurrentItem()
            }
            SketchButton {
                text: planView.simplifiedCanInsertROI && planView._missionController.isROIActive ? qsTr("结束兴趣点") : qsTr("添加兴趣点")
                icon: "◎"
                enabled: planView.simplifiedCanInsertROI
                disabledReason: qsTr("请切换到可编辑的航线任务图层")
                onClicked: planView.simplifiedAddROI()
            }
            SketchButton {
                text: qsTr("添加") + planView.simplifiedPatternName
                icon: "▧"
                enabled: planView.simplifiedCanInsertPattern
                disabledReason: qsTr("当前图层不支持区域任务")
                onClicked: planView.simplifiedAddPattern()
            }
            SketchButton {
                text: qsTr("适配航线视图")
                icon: "⌖"
                enabled: planView.simplifiedWaypointCount > 0
                disabledReason: qsTr("请先添加航点")
                onClicked: planView.simplifiedFitMission()
            }
            SketchButton {
                text: qsTr("清空航线")
                icon: "×"
                enabled: planView.simplifiedWaypointCount > 0
                disabledReason: qsTr("当前没有航点可清空")
                danger: true
                onClicked: mainWindow.confirmSketchAction(qsTr("清空航线"),
                                                          qsTr("这会删除当前任务中的航点、起降点和区域任务。确认清空？"),
                                                          function() { planView.simplifiedClearMission() })
            }

            Rectangle {
                Layout.fillWidth:       true
                Layout.preferredHeight: 1
                color:                  Qt.rgba(1, 1, 1, 0.20)
            }

            SketchSectionHeader { text: qsTr("任务摘要") }

            SketchInfoRow { label: qsTr("航点数量"); value: planView.simplifiedWaypointCount.toString() }
            SketchInfoRow { label: qsTr("默认高度"); value: planView.simplifiedDefaultAltitude }
            SketchInfoRow { label: qsTr("当前图层"); value: planView.simplifiedLayerName }
            SketchInfoRow {
                label:      qsTr("任务状态")
                value:      planView.simplifiedDirty ? qsTr("有未保存更改") : qsTr("已同步")
                valueColor: planView.simplifiedDirty ? Qt.rgba(1, 0.73, 0.22, 1) : Qt.rgba(0.35, 1, 0.85, 1)
            }
            SketchInfoRow {
                label:      qsTr("连接状态")
                value:      planView.simplifiedCanDownload ? qsTr("已连接") : qsTr("离线编辑")
                valueColor: planView.simplifiedCanDownload ? Qt.rgba(0.35, 1, 0.85, 1) : Qt.rgba(1, 0.73, 0.22, 1)
            }

            Rectangle {
                Layout.fillWidth:       true
                Layout.preferredHeight: 1
                color:                  Qt.rgba(1, 1, 1, 0.20)
            }

            SketchSectionHeader { text: qsTr("任务文件与飞机") }

            SketchButton {
                text: qsTr("打开任务")
                icon: "↥"
                onClicked: planView.simplifiedLoadMission()
            }
            SketchButton {
                text: qsTr("下载任务")
                icon: "↓"
                enabled: planView.simplifiedCanDownload
                disabledReason: qsTr("请先连接飞机")
                onClicked: mainWindow.confirmSketchAction(qsTr("下载任务"),
                                                          qsTr("下载会用飞机上的任务覆盖当前编辑内容。确认继续？"),
                                                          function() { planView.simplifiedDownloadMission() })
            }
            SketchButton {
                text: qsTr("保存任务")
                icon: "✓"
                enabled: planView.simplifiedCanSave
                disabledReason: qsTr("当前没有可保存的任务")
                onClicked: planView.simplifiedSaveMission()
            }
            SketchButton {
                text: qsTr("导出 KML")
                icon: "K"
                enabled: planView.simplifiedCanSave
                disabledReason: qsTr("当前没有可导出的任务")
                onClicked: planView.simplifiedSaveKmlMission()
            }
            SketchButton {
                text: qsTr("上传任务")
                icon: "↑"
                enabled: planView.simplifiedCanUpload
                disabledReason: qsTr("请先连接飞机并确认任务不为空")
                highlight: true
                onClicked: mainWindow.confirmSketchAction(qsTr("上传任务"),
                                                          qsTr("即将把当前航线任务上传到飞机。请确认航点、高度和起降区域无误。"),
                                                          function() { planView.simplifiedUploadMission() })
            }

            Rectangle {
                Layout.fillWidth:       true
                Layout.preferredHeight: 1
                color:                  Qt.rgba(1, 1, 1, 0.20)
            }

            SketchSectionHeader { text: qsTr("图层与模式") }

            SketchButton {
                text: qsTr("航线任务")
                icon: "1"
                highlight: planView._editingLayer === planView._layerMission
                onClicked: planView.simplifiedShowMissionLayer()
            }
            SketchButton {
                text: qsTr("电子围栏")
                icon: "□"
                enabled: !QGroundControl.utmspSupported
                disabledReason: qsTr("当前 UTM 服务模式下不可编辑电子围栏")
                highlight: planView._editingLayer === planView._layerGeoFence
                onClicked: planView.simplifiedShowFenceLayer()
            }
            SketchButton {
                text: qsTr("备降点")
                icon: "R"
                highlight: planView._editingLayer === planView._layerRallyPoints
                onClicked: planView.simplifiedShowRallyLayer()
            }
            SketchButton {
                text: qsTr("高级编辑")
                icon: "…"
                onClicked: mainWindow.showAdvancedPlanEditor()
            }

            Item { Layout.fillHeight: true }

            QGCLabel {
                Layout.fillWidth:   true
                text:               qsTr("说明：航点会添加到当前地图中心位置，拖动地图后再点击可快速规划。")
                color:              Qt.rgba(1, 1, 1, 0.60)
                wrapMode:           Text.WordWrap
                font.pointSize:     ScreenTools.smallFontPointSize
            }
        }
        }
    }

    GroundStationWorkbench {
        id:             groundStationShell
        anchors.left:   parent.left
        anchors.top:    parent.top
        anchors.bottom: parent.bottom
        visible:        true

        onModeCenterRequested: {
            mainWindow.showModeSwitchDialog()
        }
        onSerialConfigRequested: {
            currentIndex = 0
            missionSketchOverlay.visible = false
            mainWindow.showGroundStationWorkbench()
        }
        onPlanViewRequested: mainWindow.showPlanView()
        onFlyViewRequested: mainWindow.showFlyView()
        onStatusViewRequested: {
            currentIndex = 3
            missionSketchOverlay.visible = false
            mainWindow.showVehicleStatusWorkspace()
        }
        onAnalyzeRequested: {
            currentIndex = 4
            missionSketchOverlay.visible = false
            mainWindow.showAnalyzeTool()
        }
        onVehicleConfigRequested: {
            currentIndex = 5
            missionSketchOverlay.visible = false
            mainWindow.showVehicleConfig()
        }
        onSettingsRequested: {
            currentIndex = 6
            missionSketchOverlay.visible = false
            mainWindow.showSettingsTool()
        }

        Component.onCompleted: {
            currentIndex = 0
            missionSketchOverlay.visible = false
            mainWindow.showGroundStationWorkbench()
        }
    }

    footer: LogReplayStatusBar {
        visible: QGroundControl.settingsManager.flyViewSettings.showLogReplayStatusBar.rawValue
    }

    Rectangle {
        id:                 modeCenterOverlay
        anchors.fill:       parent
        visible:            _showModeCenter
        z:                  9999
        color:              qgcPal.window

        property bool pendingAdvancedMode: QGroundControl.corePlugin.showAdvancedUI
        property bool pendingRememberLastMode: modeCenterSettings.rememberLastMode
        property bool pendingShowNoviceHints: modeCenterSettings.showNoviceHints
        property bool pendingHideCustomButton: modeCenterSettings.hideCustomButton
        property bool hasPendingModeChange: pendingAdvancedMode !== QGroundControl.corePlugin.showAdvancedUI
        property bool hasPendingOptionChange: pendingRememberLastMode !== modeCenterSettings.rememberLastMode ||
                                              pendingShowNoviceHints !== modeCenterSettings.showNoviceHints ||
                                              pendingHideCustomButton !== modeCenterSettings.hideCustomButton
        property bool hasPendingChange: hasPendingModeChange || hasPendingOptionChange

        onVisibleChanged: {
            if (visible) {
                pendingAdvancedMode = QGroundControl.corePlugin.showAdvancedUI
                pendingRememberLastMode = modeCenterSettings.rememberLastMode
                pendingShowNoviceHints = modeCenterSettings.showNoviceHints
                pendingHideCustomButton = modeCenterSettings.hideCustomButton
            }
        }

        ColumnLayout {
            anchors.fill:   parent
            spacing:        0

            Rectangle {
                Layout.fillWidth:       true
                Layout.preferredHeight: ScreenTools.defaultFontPixelHeight * 4.3
                color:                  qgcPal.windowShade

                RowLayout {
                    anchors.fill:       parent
                    anchors.margins:    ScreenTools.defaultFontPixelWidth * 1.5
                    spacing:            ScreenTools.defaultFontPixelWidth

                    QGCButton {
                        text:       qsTr("返回")
                        onClicked:  _showModeCenter = false
                    }

                    Item { Layout.fillWidth: true }

                    QGCLabel {
                        text:                   qsTr("模式中心")
                        font.bold:              true
                        font.pointSize:         ScreenTools.largeFontPointSize
                        horizontalAlignment:    Text.AlignHCenter
                    }

                    Item { Layout.fillWidth: true }

                    QGCLabel {
                        text:   qsTr("当前：%1").arg(QGroundControl.corePlugin.showAdvancedUI ? qsTr("维护模式") : qsTr("飞手模式"))
                        color:  qgcPal.text
                    }
                }
            }

            Rectangle {
                Layout.fillWidth:       true
                Layout.preferredHeight: 1
                color:                  qgcPal.windowShadeLight
            }

            Flickable {
                Layout.fillWidth:   true
                Layout.fillHeight:  true
                contentWidth:       width
                contentHeight:      modeCenterLayout.implicitHeight
                clip:               true

                ColumnLayout {
                    id:         modeCenterLayout
                    width:      parent.width
                    spacing:    0

                    ColumnLayout {
                        Layout.fillWidth:       true
                        Layout.leftMargin:      ScreenTools.defaultFontPixelWidth * 2
                        Layout.rightMargin:     ScreenTools.defaultFontPixelWidth * 2
                        Layout.topMargin:       ScreenTools.defaultFontPixelHeight * 1.2
                        Layout.bottomMargin:    ScreenTools.defaultFontPixelHeight
                        spacing:                ScreenTools.defaultFontPixelHeight * 0.35

                        QGCLabel {
                            text:           qsTr("选择你当前的工作模式")
                            font.bold:      true
                            font.pointSize: ScreenTools.mediumFontPointSize
                        }

                        QGCLabel {
                            Layout.fillWidth:   true
                            wrapMode:           Text.WordWrap
                            text:               qsTr("飞手模式适合日常飞行，维护模式适合配置、调试和分析。")
                            color:              qgcPal.text
                        }
                    }

                    Rectangle {
                        Layout.fillWidth:       true
                        Layout.preferredHeight: 1
                        color:                  qgcPal.windowShadeLight
                    }

                    RowLayout {
                        Layout.fillWidth:       true
                        Layout.leftMargin:      ScreenTools.defaultFontPixelWidth * 2
                        Layout.rightMargin:     ScreenTools.defaultFontPixelWidth * 2
                        Layout.topMargin:       ScreenTools.defaultFontPixelHeight * 1.2
                        Layout.bottomMargin:    ScreenTools.defaultFontPixelHeight * 1.2
                        spacing:                ScreenTools.defaultFontPixelWidth * 1.2

                        Rectangle {
                            id:                     pilotModeCard
                            Layout.fillWidth:       true
                            Layout.preferredHeight: ScreenTools.defaultFontPixelHeight * 16
                            radius:                 ScreenTools.defaultFontPixelWidth * 0.5
                            color:                  modeCenterOverlay.pendingAdvancedMode ? qgcPal.windowShade : Qt.rgba(qgcPal.buttonHighlight.r, qgcPal.buttonHighlight.g, qgcPal.buttonHighlight.b, 0.20)
                            border.width:           2
                            border.color:           modeCenterOverlay.pendingAdvancedMode ? qgcPal.windowShadeLight : qgcPal.buttonHighlight

                            MouseArea {
                                anchors.fill:   parent
                                enabled:        modeCenterOverlay.pendingAdvancedMode
                                onClicked:      modeCenterOverlay.pendingAdvancedMode = false
                            }

                            ColumnLayout {
                                anchors.fill:       parent
                                anchors.margins:    ScreenTools.defaultFontPixelWidth * 1.3
                                spacing:            ScreenTools.defaultFontPixelHeight * 0.45

                                QGCLabel {
                                    text:           qsTr("飞手模式")
                                    font.bold:      true
                                    font.pointSize: ScreenTools.largeFontPointSize
                                }

                                QGCLabel {
                                    visible:            !modeCenterOverlay.pendingAdvancedMode
                                    text:               QGroundControl.corePlugin.showAdvancedUI ? qsTr("准备切换") : qsTr("当前使用中")
                                    color:              qgcPal.buttonHighlight
                                    font.bold:          true
                                }

                                QGCLabel {
                                    Layout.fillWidth:   true
                                    wrapMode:           Text.WordWrap
                                    text:               qsTr("只显示核心飞行按钮")
                                }

                                QGCLabel {
                                    Layout.fillWidth:   true
                                    wrapMode:           Text.WordWrap
                                    text:               qsTr("更适合新手和现场操作")
                                }

                                QGCLabel {
                                    Layout.fillWidth:   true
                                    wrapMode:           Text.WordWrap
                                    color:              qgcPal.text
                                    text:               qsTr("可用：飞行操作、地图、飞行数据")
                                }

                                QGCLabel {
                                    Layout.fillWidth:   true
                                    wrapMode:           Text.WordWrap
                                    color:              qgcPal.text
                                    text:               qsTr("隐藏：配置、调试、日志分析")
                                }

                                Item { Layout.fillHeight: true }

                                QGCButton {
                                    Layout.fillWidth:   true
                                    primary:            !modeCenterOverlay.pendingAdvancedMode
                                    text:               modeCenterOverlay.pendingAdvancedMode ? qsTr("切换到飞手模式") : qsTr("当前使用中")
                                    enabled:            modeCenterOverlay.pendingAdvancedMode
                                    onClicked:          modeCenterOverlay.pendingAdvancedMode = false
                                }
                            }
                        }

                        Rectangle {
                            id:                     maintenanceModeCard
                            Layout.fillWidth:       true
                            Layout.preferredHeight: ScreenTools.defaultFontPixelHeight * 16
                            radius:                 ScreenTools.defaultFontPixelWidth * 0.5
                            color:                  modeCenterOverlay.pendingAdvancedMode ? Qt.rgba(qgcPal.buttonHighlight.r, qgcPal.buttonHighlight.g, qgcPal.buttonHighlight.b, 0.20) : qgcPal.windowShade
                            border.width:           2
                            border.color:           modeCenterOverlay.pendingAdvancedMode ? qgcPal.buttonHighlight : qgcPal.windowShadeLight

                            MouseArea {
                                anchors.fill:   parent
                                enabled:        !modeCenterOverlay.pendingAdvancedMode
                                onClicked:      modeCenterOverlay.pendingAdvancedMode = true
                            }

                            ColumnLayout {
                                anchors.fill:       parent
                                anchors.margins:    ScreenTools.defaultFontPixelWidth * 1.3
                                spacing:            ScreenTools.defaultFontPixelHeight * 0.45

                                QGCLabel {
                                    text:           qsTr("维护模式")
                                    font.bold:      true
                                    font.pointSize: ScreenTools.largeFontPointSize
                                }

                                QGCLabel {
                                    visible:            modeCenterOverlay.pendingAdvancedMode
                                    text:               QGroundControl.corePlugin.showAdvancedUI ? qsTr("当前使用中") : qsTr("准备切换")
                                    color:              qgcPal.buttonHighlight
                                    font.bold:          true
                                }

                                QGCLabel {
                                    Layout.fillWidth:   true
                                    wrapMode:           Text.WordWrap
                                    text:               qsTr("显示配置、设置、日志分析")
                                }

                                QGCLabel {
                                    Layout.fillWidth:   true
                                    wrapMode:           Text.WordWrap
                                    text:               qsTr("更适合维护和调参")
                                }

                                QGCLabel {
                                    Layout.fillWidth:   true
                                    wrapMode:           Text.WordWrap
                                    color:              qgcPal.text
                                    text:               qsTr("可用：规划、配置、设置、分析")
                                }

                                QGCLabel {
                                    Layout.fillWidth:   true
                                    wrapMode:           Text.WordWrap
                                    color:              qgcPal.text
                                    text:               qsTr("显示：全部高级功能入口")
                                }

                                Item { Layout.fillHeight: true }

                                QGCButton {
                                    Layout.fillWidth:   true
                                    primary:            modeCenterOverlay.pendingAdvancedMode
                                    text:               modeCenterOverlay.pendingAdvancedMode ? qsTr("当前使用中") : qsTr("切换到维护模式")
                                    enabled:            !modeCenterOverlay.pendingAdvancedMode
                                    onClicked:          modeCenterOverlay.pendingAdvancedMode = true
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth:       true
                        Layout.preferredHeight: 1
                        color:                  qgcPal.windowShadeLight
                    }

                    ColumnLayout {
                        Layout.fillWidth:       true
                        Layout.leftMargin:      ScreenTools.defaultFontPixelWidth * 2
                        Layout.rightMargin:     ScreenTools.defaultFontPixelWidth * 2
                        Layout.topMargin:       ScreenTools.defaultFontPixelHeight
                        Layout.bottomMargin:    ScreenTools.defaultFontPixelHeight
                        spacing:                ScreenTools.defaultFontPixelHeight * 0.7

                        QGCLabel {
                            text:       qsTr("附加选项")
                            font.bold:  true
                        }

                        Rectangle {
                            Layout.fillWidth:   true
                            Layout.preferredHeight: ScreenTools.defaultFontPixelHeight * 4.2
                            radius:             ScreenTools.defaultFontPixelWidth * 0.45
                            color:              qgcPal.windowShade
                            border.width:       1
                            border.color:       qgcPal.windowShadeLight

                            RowLayout {
                                anchors.fill:       parent
                                anchors.margins:    ScreenTools.defaultFontPixelWidth * 1.1
                                spacing:            ScreenTools.defaultFontPixelWidth * 2

                                QGCCheckBox {
                                    Layout.fillWidth: true
                                    text:       qsTr("记住上次模式")
                                    checked:    modeCenterOverlay.pendingRememberLastMode
                                    onToggled:  modeCenterOverlay.pendingRememberLastMode = checked
                                }

                                QGCCheckBox {
                                    Layout.fillWidth: true
                                    text:       qsTr("显示新手提示")
                                    checked:    modeCenterOverlay.pendingShowNoviceHints
                                    onToggled:  modeCenterOverlay.pendingShowNoviceHints = checked
                                }

                                QGCCheckBox {
                                    Layout.fillWidth: true
                                    text:       qsTr("隐藏自定义按钮")
                                    checked:    modeCenterOverlay.pendingHideCustomButton
                                    onToggled:  modeCenterOverlay.pendingHideCustomButton = checked
                                }
                            }
                        }

                        QGCLabel {
                            Layout.fillWidth:   true
                            wrapMode:           Text.WordWrap
                            color:              qgcPal.text
                            text:               modeCenterOverlay.pendingAdvancedMode ?
                                                    qsTr("维护模式会显示更多配置和调试入口，适合检查设备、日志和参数。") :
                                                    qsTr("飞手模式会优先保留飞行操作、地图和飞行数据，减少不必要的干扰。")
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth:       true
                Layout.preferredHeight: 1
                color:                  qgcPal.windowShadeLight
            }

            Rectangle {
                Layout.fillWidth:       true
                Layout.preferredHeight: ScreenTools.defaultFontPixelHeight * 4.2
                color:                  qgcPal.windowShade

                RowLayout {
                    anchors.fill:       parent
                    anchors.margins:    ScreenTools.defaultFontPixelWidth * 1.5
                    spacing:            ScreenTools.defaultFontPixelWidth

                    QGCButton {
                        text: qsTr("恢复默认")
                        onClicked: {
                            modeCenterOverlay.pendingRememberLastMode = true
                            modeCenterOverlay.pendingShowNoviceHints = true
                            modeCenterOverlay.pendingHideCustomButton = true
                            modeCenterOverlay.pendingAdvancedMode = false
                        }
                    }

                    Item { Layout.fillWidth: true }

                    QGCLabel {
                        visible:    modeCenterOverlay.hasPendingChange
                        text:       qsTr("有未应用更改")
                        color:      qgcPal.text
                    }

                    QGCButton {
                        text:       qsTr("取消")
                        onClicked:  _showModeCenter = false
                    }

                    QGCButton {
                        primary: true
                        text: modeCenterOverlay.hasPendingChange ? qsTr("应用并返回") : qsTr("已是当前设置")
                        enabled: modeCenterOverlay.hasPendingChange
                        onClicked: {
                            modeCenterSettings.rememberLastMode = modeCenterOverlay.pendingRememberLastMode
                            modeCenterSettings.showNoviceHints = modeCenterOverlay.pendingShowNoviceHints
                            modeCenterSettings.hideCustomButton = modeCenterOverlay.pendingHideCustomButton
                            QGroundControl.corePlugin.showAdvancedUI = modeCenterOverlay.pendingAdvancedMode
                            if (modeCenterSettings.rememberLastMode) {
                                modeCenterSettings.savedAdvancedMode = modeCenterOverlay.pendingAdvancedMode
                            } else {
                                modeCenterSettings.savedAdvancedMode = false
                            }
                            if (!modeCenterOverlay.pendingAdvancedMode && groundStationShell.currentIndex >= 4) {
                                mainWindow.showFlyView()
                            }
                            _showModeCenter = false
                        }
                    }
                }
            }
        }
    }

    MessageDialog {
        id:                 showTouchAreasNotification
        title:              qsTr("Debug Touch Areas")
        text:               qsTr("Touch Area display toggled")
        buttons:            MessageDialog.Ok
    }

    function showModeSwitchDialog() {
        _showModeCenter = true
    }

    function showToolSelectDialog() {
        if (mainWindow.allowViewSwitch()) {
            mainWindow.showIndicatorDrawer(toolSelectComponent, null)
        }
    }

    Component {
        id: toolSelectComponent

        ToolIndicatorPage {
            id:         toolSelectDialog
            //title:      qsTr("Select Tool")

            property real _toolButtonHeight:    ScreenTools.defaultFontPixelHeight * 3
            property real _margins:             ScreenTools.defaultFontPixelWidth

            contentComponent: Component {
                ColumnLayout {
                    width:  innerLayout.width + (toolSelectDialog._margins * 2)
                    height: innerLayout.height + (toolSelectDialog._margins * 2)

                    ColumnLayout {
                        id:             innerLayout
                        Layout.margins: toolSelectDialog._margins
                        spacing:        ScreenTools.defaultFontPixelWidth
                        QGCLabel {
                            text: qsTr("新手操作入口")
                            font.bold: true
                            Layout.fillWidth: true
                        }

                        QGCLabel {
                            text: qsTr("建议流程：先连接设备，再检查飞机状态，然后规划航线或进入飞行。")
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }
                        SubMenuButton {
                            id:                 modeSwitchButton
                            height:             toolSelectDialog._toolButtonHeight
                            Layout.fillWidth:   true
                            text:               QGroundControl.corePlugin.showAdvancedUI ? qsTr("返回飞手模式") : qsTr("进入维护模式")
                            imageResource:      QGroundControl.corePlugin.showAdvancedUI ? "/qmlimages/PaperPlane.svg" : "/qmlimages/Gears.svg"

                            onClicked: {
                                mainWindow.closeIndicatorDrawer()
                                mainWindow.showModeSwitchDialog()
                            }
                        }
                        SubMenuButton {
                            height:             toolSelectDialog._toolButtonHeight
                            Layout.fillWidth:   true
                            text:               qsTr("规划航线")
                            imageResource:      "/qmlimages/Plan.svg"
                            onClicked: {
                                if (mainWindow.allowViewSwitch()) {
                                    mainWindow.closeIndicatorDrawer()
                                    mainWindow.showPlanView()
                                }
                            }
                        }

                        SubMenuButton {
                            height:             toolSelectDialog._toolButtonHeight
                            Layout.fillWidth:   true
                            text:               qsTr("地面站工作台")
                            imageResource:      "/qmlimages/Analyze.svg"
                            onClicked: {
                                if (mainWindow.allowViewSwitch()) {
                                    mainWindow.closeIndicatorDrawer()
                                    mainWindow.showGroundStationWorkbench()
                                }
                            }
                        }

                        SubMenuButton {
                            id:                 analyzeButton
                            height:             toolSelectDialog._toolButtonHeight
                            Layout.fillWidth:   true
                            text:               qsTr("飞行数据分析")
                            imageResource:      "/qmlimages/Analyze.svg"
                            visible:            QGroundControl.corePlugin.showAdvancedUI
                            onClicked: {
                                if (mainWindow.allowViewSwitch()) {
                                    mainWindow.closeIndicatorDrawer()
                                    mainWindow.showAnalyzeTool()
                                }
                            }
                        }

                        SubMenuButton {
                            id:                 setupButton
                            height:             toolSelectDialog._toolButtonHeight
                            Layout.fillWidth:   true
                            text:               qsTr("飞机配置")
                            imageResource:      "/qmlimages/Gears.svg"
                            visible:            QGroundControl.corePlugin.showAdvancedUI
                            onClicked: {
                                if (mainWindow.allowViewSwitch()) {
                                    mainWindow.closeIndicatorDrawer()
                                    mainWindow.showVehicleConfig()
                                }
                            }
                        }

                        SubMenuButton {
                            id:                 settingsButton
                            height:             toolSelectDialog._toolButtonHeight
                            Layout.fillWidth:   true
                            text:               qsTr("系统设置")
                            imageResource:      "/res/QGCLogoFull.svg"
                            imageColor:         "transparent"
                            visible:            !QGroundControl.corePlugin.options.combineSettingsAndSetup && QGroundControl.corePlugin.showAdvancedUI
                            onClicked: {
                                if (mainWindow.allowViewSwitch()) {
                                    drawer.close()
                                    mainWindow.showSettingsTool()
                                }
                            }
                        }

                        SubMenuButton {
                            id:                 closeButton
                            height:             toolSelectDialog._toolButtonHeight
                            Layout.fillWidth:   true
                            text:               qsTr("Close %1").arg(QGroundControl.appName)
                            imageResource:      "/res/cancel.svg"
                            visible:            mainWindow.visibility === Window.FullScreen
                            onClicked: {
                                if (mainWindow.allowViewSwitch()) {
                                    mainWindow.finishCloseProcess()
                                }
                            }
                        }

                        ColumnLayout {
                            width:                  innerLayout.width
                            spacing:                0
                            Layout.alignment:       Qt.AlignHCenter

                            QGCLabel {
                                id:                     versionLabel
                                text:                   qsTr("%1 Version").arg(QGroundControl.appName)
                                font.pointSize:         ScreenTools.smallFontPointSize
                                wrapMode:               QGCLabel.WordWrap
                                Layout.maximumWidth:    parent.width
                                Layout.alignment:       Qt.AlignHCenter
                            }

                            QGCLabel {
                                text:                   QGroundControl.qgcVersion
                                font.pointSize:         ScreenTools.smallFontPointSize
                                wrapMode:               QGCLabel.WrapAnywhere
                                Layout.maximumWidth:    parent.width
                                Layout.alignment:       Qt.AlignHCenter

                                QGCMouseArea {
                                    id:                 easterEggMouseArea
                                    anchors.topMargin:  -versionLabel.height
                                    anchors.fill:       parent

                                    onClicked: (mouse) => {
                                        if (mouse.modifiers & Qt.ControlModifier) {
                                            QGroundControl.corePlugin.showTouchAreas = !QGroundControl.corePlugin.showTouchAreas
                                            showTouchAreasNotification.open()
                                        } else if (ScreenTools.isMobile || mouse.modifiers & Qt.ShiftModifier) {
                                            mainWindow.closeIndicatorDrawer()
                                            mainWindow.showModeSwitchDialog()
                                        }
                                    }

                                    // This allows you to change this on mobile
                                    onPressAndHold: {
                                        QGroundControl.corePlugin.showTouchAreas = !QGroundControl.corePlugin.showTouchAreas
                                        showTouchAreasNotification.open()
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        id:             toolDrawer
        anchors.left:   groundStationShell.right
        anchors.right:  parent.right
        anchors.top:    parent.top
        anchors.bottom: parent.bottom
        visible:        false
        color:          qgcPal.window

        property var backIcon
        property string toolTitle
        property alias toolSource:  toolDrawerLoader.source
        property var toolIcon

        onVisibleChanged: {
            if (!toolDrawer.visible) {
                toolDrawerLoader.source = ""
            }
        }

        // This need to block click event leakage to underlying map.
        DeadMouseArea {
            anchors.fill: parent
        }

        Rectangle {
            id:             toolDrawerToolbar
            anchors.left:   parent.left
            anchors.right:  parent.right
            anchors.top:    parent.top
            height:         ScreenTools.toolbarHeight
            color:          qgcPal.toolbarBackground

            RowLayout {
                id:                 toolDrawerToolbarLayout
                anchors.leftMargin: ScreenTools.defaultFontPixelWidth
                anchors.left:       parent.left
                anchors.top:        parent.top
                anchors.bottom:     parent.bottom
                spacing:            ScreenTools.defaultFontPixelWidth

                QGCLabel {
                    id:             toolbarDrawerText
                    text:           toolDrawer.toolTitle
                    font.pointSize: ScreenTools.largeFontPointSize
                }
            }
        }

        Loader {
            id:             toolDrawerLoader
            anchors.left:   parent.left
            anchors.right:  parent.right
            anchors.top:    toolDrawerToolbar.bottom
            anchors.bottom: parent.bottom

            Connections {
                target:                 toolDrawerLoader.item
                ignoreUnknownSignals:   true
                onPopout:               toolDrawer.visible = false
            }
        }
    }

    //-------------------------------------------------------------------------
    //-- Critical Vehicle Message Popup

    function showCriticalVehicleMessage(message) {
        closeIndicatorDrawer()
        if (criticalVehicleMessagePopup.visible || QGroundControl.videoManager.fullScreen) {
            // We received additional warning message while an older warning message was still displayed.
            // When the user close the older one drop the message indicator tool so they can see the rest of them.
            criticalVehicleMessagePopup.additionalCriticalMessagesReceived = true
        } else {
            criticalVehicleMessagePopup.criticalVehicleMessage      = message
            criticalVehicleMessagePopup.additionalCriticalMessagesReceived = false
            criticalVehicleMessagePopup.open()
        }
    }

    Popup {
        id:                 criticalVehicleMessagePopup
        y:                  ScreenTools.toolbarHeight + ScreenTools.defaultFontPixelHeight
        x:                  Math.round((mainWindow.width - width) * 0.5)
        width:              mainWindow.width  * 0.55
        height:             criticalVehicleMessageText.contentHeight + ScreenTools.defaultFontPixelHeight * 2
        modal:              false
        focus:              true

        property alias  criticalVehicleMessage:             criticalVehicleMessageText.text
        property bool   additionalCriticalMessagesReceived: false

        background: Rectangle {
            anchors.fill:   parent
            color:          qgcPal.alertBackground
            radius:         ScreenTools.defaultFontPixelHeight * 0.5
            border.color:   qgcPal.alertBorder
            border.width:   2

            Rectangle {
                anchors.horizontalCenter:   parent.horizontalCenter
                anchors.top:                parent.top
                anchors.topMargin:          -(height / 2)
                color:                      qgcPal.alertBackground
                radius:                     ScreenTools.defaultFontPixelHeight * 0.25
                border.color:               qgcPal.alertBorder
                border.width:               1
                width:                      vehicleWarningLabel.contentWidth + _margins
                height:                     vehicleWarningLabel.contentHeight + _margins

                property real _margins: ScreenTools.defaultFontPixelHeight * 0.25

                QGCLabel {
                    id:                 vehicleWarningLabel
                    anchors.centerIn:   parent
                    text:               qsTr("Vehicle Error")
                    font.pointSize:     ScreenTools.smallFontPointSize
                    color:              qgcPal.alertText
                }
            }

            Rectangle {
                id:                         additionalErrorsIndicator
                anchors.horizontalCenter:   parent.horizontalCenter
                anchors.bottom:             parent.bottom
                anchors.bottomMargin:       -(height / 2)
                color:                      qgcPal.alertBackground
                radius:                     ScreenTools.defaultFontPixelHeight * 0.25
                border.color:               qgcPal.alertBorder
                border.width:               1
                width:                      additionalErrorsLabel.contentWidth + _margins
                height:                     additionalErrorsLabel.contentHeight + _margins
                visible:                    criticalVehicleMessagePopup.additionalCriticalMessagesReceived

                property real _margins: ScreenTools.defaultFontPixelHeight * 0.25

                QGCLabel {
                    id:                 additionalErrorsLabel
                    anchors.centerIn:   parent
                    text:               qsTr("Additional errors received")
                    font.pointSize:     ScreenTools.smallFontPointSize
                    color:              qgcPal.alertText
                }
            }
        }

        QGCLabel {
            id:                 criticalVehicleMessageText
            width:              criticalVehicleMessagePopup.width - ScreenTools.defaultFontPixelHeight
            anchors.centerIn:   parent
            wrapMode:           Text.WordWrap
            color:              qgcPal.alertText
            textFormat:         TextEdit.RichText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                criticalVehicleMessagePopup.close()
                if (criticalVehicleMessagePopup.additionalCriticalMessagesReceived) {
                    criticalVehicleMessagePopup.additionalCriticalMessagesReceived = false;
                    flyView.dropMainStatusIndicatorTool();
                } else {
                    QGroundControl.multiVehicleManager.activeVehicle.resetErrorLevelMessages();
                }
            }
        }
    }

    //-------------------------------------------------------------------------
    //-- Indicator Drawer

    function showIndicatorDrawer(drawerComponent, indicatorItem) {
        indicatorDrawer.sourceComponent = drawerComponent
        indicatorDrawer.indicatorItem = indicatorItem
        indicatorDrawer.open()
    }

    function closeIndicatorDrawer() {
        indicatorDrawer.close()
    }

    Popup {
        id:             indicatorDrawer
        x:              calcXPosition()
        y:              ScreenTools.toolbarHeight + _margins
        leftInset:      0
        rightInset:     0
        topInset:       0
        bottomInset:    0
        padding:        _margins * 2
        visible:        false
        modal:          true
        focus:          true
        closePolicy:    Popup.CloseOnEscape | Popup.CloseOnPressOutside

        property var sourceComponent
        property var indicatorItem

        property bool _expanded:    false
        property real _margins:     ScreenTools.defaultFontPixelHeight / 4

        function calcXPosition() {
            if (indicatorItem) {
                var xCenter = indicatorItem.mapToItem(mainWindow.contentItem, indicatorItem.width / 2, 0).x
                return Math.max(_margins, Math.min(xCenter - (contentItem.implicitWidth / 2), mainWindow.contentItem.width - contentItem.implicitWidth - _margins - (indicatorDrawer.padding * 2) - (ScreenTools.defaultFontPixelHeight / 2)))
            } else {
                return _margins
            }
        }

        onOpened: {
            _expanded                               = false;
            indicatorDrawerLoader.sourceComponent   = indicatorDrawer.sourceComponent
        }
        onClosed: {
            _expanded                               = false
            indicatorItem                           = undefined
            indicatorDrawerLoader.sourceComponent   = undefined
        }

        background: Item {
            Rectangle {
                id:             backgroundRect
                anchors.fill:   parent
                color:          QGroundControl.globalPalette.window
                radius:         indicatorDrawer._margins
                opacity:        0.85
            }

            Rectangle {
                anchors.horizontalCenter:   backgroundRect.right
                anchors.verticalCenter:     backgroundRect.top
                width:                      ScreenTools.largeFontPixelHeight
                height:                     width
                radius:                     width / 2
                color:                      QGroundControl.globalPalette.button
                border.color:               QGroundControl.globalPalette.buttonText
                visible:                    indicatorDrawerLoader.item && indicatorDrawerLoader.item.showExpand && !indicatorDrawer._expanded

                QGCLabel {
                    anchors.centerIn:   parent
                    text:               ">"
                    color:              QGroundControl.globalPalette.buttonText
                }  

                QGCMouseArea {
                    fillItem: parent
                    onClicked: indicatorDrawer._expanded = true
                }
            }
        }

        contentItem: QGCFlickable {
            id:             indicatorDrawerLoaderFlickable
            implicitWidth:  Math.min(mainWindow.contentItem.width - (2 * indicatorDrawer._margins) - (indicatorDrawer.padding * 2), indicatorDrawerLoader.width)
            implicitHeight: Math.min(mainWindow.contentItem.height - ScreenTools.toolbarHeight - (2 * indicatorDrawer._margins) - (indicatorDrawer.padding * 2), indicatorDrawerLoader.height)
            contentWidth:   indicatorDrawerLoader.width
            contentHeight:  indicatorDrawerLoader.height

            Loader {
                id: indicatorDrawerLoader

                Binding {
                    target:     indicatorDrawerLoader.item
                    property:   "expanded"
                    value:      indicatorDrawer._expanded
                }

                Binding {
                    target:     indicatorDrawerLoader.item
                    property:   "drawer"
                    value:      indicatorDrawer
                }
            }
        }
    }

    // We have to create the popup windows for the Analyze pages here so that the creation context is rooted
    // to mainWindow. Otherwise if they are rooted to the AnalyzeView itself they will die when the analyze viewSwitch
    // closes.

    function createrWindowedAnalyzePage(title, source) {
        var windowedPage = windowedAnalyzePage.createObject(mainWindow)
        windowedPage.title = title
        windowedPage.source = source
    }

    Component {
        id: windowedAnalyzePage

        Window {
            width:      ScreenTools.defaultFontPixelWidth  * 100
            height:     ScreenTools.defaultFontPixelHeight * 40
            visible:    true

            property alias source: loader.source

            Rectangle {
                color:          QGroundControl.globalPalette.window
                anchors.fill:   parent

                Loader {
                    id:             loader
                    anchors.fill:   parent
                    onLoaded:       item.popped = true
                }
            }

            onClosing: {
                visible = false
                source = ""
            }
        }
    }

    Connections{
         target: activationbarLoader.item
         function onActivationTriggered(value){
              _utmspSendActTrigger= value
         }
    }

    Loader {
         id:                         activationbarLoader
         anchors.fill:               parent
         active:                     QGroundControl.utmspSupported
         sourceComponent: UTMSPActivationStatusBar {
             activationStartTimestamp:   UTMSPStateStorage.startTimeStamp
             activationApproval:         UTMSPStateStorage.showActivationTab && QGroundControl.utmspManager.utmspVehicle.vehicleActivation
             flightID:                   UTMSPStateStorage.flightID
         }
    }
}
