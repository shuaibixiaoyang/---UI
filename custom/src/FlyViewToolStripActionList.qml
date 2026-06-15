/****************************************************************************
 *
 * (c) 2009-2020 QGROUNDCONTROL PROJECT <http://www.qgroundcontrol.org>
 *
 * QGroundControl is licensed according to the terms in the file
 * COPYING.md in the root of the source code directory.
 *
 ****************************************************************************/

import QtQml.Models

import QGroundControl
import QGroundControl.Controls

ToolStripActionList {
    id: _root

    signal displayPreFlightChecklist
    model: [
        GuidedActionTakeoff { },
        GuidedActionRTL { },
        GuidedActionLand { },
        GuidedActionPause { },
        PreFlightCheckListShowAction { onTriggered: displayPreFlightChecklist() },
        FlyViewAdditionalActionsButton {
            visible: QGroundControl.corePlugin.showAdvancedUI
        },
        GuidedToolStripAction {
            text:       _guidedController._customController.customButtonTitle
            iconSource: "/res/gear-white.svg"
            visible:    QGroundControl.corePlugin.showAdvancedUI && !(mainWindow ? mainWindow.modeCenterHideCustomButton : true)
            enabled:    QGroundControl.corePlugin.showAdvancedUI && !(mainWindow ? mainWindow.modeCenterHideCustomButton : true)
            actionID:   _guidedController._customController.actionCustomButton
}
    ]
}
