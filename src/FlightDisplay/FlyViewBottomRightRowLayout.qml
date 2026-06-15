/****************************************************************************
 *
 * (c) 2009-2020 QGROUNDCONTROL PROJECT <http://www.qgroundcontrol.org>
 *
 * QGroundControl is licensed according to the terms in the file
 * COPYING.md in the root of the source code directory.
 *
 ****************************************************************************/

import QtQuick
import QtQuick.Layouts

import QGroundControl
import QGroundControl.Controls
import QGroundControl.FlightDisplay
import QGroundControl.ScreenTools

RowLayout {
    id: _root

    property bool _pilotMode: !QGroundControl.corePlugin.showAdvancedUI
    property real pilotWidth: ScreenTools.defaultFontPixelWidth * 78

    TelemetryValuesBar {
        Layout.alignment:       Qt.AlignBottom
        Layout.preferredWidth:  _pilotMode ? pilotWidth : -1
        extraWidth:             _pilotMode ? 0 : instrumentPanel.extraValuesWidth
        settingsGroup:          factValueGrid.telemetryBarSettingsGroup
        specificVehicleForCard: null // Tracks active vehicle
    }

    FlyViewInstrumentPanel {
        id:                 instrumentPanel
        Layout.alignment:   Qt.AlignBottom
        visible:            !_pilotMode && QGroundControl.corePlugin.options.flyView.showInstrumentPanel && _showSingleVehicleUI
    }
}
