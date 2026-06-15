// 版权声明
/****************************************************************************
 * (c) 2009-2020 QGROUNDCONTROL PROJECT
 ****************************************************************************/
//这是一段 QGroundControl 里的 UVC 摄像头视频显示界面代码，负责打开摄像头、显示画面、自动调整比例。

// 导入Qt视频相关模块
import QtQuick
import QtMultimedia

// 导入QGC主程序
import QGroundControl

// 主背景矩形（半透明黑色）
Rectangle {
    id:                 _root
    width:              parent.width       // 宽度和父窗口一样
    height:             parent.height      // 高度和父窗口一样
    color:              Qt.rgba(0,0,0,0.75)// 半透明黑色背景
    clip:               true              // 超出部分裁剪
    anchors.centerIn:   parent            // 居中显示
    visible:            _videoManager.isUvc // 只有UVC摄像头开启时才显示

    property var _videoManager: QGroundControl.videoManager  // 视频管理对象

    // 调整视频画面比例
    function adjustAspectRatio() {
        var resolution = camera.cameraFormat.resolution
        if (resolution.height > 0 && resolution.width > 0) {
            var aspectRatio = resolution.width / resolution.height
            _root.height = parent.height * aspectRatio
        }
    }

    // 设备管理：查找摄像头
    MediaDevices {
        id: mediaDevices

        function findCameraDevice(cameraId) {
            var videoInputs = mediaDevices.videoInputs
            for (var i = 0; i < videoInputs.length; i++) {
                if (videoInputs[i].description === cameraId) {
                    return videoInputs[i]
                }
            }
            return mediaDevices.defaultVideoInput
        }
    }

    // 视频捕获会话（控制摄像头）
    CaptureSession {
        camera: Camera {
            id:             camera
            cameraDevice:   mediaDevices.findCameraDevice(_videoManager.uvcVideoSourceID)
            active:         _videoManager.isUvc  // 摄像头是否开启

            onCameraDeviceChanged: adjustAspectRatio() // 设备变化时调整比例
            onActiveChanged: adjustAspectRatio()       // 开启状态变化调整比例
        }
        videoOutput: videoOutput  // 绑定视频显示区域
    }

    // 视频显示区域（铺满父窗口，保持比例）
    VideoOutput {
        id:             videoOutput
        anchors.fill:   parent
        fillMode:       VideoOutput.PreserveAspectCrop
    }
}
