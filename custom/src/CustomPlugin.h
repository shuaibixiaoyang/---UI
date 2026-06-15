/****************************************************************************
 *
 * (c) 2009-2019 QGROUNDCONTROL PROJECT <http://www.qgroundcontrol.org>
 *
 * QGroundControl is licensed according to the terms in the file
 * COPYING.md in the root of the source code directory.
 *
 *   @brief Custom QGCCorePlugin Declaration      // 自定义 QGC 核心插件声明
 *   @author Gus Grubba <gus@auterion.com>
 */

#pragma once                                      // 防止头文件重复包含

#include <QtCore/QTranslator>                     // Qt 翻译器支持
#include <QtQml/QQmlAbstractUrlInterceptor>       // QML URL 拦截器基类

#include "QGCCorePlugin.h"                        // QGC 核心插件基类
#include "QGCOptions.h"                           // QGC 选项基类

class CustomOptions;      // 前向声明：自定义选项类
class CustomPlugin;       // 前向声明：自定义插件类
class CustomSettings;     // 前向声明：自定义设置类
class QQmlApplicationEngine;  // Qt QML 应用引擎

Q_DECLARE_LOGGING_CATEGORY(CustomLog)   // 声明自定义日志分类

// 自定义飞行视图选项类（控制飞行界面哪些面板可见）
class CustomFlyViewOptions : public QGCFlyViewOptions
{
public:
    CustomFlyViewOptions(CustomOptions* options, QObject* parent = nullptr);

    // 重写以下虚函数，定制飞行界面的显示行为
    bool showInstrumentPanel(void) const final;      // 是否显示仪表盘
    bool showMultiVehicleList(void) const final;     // 是否显示多飞行器列表
};

/*===========================================================================*/

// 自定义 QGC 选项类（管理各种开关及 UI 特性）
class CustomOptions : public QGCOptions
{
public:
    CustomOptions(CustomPlugin *plugin, QObject* parent = nullptr);

    // 重写 QGCOptions 的虚函数，定制选项行为
    bool wifiReliableForCalibration(void) const final;   // WiFi 是否可用于校准（一般用于高延迟判断）
    bool showFirmwareUpgrade(void) const final;          // 是否显示固件升级界面
    QGCFlyViewOptions* flyViewOptions(void) const final; // 返回飞行视图选项对象

private:
    QGCCorePlugin *_plugin = nullptr;            // 关联的核心插件指针
    CustomFlyViewOptions *_flyViewOptions = nullptr; // 飞行视图选项实例
};

/*===========================================================================*/

// 自定义 QGC 核心插件类（整体应用程序行为的定制入口）
class CustomPlugin : public QGCCorePlugin
{
    Q_OBJECT
public:
    explicit CustomPlugin(QObject *parent = nullptr);
    ~CustomPlugin();

    static QGCCorePlugin *instance();             // 获取插件单例

    // 以下重写 QGCCorePlugin 的虚函数，实现定制
    void init() final;                            // 插件初始化
    void cleanup() final;                         // 插件清理
    QGCOptions* options(void) final;              // 返回选项对象
    QString brandImageIndoor(void) const final;   // 室内品牌图片路径
    QString brandImageOutdoor(void) const final;  // 室外品牌图片路径
    bool overrideSettingsGroupVisibility(const QString &name) final; // 覆盖设置分组的可见性
    bool adjustSettingMetaData(const QString& settingsGroup, FactMetaData& metaData) final; // 调整设置元数据
    void paletteOverride(const QString &colorName, QGCPalette::PaletteColorInfo_t& colorInfo) final; // 覆盖调色板颜色
    QQmlApplicationEngine* createQmlApplicationEngine(QObject* parent) final; // 创建 QML 应用引擎

private slots:
    void _advancedChanged(bool advanced);         // 高级模式切换时的槽函数

private:
    void _addSettingsEntry(const QString& title, const char* qmlFile, const char* iconFile = nullptr);
    // 添加自定义设置界面入口（标题、QML文件、图标）

private:
    CustomOptions*  _options = nullptr;           // 选项对象
    QQmlApplicationEngine *_qmlEngine = nullptr;  // QML 引擎
    class CustomOverrideInterceptor *_selector = nullptr; // URL 拦截器
    QVariantList    _customSettingsList;          // 自定义设置列表（勿与基类的 _customSettingsList 混淆）
};

/*===========================================================================*/

// 自定义 QML URL 拦截器（用于替换或重定向 QML 资源）
class CustomOverrideInterceptor : public QQmlAbstractUrlInterceptor
{
public:
    CustomOverrideInterceptor();

    // 重写拦截函数：对每个加载的 QML URL 进行拦截并返回可能修改后的 URL
    QUrl intercept(const QUrl &url, QQmlAbstractUrlInterceptor::DataType type) final;
};
