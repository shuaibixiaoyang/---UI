/****************************************************************************
 *
 * (c) 2009-2020 QGROUNDCONTROL PROJECT <http://www.qgroundcontrol.org>
 *
 * QGroundControl is licensed according to the terms in the file
 * COPYING.md in the root of the source code directory.
 *
 ****************************************************************************/

// Custom builds can override this file to add custom guided actions.

import QtQml
//这是一个空白模板，开发者想加自定义无人机操作时，就在这两个函数里写代码，默认状态下完全不生效
QtObject {
    //确认动作
    function customConfirmAction(actionCode, actionData, mapIndicator, confirmDialog) {
        return false // false = action not handled here
    }
    //执行动作
    function customExecuteAction(actionCode, actionData, sliderOutputValue, optionCheckedode) {
        return false // false = action not handled here
    }
}
