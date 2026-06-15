const fs = require("fs");
const path = require("path");

const files = ["qgc_source_zh_CN.ts", "qgc_json_zh_CN.ts"];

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

function normalizeSource(s) {
  return decodeXml(s).replace(/\r/g, "").replace(/\s+/g, " ").trim();
}

const exact = new Map(Object.entries({
  "Avoid ADSB": "避让 ADSB",
  "The vehicle parameters required for follow me are currently set in a way which is not supported. Using follow with this setup may lead to unpredictable/hazardous results.": "跟随模式所需的飞行器参数当前设置方式不受支持。使用此设置进行跟随可能导致不可预测或危险的结果。",
  "Point Vehicle": "指向飞行器",
  "Vehicle Offsets": "飞行器偏移",
  "If the vehicle reports a high current read when there is little or no current going through it, adjust the Amps Offset. It should be equal to the voltage reported by the sensor when the current is zero.": "如果飞行器在几乎没有电流通过时报告较高电流读数，请调整电流偏移。该值应等于电流为零时传感器报告的电压值。",
  "Mavlink traffic is being forwarded to a support server": "MAVLink 流量正在转发到支持服务器",
  "Arm": "解锁",
  "Disarm": "上锁",
  "Param file github json download failed: %1": "从 GitHub 下载 JSON 参数文件失败：%1",
  "Error during Solo video link setup: %1": "Solo 视频链路设置时出错：%1",
  "Unable to pause vehicle.": "无法暂停飞行器。",
  "Unable to start takeoff: Vehicle is already in the air.": "无法开始起飞：飞行器已经在空中。",
  "Loiter above Home for:": "在 Home 上方盘旋：",
  "Logic when Dry:": "干触点逻辑：",
  "CompassMot only works well if you have a battery current monitor because the magnetic interference is linear with current drawn.": "只有安装电池电流监测器时，CompassMot 才能良好工作，因为磁干扰与电流消耗呈线性关系。",
  "It is technically possible to set-up CompassMot using throttle but this is not recommended.": "技术上可以使用油门设置 CompassMot，但不推荐这样做。",
  "Click Ok to start CompassMot calibration.": "点击“确定”开始 CompassMot 校准。",
  "Compasses:": "罗盘：",
  "Frame setup allows you to choose your vehicle's motor configuration. Install <b>clockwise</b><br>propellers on the <b>green thrusters</b> and <b>counter-clockwise</b> propellers on the <b>blue thrusters</b><br>(or vice-versa). The flight controller will need to be rebooted to apply changes.<br>When selecting a frame, you can choose to load the default parameter set for that frame configuration if available.": "机架设置用于选择飞行器的电机配置。请在 <b>绿色推进器</b> 上安装 <b>顺时针</b><br>螺旋桨，在 <b>蓝色推进器</b> 上安装 <b>逆时针</b> 螺旋桨<br>（反过来也可以）。应用更改需要重启飞控。<br>选择机架时，如果有可用的默认参数集，也可以选择为该机架配置加载默认参数。",
  "Roll axis angle controller P gain": "横滚轴角度控制器 P 增益",
  "Pitch axis angle controller P gain": "俯仰轴角度控制器 P 增益",
  "Yaw axis angle controller P gain": "偏航轴角度控制器 P 增益",
  "CrashLogs": "崩溃日志",
  "Unable to retrieve block from ihx: index %1": "无法从 ihx 取回区块：索引 %1",
  "Unable to put radio into command mode +++": "无法将电台置入命令模式 +++",
  "Unable to reboot radio (ready read)": "无法重启电台（等待读取）",
  "Incorrectly formatted line in .ihx file, line too short": ".ihx 文件中存在格式错误的行，行过短",
  "Either firmware list is still downloading, or no firmware is available for current selection.": "固件列表仍在下载，或当前选择没有可用固件。",
  "Beta Testing (beta)": "Beta 测试（beta）",
  "Empty Filename.": "文件名为空。",
  "_activeVehicle(%1) _vehicleArmed(%2) guidedModeSupported(%3) _vehicleFlying(%4) _vehicleWasFlying(%5) _vehicleInRTLMode(%6) pauseVehicleSupported(%7) _vehiclePaused(%8) _flightMode(%9) _missionItemCount(%10) roiSupported(%11) orbitSupported(%12) _missionActive(%13) _hideROI(%14) _hideOrbit(%15)": "当前飞行器(%1) 已解锁(%2) 支持引导模式(%3) 正在飞行(%4) 曾经飞行(%5) 处于返航模式(%6) 支持暂停(%7) 已暂停(%8) 飞行模式(%9) 任务项目数(%10) 支持 ROI(%11) 支持绕飞(%12) 任务激活(%13) 隐藏 ROI(%14) 隐藏绕飞(%15)",
  "QGroundControl Discord Channel": "QGroundControl Discord 频道",
  "Unable to save telemetry log. Error copying telemetry to '%1': '%2'.": "无法保存遥测日志。将遥测复制到“%1”时出错：“%2”。",
  "Could not find doJumpId: %1": "找不到 doJumpId：%1",
  "Param %1 incorrect type %2, must be double or null": "参数 %1 类型 %2 不正确，必须为 double 或 null",
  "Use auto-tuning": "使用自动调参",
  "Manual": "手动",
  "Unable to change altitude, home position unknown.": "无法更改高度，Home 位置未知。",
  "Unable to change altitude, home position altitude unknown.": "无法更改高度，Home 位置高度未知。",
  "Internal Error: Call to Vehicle _requestNextMissionItem with no more indices to read": "内部错误：调用 Vehicle::_requestNextMissionItem 时没有更多索引可读取",
  "Unable to reopen log file %1: %2": "无法重新打开日志文件 %1：%2",
  "Bind an RC Channel to a parameter value. Tuning IDs can be mapped to an RC Channel from Radio Setup page.": "将遥控通道绑定到参数值。调参 ID 可在电台设置页面映射到遥控通道。",
  "Show obstacle distance overlay": "显示障碍物距离叠加层",
  "Not Connected": "未连接",
  "Herelink AirUnit": "Herelink 空中端",
  "Herelink Hotspot": "Herelink 热点",
  "Use preflight checklist": "使用飞前检查单",
  "Access token to Mapbox maps": "Mapbox 地图访问令牌",
  "Currently selected map provider for flight maps": "飞行地图当前选择的地图提供商",
  "Set actuator": "设置执行器",
  "Session": "会话",
  "Az:": "方位角：",
  "Gyro 2": "陀螺仪 2",
  "Accelerometer 2": "加速度计 2",
  "Magnetometer 2": "磁力计 2",
  "System %1": "系统 %1",
  "Provider": "提供商",
  "ArduPilot": "ArduPilot",
  "Bluetooth": "蓝牙",
  "Actual AMSL alt sent: %1 %2": "已发送实际海平面高度：%1 %2",
  "Apply new altitude": "应用新高度",
  "Alt Land": "着陆高度",
  "Plan overwrite": "覆盖计划"
  ,"30 ft": "30 英尺",
  "AirLink": "AirLink",
  "Pixhawk": "Pixhawk",
  "SiK Radio": "SiK 电台",
  "LibrePilot": "LibrePilot",
  "Zero-Conf": "Zero-Conf",
  "Mapbox": "Mapbox",
  "Esri": "Esri",
  "VWorld": "VWorld",
  "ArduCopter": "ArduCopter",
  "ArduPlane": "ArduPlane",
  "sec": "秒",
  "deg/s": "度/秒",
  "deg": " 度",
  "(CalcT)": "(CalcT)",
  "(TerrF)": "(TerrF)",
  "Radio Not Ready": "电台未就绪",
  "Reset successful": "重置成功",
  "Orientations": "方向",
  "Factory reset": "恢复出厂设置",
  "Data Bits": "数据位",
  "%1 Config": "%1 配置",
  "Optical Flow": "光流",
  "Buttons": "按钮",
  "Transition Direction": "转换方向",
  "Server Address": "服务器地址",
  "dBm": "dBm",
  "Extra 1": "附加 1",
  "Extra 2": "附加 2",
  "Extra 3": "附加 3",
  "Tolerance": "容差",
  "Example: 127.0.0.1:14550": "示例：127.0.0.1:14550",
  "Feet": "英尺",
  "Airship": "飞艇",
  "3DR Solo (requires restart)": "3DR Solo（需要重启）",
  "Parrot Discovery": "Parrot Discovery",
  "null": "空",
  "Offline editing cruise speed": "离线编辑巡航速度",
  "Language": "语言",
  "User-selected brand image": "用户选择的品牌图片",
  "Sat Count": "卫星数量",
  "Clip Count (3)": "片段数量 (3)",
  "Temperature (3)": "温度 (3)",
  "Rangefinder": "测距仪",
  "Vy": "Vy",
  "Vz": "Vz",
  "Delay until the specified time is reached.": "延迟直到达到指定时间。",
  "Clockwise,Shortest,Counter-Clockwise": "顺时针,最短,逆时针",
  "Gripper Mechanism": "夹爪机构",
  "Specify the distance between each photo": "指定每张照片之间的距离"
}));

