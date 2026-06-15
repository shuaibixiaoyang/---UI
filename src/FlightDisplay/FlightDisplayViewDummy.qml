/****************************************************************************
 *
 * (c) 2009-2020 QGROUNDCONTROL PROJECT <http://www.qgroundcontrol.org>
 *
 * QGroundControl is licensed according to the terms in the file
 * COPYING.md in the root of the source code directory.
 *
 ****************************************************************************/

import QtQuick

// 半透明黑色遮罩层
Rectangle {
    anchors.fill:   parent    // 大小和父控件完全一样（铺满全屏）
    color:          Qt.rgba(0,0,0,0.75)  // 颜色：黑色，透明度75%
}
