/****************************************************************************
 *
 *   (c) 2009-2016 QGROUNDCONTROL PROJECT <http://www.qgroundcontrol.org>
 *
 * QGroundControl is licensed according to the terms in the file
 * COPYING.md in the root of the source code directory.
 *
 ****************************************************************************/

//无人机默认通用起飞前检查清单界面
import QtQuick
import QtQuick.Controls
import QtQml.Models

import QGroundControl
import QGroundControl.ScreenTools
import QGroundControl.Controls
import QGroundControl.FlightDisplay
import QGroundControl.Vehicle

//无人机起飞前的安全检查清单界面
Item {
    property var model: listModel //飞行前检查清单
    PreFlightCheckModel {
        id:     listModel
        PreFlightCheckGroup {
            //名字：通用初始检查（支持多语言翻译）
            name: qsTr("Generic Initial checks")

            PreFlightCheckButton {
                name:           qsTr("Hardware")
                manualText:     qsTr("Props mounted? Wings secured? Tail secured?")
            }

            PreFlightBatteryCheck {
                failurePercent:                 40
                allowFailurePercentOverride:    false
            } //电池电量低于 40% → 检查不通过，报警 / 不让起飞

            PreFlightSensorsHealthCheck {
            }

            PreFlightGPSCheck {
                failureSatCount:        9
                allowOverrideSatCount:  true
            }//GPS 卫星数 ≥9 颗才能飞，不够会报警，但可以手动强制忽略

            PreFlightRCCheck {
            }
        }

        PreFlightCheckGroup //把多个检查项目打包成一个组，方便管理和显示
        {
            //名称：请在此处解锁无人机（解锁电机）
            name: qsTr("Please arm the vehicle here")

            PreFlightCheckButton {
                name: qsTr("Actuators")                // 检查项名字：执行器（舵机、舵面）
                manualText: qsTr("Move all control surfaces. Did they work properly?")
                // 提示文字：拨动遥控器，看所有舵面是否正常动作
            }//让飞手手动确认

            PreFlightCheckButton {
                name:            qsTr("Motors")
                manualText:      qsTr("Propellers free? Then throttle up gently. Working properly?")
            }//检查电机：确保螺旋桨没被卡住，轻轻加油门能正常转。

            //让飞手手动确认：
            //提前设置的自动飞行航线没问题，没有错误、不会撞山 / 撞楼。
            PreFlightCheckButton {
                name:           qsTr("Mission")
                manualText:     qsTr("Please confirm mission is valid (waypoints valid, no terrain collision).")
            }

            PreFlightSoundCheck {
            }//检查声音：确保提示音、警报音正常工作
        }

        PreFlightCheckGroup {
            //这是起飞前的最后准备检查项
            name: qsTr("Last preparations before launch")

            // Check list item group 2 - Final checks before launch
            PreFlightCheckButton {
                name:           qsTr("Payload")
                manualText:     qsTr("Configured and started? Payload lid closed?")
            }//检查无人机的挂载设备：已开机、舱盖关闭、准备就绪

            PreFlightCheckButton {
                name:           qsTr("Wind & weather")
                manualText:     qsTr("OK for your platform? Lauching into the wind?")
            }//检查天气和风向：确保能安全、迎风起飞。

            PreFlightCheckButton {
                name:           qsTr("Flight area")
                manualText:     qsTr("Launch area and path free of obstacles/people?")
            }//检查起飞场地：空旷、安全、没人、没障碍。
        }
    }
}

