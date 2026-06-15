// 版权信息
/****************************************************************************
 * (c) 2009-2016 QGROUNDCONTROL PROJECT
 ****************************************************************************/
//固定翼无人机 起飞前检查清单界面文件
// 导入依赖模块
import QtQuick
import QtQuick.Controls
import QtQml.Models

import QGroundControl
import QGroundControl.ScreenTools
import QGroundControl.Controls
import QGroundControl.FlightDisplay
import QGroundControl.Vehicle

// 主界面组件
Item {
    property var model: listModel  // 绑定检查清单数据

    // 起飞前检查清单
    PreFlightCheckModel {
        id:     listModel

        // 第一组：固定翼飞机初始检查
        PreFlightCheckGroup {
            name: qsTr("Fixed Wing Initial Checks")

            // 硬件检查
            PreFlightCheckButton {
                name:           qsTr("Hardware")
                manualText:     qsTr("Props mounted? Wings secured? Tail secured?")
            }

            // 电池检查（低于40%报错）
            PreFlightBatteryCheck {
                failurePercent:                 40
                allowFailurePercentOverride:    false
            }

            // 传感器状态检查
            PreFlightSensorsHealthCheck {
            }

            // GPS检查（低于9颗星报错）
            PreFlightGPSCheck {
                failureSatCount:        9
                allowOverrideSatCount:  true
            }

            // 遥控器检查
            PreFlightRCCheck {
            }
        }

        // 第二组：解锁无人机
        PreFlightCheckGroup {
            name: qsTr("Please arm the vehicle here")

            // 舵面动作检查
            PreFlightCheckButton {
                name:            qsTr("Actuators")
                manualText:      qsTr("Move all control surfaces. Did they work properly?")
            }

            // 电机运转检查
            PreFlightCheckButton {
                name:            qsTr("Motors")
                manualText:      qsTr("Propellers free? Then throttle up gently. Working properly?")
            }

            // 飞行任务检查
            PreFlightCheckButton {
                name:           qsTr("Mission")
                manualText:     qsTr("Please confirm mission is valid (waypoints valid, no terrain collision).")
            }

            // 声音提示检查
            PreFlightSoundCheck {
            }
        }

        // 第三组：起飞前最后准备
        PreFlightCheckGroup {
            name: qsTr("Last preparations before launch")

            // 任务载荷检查
            PreFlightCheckButton {
                name:           qsTr("Payload")
                manualText:     qsTr("Configured and started? Payload lid closed?")
            }

            // 天气与风向检查
            PreFlightCheckButton {
                name:           qsTr("Wind & weather")
                manualText:     qsTr("OK for your platform? Lauching into the wind?")
            }

            // 飞行区域安全检查
            PreFlightCheckButton {
                name:           qsTr("Flight area")
                manualText:     qsTr("Launch area and path free of obstacles/people?")
            }
        }
    }
}
