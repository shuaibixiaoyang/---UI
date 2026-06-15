/****************************************************************************
 *
 * (c) 2009-2020 QGROUNDCONTROL PROJECT <http://www.qgroundcontrol.org>
 *
 * QGroundControl is licensed according to the terms in the file
 * COPYING.md in the root of the source code directory.
 *
 ****************************************************************************/

import QtQuick
import QtMultimedia

// 视频输出显示组件（用来显示图传画面）
VideoOutput {
    id:             videoOutput        // 给视频窗口起个名字：videoOutput
    anchors.fill:   parent             // 让视频铺满整个父窗口（全屏显示）
    fillMode:       VideoOutput.PreserveAspectCrop  // 画面裁剪模式：保持比例，填满窗口
}
