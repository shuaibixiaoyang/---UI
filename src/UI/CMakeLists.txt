add_subdirectory(AppSettings)
add_subdirectory(toolbar)

qt_add_library(MainWindowModule STATIC)

qt_add_qml_module(MainWindowModule
    URI QGroundControl.MainWindow
    VERSION 1.0
    RESOURCE_PREFIX /qml
    QML_FILES
        CommunicationWorkspace.qml
        ConnectionWorkspace.qml
        FormationWorkspace.qml
        GroundStationWorkbench.qml
        LogReplayWorkspace.qml
        MainWindow.qml
        VehicleStatusWorkspace.qml
        WorkspacePage.qml
    NO_PLUGIN
)
