// 版权声明
/****************************************************************************
 * (c) 2009-2020 QGROUNDCONTROL PROJECT
 ****************************************************************************/

// 导入Qt模块
import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Layouts
import QtLocation
import QtPositioning
import QtQuick.Window
import QtQml.Models

// 导入QGC地面站模块
import QGroundControl
import QGroundControl.Controllers
import QGroundControl.Controls
import QGroundControl.FactSystem
import QGroundControl.FlightDisplay
import QGroundControl.FlightMap
import QGroundControl.Palette
import QGroundControl.ScreenTools
import QGroundControl.Vehicle

// 3D视图模块
import Viewer3D

// 主界面：飞行显示界面（飞行时的主窗口）
Item {
    id: _root

    property bool utmspActTrigger: false
    property alias planController: _planController
    property alias guidedController: guidedActionsController
    property var externalPlanController
    // 任务控制器
    PlanMasterController {
        id: _planController
        flyView: true
        Component.onCompleted: start()
    }

    // 内部变量：当前飞机、地图、界面状态
    property bool _mainWindowIsMap: mapControl.pipState.state === mapControl.pipState.fullState
    property var _activeVehicle: QGroundControl.multiVehicleManager.activeVehicle
    property real _margins: ScreenTools.defaultFontPixelWidth / 2

    // 工具栏（顶部）
    FlyViewToolBar {
        id: toolbar
        visible: !QGroundControl.videoManager.fullScreen
    }

    // 地图 + 视频 容器
    Item {
        id: mapHolder
        anchors.top: toolbar.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right

        // 飞行地图
        FlyViewMap {
            id: mapControl
            anchors.fill: parent
            planMasterController: _planController
            externalPlanController: _root.externalPlanController
            enabled: !viewer3DWindow.isOpen
            toolInsets: widgetLayer.totalToolInsets
        }

        // 视频画面（图传）
        FlyViewVideo {
            id: videoControl
            anchors.fill: parent
            pipView: _pipView
        }

        // 画中画（小窗口：地图/视频切换）
        PipView {
            id: _pipView
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            item1: mapControl
            item2: QGroundControl.videoManager.hasVideo ? videoControl : null
        }
        QGCToolInsets {
            id: baseToolInsets
        }

        // 飞行界面控件层（高度、速度、姿态等）
        FlyViewWidgetLayer {
            id: widgetLayer
            anchors.fill: parent
            visible: !QGroundControl.videoManager.fullScreen
            parentToolInsets: baseToolInsets
            mapControl: mapControl
            guidedValueSlider: guidedValueSliderControl
            utmspActTrigger: _root.utmspActTrigger
        }

        // 自定义覆盖层
        FlyViewCustomLayer {
            id: customOverlay
            anchors.fill: widgetLayer
            parentToolInsets: widgetLayer.totalToolInsets
            mapControl: mapControl
        }

        // 辅助控制：引导模式滑动条
        GuidedActionsController {
            id: guidedActionsController
            missionController: _planController.missionController
            guidedValueSlider: guidedValueSliderControl
        }

        GuidedValueSlider {
            id: guidedValueSliderControl
        }
        // 3D视图
        Viewer3D{
            id: viewer3DWindow
            anchors.fill: parent
        }
    }
}
