// 版权信息
/****************************************************************************
 * (c) 2009-2020 QGROUNDCONTROL PROJECT
 ****************************************************************************/

// 导入Qt和QGC模块
import QtQuick
import QtQuick.Controls

import QGroundControl
import QGroundControl.FlightDisplay
import QGroundControl.FlightMap
import QGroundControl.ScreenTools
import QGroundControl.Palette
import QGroundControl.Controls
import QGroundControl.Vehicle
import QGroundControl.Controllers

// 主容器：视频显示根界面
Item {
    id:     root
    clip:   true    // 超出部分裁剪

    property bool useSmallFont: true

    // 视频宽高比
    property double _ar: QGroundControl.videoManager.gstreamerEnabled
        ? QGroundControl.videoManager.videoSize.width / QGroundControl.videoManager.videoSize.height
        : QGroundControl.videoManager.aspectRatio

    property bool   _showGrid:          QGroundControl.settingsManager.videoSettings.gridLines.rawValue  // 是否显示九宫格
    property var    _dynamicCameras:    globals.activeVehicle ? globals.activeVehicle.cameraManager : null
    property bool   _connected:         globals.activeVehicle ? !globals.activeVehicle.communicationLost : false
    property int    _curCameraIndex:    _dynamicCameras ? _dynamicCameras.currentCamera : 0
    property bool   _isCamera:          _dynamicCameras ? _dynamicCameras.cameras.count > 0 : false
    property var    _camera:            _isCamera ? _dynamicCameras.cameras.get(_curCameraIndex) : null
    property bool   _hasZoom:           _camera && _camera.hasZoom       // 是否支持变焦
    property int    _fitMode:           QGroundControl.settingsManager.videoSettings.videoFit.rawValue

    // 视频显示模式
    property bool   _isMode_FIT_WIDTH:  _fitMode === 0
    property bool   _isMode_FIT_HEIGHT: _fitMode === 1
    property bool   _isMode_FILL:       _fitMode === 2
    property bool   _isMode_NO_CROP:    _fitMode === 3

    // 获取视频宽高
    function getWidth() { return videoBackground.getWidth() }
    function getHeight() { return videoBackground.getHeight() }

    property double _thermalHeightFactor: 0.85

    // 无视频画面：显示等待视频 / 视频已关闭
    Image {
        id:             noVideo
        anchors.fill:   parent
        source:         "/res/NoVideoBackground.jpg"
        fillMode:       Image.PreserveAspectCrop
        visible:        !(QGroundControl.videoManager.decoding)  // 没在解码视频时显示

        // 半透明黑底
        Rectangle { anchors.centerIn: parent; color: "black"; opacity: 0.5 }
        // 文字提示
        QGCLabel {
            id:                 noVideoLabel
            anchors.centerIn:   parent
            text:               QGroundControl.settingsManager.videoSettings.streamEnabled.rawValue ? "等待视频" : "视频已关闭"
            color:              "white"
            font.bold:          true
        }
    }

    // 视频背景区域（黑色）
    Rectangle {
        id:             videoBackground
        anchors.fill:   parent
        color:          "black"
        visible:        QGroundControl.videoManager.decoding  // 正在解码视频时显示

        // 计算视频宽度
        function getWidth() {
            if(_ar != 0) {
                if(_isMode_FIT_HEIGHT || _isMode_FILL || _isMode_NO_CROP) {
                    return root.height * _ar
                }
            }
            return root.width
        }
        // 计算视频高度
        function getHeight() {
            if(_ar != 0) {
                if(_isMode_FIT_WIDTH || _isMode_FILL || _isMode_NO_CROP) {
                    return root.width / _ar
                }
            }
            return root.height
        }

        // 视频显示组件
        Component {
            id: videoBackgroundComponent
            QGCVideoBackground {
                id: videoContent

                // 截图保存功能
                Connections {
                    target: QGroundControl.videoManager
                    function onImageFileChanged(filename) {
                        videoContent.grabToImage(function(result) {
                            result.saveToFile(filename)
                        })
                    }
                }

                // 九宫格辅助线（4条白线）
                Rectangle { color: "#80ffffff"; height: parent.height; width: 1; x: parent.width*0.33; visible: _showGrid }
                Rectangle { color: "#80ffffff"; height: parent.height; width: 1; x: parent.width*0.66; visible: _showGrid }
                Rectangle { color: "#80ffffff"; width: parent.width; height: 1; y: parent.height*0.33; visible: _showGrid }
                Rectangle { color: "#80ffffff"; width: parent.width; height: 1; y: parent.height*0.66; visible: _showGrid }
            }
        }

        // 加载视频画面
        Loader {
            height:             parent.getHeight()
            width:              parent.getWidth()
            anchors.centerIn:   parent
            visible:            QGroundControl.videoManager.decoding
            sourceComponent:    videoBackgroundComponent
        }

        // 热成像视频画面
        Item {
            id:                 thermalItem
            width:              height * QGroundControl.videoManager.thermalAspectRatio
            anchors.centerIn:   parent
            visible:            QGroundControl.videoManager.hasThermal && _camera.thermalMode !== 0

            QGCVideoBackground {
                id:             thermalVideo
                anchors.fill:   parent
            }
        }

        // 双指缩放：相机变焦
        PinchArea {
            id:             pinchZoom
            enabled:        _hasZoom
            anchors.fill:   parent

            onPinchUpdated: {
                if(_hasZoom) {
                    _camera.stepZoom(Math.round(pinch.scale))
                }
            }
        }
    }
}
