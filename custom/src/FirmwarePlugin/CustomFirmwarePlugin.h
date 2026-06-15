/****************************************************************************
 *
 * (c) 2009-2019 QGROUNDCONTROL PROJECT <http://www.qgroundcontrol.org>
 *
 * QGroundControl is licensed according to the terms in the file
 * COPYING.md in the root of the source code directory.
 *
 * @file
 *   @brief Custom Firmware Plugin (PX4)   // 自定义固件插件（基于PX4）
 *   @author Gus Grubba <gus@auterion.com>
 *
 ****************************************************************************/

#pragma once                      // 防止头文件重复包含

#include "PX4FirmwarePlugin.h"    // 继承自PX4固件插件基类

class AutoPilotPlugin;            // 前向声明：飞控插件类
class CustomCameraManager;        // 前向声明：自定义相机管理器
class Vehicle;                    // 前向声明：飞行器类

// 自定义固件插件类，用于扩展/覆盖PX4固件的默认行为
class CustomFirmwarePlugin : public PX4FirmwarePlugin
{
    Q_OBJECT                      // Qt元对象系统支持（信号/槽等）

public:
    CustomFirmwarePlugin();       // 构造函数

    // 以下为重写（override）基类的虚函数，实现自定义逻辑

    // 创建并返回与该固件匹配的飞控插件对象（例如 CustomAutoPilotPlugin）
    AutoPilotPlugin* autopilotPlugin(Vehicle* vehicle) const final;

    // 返回该固件在工具条（工具栏）上显示的指示器列表（如GPS状态、电池等）
    const QVariantList& toolIndicators(const Vehicle* vehicle) final;

    // 查询飞行器是否支持云台，并分别输出横滚、俯仰、偏航是否受支持
    bool hasGimbal(Vehicle* vehicle, bool& rollSupported, bool& pitchSupported, bool& yawSupported) const final;

    // 更新可用的飞行模式列表（例如增加或删除某些模式）
    void updateAvailableFlightModes(FlightModeList &modeList) override;

private:
    QVariantList _toolIndicatorList;   // 存储工具条指示器的列表
};
