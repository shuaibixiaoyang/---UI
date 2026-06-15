const fs = require("fs");
const path = require("path");

const baseDir = __dirname;

function decodeXml(s) {
  return s
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">")
    .replace(/&quot;/g, '"')
    .replace(/&apos;/g, "'")
    .replace(/&amp;/g, "&");
}

function encodeXml(s) {
  return s
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;")
    .replace(/'/g, "&apos;");
}

const replacements = new Map(Object.entries({
  "Item #%1": "项目 #%1",
  "Switches to '%1' when you click Stop.": "点击“停止”后切换到“%1”。",
  "Frame: %1": "机架：%1",
  "Channel 15": "通道 15",
  "Follow Me": "跟随我",
  "Blue Robotics Power Sense Module": "Blue Robotics 电源检测模块",
  "Host name:": "主机名：",
  "Power module not set up": "电源模块未设置",
  "Accelerometer(s):": "加速度计：",
  "Beep": "蜂鸣",
  "n/a": "不适用",
  "Remaining": "剩余",
  "Function": "功能",
  "Get Device:": "获取设备：",
  "Component %1": "组件 %1",
  "Qt Platform:": "Qt 平台：",
  "Final approach": "最终进近",
  "Approach": "进近",
  "Actions": "动作",
  "Reset Images": "重置图像",
  "Gripper Close": "夹爪关闭",
  "Provider": "提供商",
  "Send status text + voice": "发送状态文本 + 语音",
  "Throttle": "油门",
  "Rebooting board": "正在重启板卡",
  "Apply new altitude": "应用新高度",
  "Alt Land": "着陆高度",
  "Plan overwrite": "覆盖计划",
  "(Passed)": "（通过）",
  "Unable to open file: '%1', error: %2": "无法打开文件：“%1”，错误：%2",
  "ROI here": "在此设置 ROI",
  "Arm (MV)": "解锁（多飞行器）",
  "Disarm (MV)": "上锁（多飞行器）",
  "QGC functions do not support shift actions": "QGC 功能不支持 Shift 动作",
  "Load KML/SHP...": "加载 KML/SHP...",
  "Actual AMSL alt sent: %1 %2": "已发送实际海平面高度：%1 %2",
  "PID Tuning": "PID 调参",
  "MGRS coordinate": "MGRS 坐标",
  "Yaw": "偏航",
  "Pitch": "俯仰",
  "Direction of next waypoint,Any direction": "下一航点方向,任意方向",
  "Travel to a position and Loiter around the specified position for an amount of time.": "飞往某个位置，并围绕指定位置盘旋一段时间。",
  "Loiter Time": "盘旋时间",
  "Direction of next waypoint,Current direction": "下一航点方向,当前方向",
  "Precision Land": "精准降落",
  "Disabled,Opportunistic,Required": "禁用,伺机执行,必需",
  "Transition Heading": "转换航向",
  "Default,Next waypoint,Takeoff,Specified,Any": "默认,下一航点,起飞,指定,任意",
  "Approach Alt": "进近高度",
  "Delay the mission until the specified heading is reached.": "延迟任务，直到达到指定航向。",
  "Heading": "航向",
  "Control high latency link": "控制高延迟链路",
  "Fixed Wing,Multi-Rotor,VTOL,Rover,Sub,Mavlink Generic": "固定翼,多旋翼,VTOL,车/船,潜航器,MAVLink 通用",
  "Disabled,Error,Warning,FixMe,Info,Debug,Log,Trace": "禁用,错误,警告,修复提示,信息,调试,日志,跟踪",
  "n/a,All Flight Systems,Propulsion,Avionics,Payload": "不适用,所有飞行系统,推进,航电,载荷",
  "n/a,LIPO,LIFE,LION,NIMH": "不适用,LIPO,LIFE,LION,NIMH",
  "n/a,Ok,Low,Critical,Emergency,Failed,Unhealthy,Charging": "不适用,正常,低,严重,紧急,失败,不健康,充电中"
}));

function normalizeSource(s) {
  return s.replace(/\r/g, "").replace(/\s+/g, " ").trim();
}

for (const file of ["qgc_source_zh_CN.ts", "qgc_json_zh_CN.ts"]) {
  const fullPath = path.join(baseDir, file);
  let xml = fs.readFileSync(fullPath, "utf8");
  let changed = 0;
  xml = xml.replace(/<message>([\s\S]*?)<\/message>/g, (message) => {
    const sourceMatch = message.match(/<source>([\s\S]*?)<\/source>/);
    const translationMatch = message.match(/<translation(?:\s+[^>]*)?>([\s\S]*?)<\/translation>|<translation\s+type="unfinished"\s*\/>/);
    if (!sourceMatch || !translationMatch) {
      return message;
    }
    const source = normalizeSource(decodeXml(sourceMatch[1]));
    if (source === "" && /<translation\s+type="unfinished"\s*\/>/.test(message)) {
      changed++;
      return message.replace(/<translation\s+type="unfinished"\s*\/>/, "<translation></translation>");
    }
    if (!replacements.has(source)) {
      return message;
    }
    const replacement = encodeXml(replacements.get(source));
    changed++;
    return message.replace(/<translation(?:\s+[^>]*)?>[\s\S]*?<\/translation>|<translation\s+type="unfinished"\s*\/>/, `<translation>${replacement}</translation>`);
  });
  fs.writeFileSync(fullPath, xml, "utf8");
  console.log(`${file}: refined ${changed} messages`);
}
