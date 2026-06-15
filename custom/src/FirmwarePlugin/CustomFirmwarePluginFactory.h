/****************************************************************************
 *
 * (c) 2009-2019 QGROUNDCONTROL PROJECT <http://www.qgroundcontrol.org>
 *
 * QGroundControl is licensed according to the terms in the file
 * COPYING.md in the root of the source code directory.
 *
 * @file
 *   @brief Custom Firmware Plugin Factory (PX4)   // 自定义固件插件工厂（基于PX4）
 *   @author Gus Grubba <gus@auterion.com>
 *
 ****************************************************************************/

#pragma once                                 // 防止头文件重复包含

#include "FirmwarePluginFactory.h"           // 基类：固件插件工厂
#include <QGCMAVLink.h>                      // QGC 定义的 MAVLink 相关枚举和工具

class FirmwarePlugin;                        // 前向声明：固件插件基类
class CustomFirmwarePlugin;                 // 前向声明：自定义固件插件类

/// 此类是 FirmwarePluginFactory 的自定义实现。
/// 它创建了一个仅支持 PX4 Pro 固件 + 多旋翼载具的定制版本，
/// 从而移除 QGC 界面中与其他固件和载具类型相关的部分，
/// 为特定类型的载具提供更简化的 UI。
class CustomFirmwarePluginFactory : public FirmwarePluginFactory
{
    Q_OBJECT                                 // Qt 元对象系统支持

public:
    CustomFirmwarePluginFactory();           // 构造函数

    // 返回此工厂支持的固件类别列表（例如只返回 PX4）
    QList<QGCMAVLink::FirmwareClass_t>  supportedFirmwareClasses(void) const final;

    // 返回此工厂支持的载具类别列表（例如只返回多旋翼）
    QList<QGCMAVLink::VehicleClass_t>   supportedVehicleClasses(void) const final;

    // 根据飞控类型和载具类型，返回对应的 FirmwarePlugin 实例（通常返回 CustomFirmwarePlugin）
    FirmwarePlugin* firmwarePluginForAutopilot(MAV_AUTOPILOT autopilotType, MAV_TYPE vehicleType) final;

private:
    CustomFirmwarePlugin* _pluginInstance;   // 缓存的插件实例（单例模式）
};

// 在全局范围内声明的工厂实例，用于让 QGC 主程序注册并使用此工厂
extern CustomFirmwarePluginFactory CustomFirmwarePluginFactoryImp;