function translateByPattern(source) {
  let match = source.match(/^Font Point Size ([0-9.]+)$/);
  if (match) return `字体点大小 ${match[1]}`;
  match = source.match(/^([0-9]+)Hz$/);
  if (match) return `${match[1]}Hz`;
  return null;
}

for (const file of files) {
  const fullPath = path.join(__dirname, file);
  let xml = fs.readFileSync(fullPath, "utf8");
  let changed = 0;

  xml = xml.replace(/<message>([\s\S]*?)<\/message>/g, (message) => {
    const sourceMatch = message.match(/<source(?:[^>]*)>([\s\S]*?)<\/source>|<source\s*\/>/);
    const translationMatch = message.match(/<translation(?:\s+[^>]*)?>[\s\S]*?<\/translation>|<translation\s+type="unfinished"\s*\/>/);
    if (!sourceMatch || !translationMatch) return message;

    const source = sourceMatch[1] == null ? "" : normalizeSource(sourceMatch[1]);
    if (source === "" && /type="unfinished"/.test(translationMatch[0])) {
      changed++;
      return message.replace(translationMatch[0], "<translation></translation>");
    }

    const replacement = exact.get(source) || translateByPattern(source);
    if (!replacement) return message;

    changed++;
    return message.replace(translationMatch[0], `<translation>${encodeXml(replacement)}</translation>`);
  });

  fs.writeFileSync(fullPath, xml, "utf8");
  console.log(`${file}: final fixes ${changed}`);
}
