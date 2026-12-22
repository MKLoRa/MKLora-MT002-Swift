//
//  MKAKSwiftTaskAdopter.swift
//  MKLoRaWANAKSwiftSDK
//
//  Created by aa on 2026/12/18.
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

/// 通信数据解析（对应 OC `MKAKTaskAdopter`）
public enum MKAKSwiftTaskAdopter {

    // MARK: - Public method

    /// 解析读特征返回的数据
    public static func parseReadData(with characteristic: CBCharacteristic) -> [String: Any] {
        guard let readData = characteristic.value else {
            return [:]
        }
        switch characteristic.uuid.uuidString.uppercased() {
        case "2A24":
            // 产品型号
            return dataParserGetDataSuccess(["modeID": utf8String(readData)], .readDeviceModel)
        case "2A26":
            // firmware
            return dataParserGetDataSuccess(["firmware": utf8String(readData)], .readFirmware)
        case "2A27":
            // hardware
            return dataParserGetDataSuccess(["hardware": utf8String(readData)], .readHardware)
        case "2A28":
            // soft ware
            return dataParserGetDataSuccess(["software": utf8String(readData)], .readSoftware)
        case "2A29":
            // manufacturerKey
            return dataParserGetDataSuccess(["manufacturer": utf8String(readData)], .readManufacturer)
        case "AA00":
            // 密码相关
            let content = MKSwiftBleSDKAdopter.hexStringFromData(readData)
            let state = content.count == 12 ? hexSubstring(content, 10, 2) : ""
            return dataParserGetDataSuccess(["state": state], .connectPassword)
        case "AA02":
            return parseCustomData(readData)
        default:
            return [:]
        }
    }

    /// 解析写特征返回的数据
    public static func parseWriteData(with characteristic: CBCharacteristic) -> [String: Any] {
        [:]
    }

    // MARK: - 数据解析

    /// 解析自定义特征（AA02）返回的数据
    private static func parseCustomData(_ readData: Data) -> [String: Any] {
        let readString = MKSwiftBleSDKAdopter.hexStringFromData(readData)
        let headerString = hexSubstring(readString, 0, 2)
        if headerString == "ee" {
            // 分包协议
            return parsePacketData(readData)
        }
        if headerString != "ed" {
            return [:]
        }
        let dataLen = MKSwiftBleSDKAdopter.getDecimalWithHex(readString, range: NSRange(location: 8, length: 2))
        if readData.count != dataLen + 5 {
            return [:]
        }
        let flag = hexSubstring(readString, 2, 2)
        let cmd = hexSubstring(readString, 4, 4)
        let content = hexSubstring(readString, 10, dataLen * 2)
        // 不分包协议
        if flag == "00" {
            // 读取
            return parseCustomReadData(content, cmd: cmd, data: readData)
        }
        if flag == "01" {
            return parseCustomConfigData(content, cmd: cmd)
        }
        return [:]
    }

    /// 解析分包数据
    private static func parsePacketData(_ readData: Data) -> [String: Any] {
        let readString = MKSwiftBleSDKAdopter.hexStringFromData(readData)
        let flag = hexSubstring(readString, 2, 2)
        let cmd = hexSubstring(readString, 4, 4)
        if flag == "00" {
            // 读取
            let totalNum = decimalString(readString, 8, 2)
            let index = decimalString(readString, 10, 2)
            let len = MKSwiftBleSDKAdopter.getDecimalWithHex(readString, range: NSRange(location: 12, length: 2))
            if (Int(index) ?? 0) >= (Int(totalNum) ?? 0) {
                return [:]
            }
            var operationID: MKAKSwiftTaskOperationID = .default

            var subData = Data()
            if 7 + len <= readData.count {
                subData = readData.subdata(in: 7..<(7 + len))
            }
            let resultDic: [String: Any] = [
                MKAKSwiftTaskAdopterKey.totalNum: totalNum,
                MKAKSwiftTaskAdopterKey.totalIndex: index,
                MKAKSwiftTaskAdopterKey.content: subData,
            ]
            if cmd == "041a" {
                // 读取Adv Name过滤规则
                operationID = .readFilterAdvNameList
            }
            return dataParserGetDataSuccess(resultDic, operationID)
        }
        if flag == "01" {
            // 配置
            var operationID: MKAKSwiftTaskOperationID = .default
            let content = hexSubstring(readString, 10, 2)
            let success = (content == "01")

            if cmd == "041a" {
                // 配置Adv Name过滤规则
                operationID = .configFilterAdvNameList
            }
            return dataParserGetDataSuccess(["success": success], operationID)
        }
        return [:]
    }

    /// 解析不分包的读取数据
    private static func parseCustomReadData(_ content: String, cmd: String, data: Data) -> [String: Any] {
        switch cmd {
        case "0015":
            // 读取MAC地址
            let macAddress = [
                hexSubstring(content, 0, 2),
                hexSubstring(content, 2, 2),
                hexSubstring(content, 4, 2),
                hexSubstring(content, 6, 2),
                hexSubstring(content, 8, 2),
                hexSubstring(content, 10, 2),
            ].joined(separator: ":")
            return dataParserGetDataSuccess(["macAddress": macAddress.uppercased()], .readMacAddress)
        case "0021":
            // 读取时区
            return dataParserGetDataSuccess(["timeZone": MKSwiftBleSDKAdopter.signedHexTurnToInt(content)], .readTimeZone)
        case "0022":
            // 读取设备心跳间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readHeartbeatInterval)
        case "0023":
            // 读取指示灯功能
            let indicatorSettings = MKAKSwiftSDKDataAdopter.fetchIndicatorSettings(content)
            return dataParserGetDataSuccess(["indicatorSettings": indicatorSettings], .readIndicatorSettings)
        case "0024":
            // 读取磁铁开机方式选择
            return dataParserGetDataSuccess(["method": decimalString(content)], .readMagnetTurnOnMethod)
        case "0025":
            // 读取霍尔关机功能
            return dataParserGetDataSuccess(["isOn": content == "01"], .readHallPowerOffStatus)
        case "0026":
            // 读取关机信息上报
            return dataParserGetDataSuccess(["isOn": content == "01"], .readShutdownPayloadStatus)
        case "0028":
            // 读取三轴唤醒条件
            let resultDic: [String: Any] = [
                "threshold": decimalString(content, 0, 2),
                "duration": decimalString(content, 2, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readThreeAxisWakeupConditions)
        case "0029":
            // 读取运动检测判断
            let resultDic: [String: Any] = [
                "threshold": decimalString(content, 0, 2),
                "duration": decimalString(content, 2, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readThreeAxisMotionParameters)
        case "002b":
            // 读取三轴传感器总开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readThreeAxisSensorStatus)
        case "0040":
            // 读取电池电压
            return dataParserGetDataSuccess(["voltage": decimalString(content)], .readBatteryVoltage)
        case "0041":
            // 读取产测状态
            return dataParserGetDataSuccess(["status": decimalString(content)], .readPCBAStatus)
        case "0042":
            // 读取自检故障原因
            return dataParserGetDataSuccess(["status": content], .readSelftestStatus)
        case "0101":
            // 读取电池信息
            return dataParserGetDataSuccess(batteryInformation(content), .readBatteryInformation)
        case "0102":
            // 读取上一周期电池电量消耗
            return dataParserGetDataSuccess(batteryInformation(content), .readLastCycleBatteryInformation)
        case "0103":
            // 读取所有周期电池电量消耗
            return dataParserGetDataSuccess(batteryInformation(content), .readAllCycleBatteryInformation)
        case "0106":
            // 读取低电触发心跳开关状态
            return dataParserGetDataSuccess(["isOn": content == "01"], .readLowPowerPayloadStatus)
        case "0107":
            // 读取低电状态下低电信息包上报间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readLowPowerPayloadInterval)
        case "010a":
            // 读取LORA低电判定条件-电压值
            return dataParserGetDataSuccess(["threshold": decimalString(content)], .readLowPowerLoRaVoltageThreshold)
        case "010b":
            // 读取LORA低电判定条件-最小采样间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readLowPowerLoRaMinSampleInterval)
        case "010c":
            // 读取LORA低电判定条件-连续采样次数
            return dataParserGetDataSuccess(["times": decimalString(content)], .readLowPowerLoRaSampleTimes)
        case "0200":
            // 读取密码开关
            return dataParserGetDataSuccess(["need": content == "01"], .readConnectationNeedPassword)
        case "0201":
            // 读取密码
            return dataParserGetDataSuccess(["password": utf8String(data, offset: 5)], .readPassword)
        case "0202":
            // 读取广播超时时长
            return dataParserGetDataSuccess(["timeout": decimalString(content)], .readBroadcastTimeout)
        case "0203":
            // 读取Beacon模式开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readBeaconStatus)
        case "0204":
            // 读取广播间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readAdvInterval)
        case "0205":
            // 读取设备Tx Power
            let txPower = MKAKSwiftSDKDataAdopter.fetchTxPowerValueString(content)
            return dataParserGetDataSuccess(["txPower": txPower], .readTxPower)
        case "0206":
            // 读取设备广播名称
            return dataParserGetDataSuccess(["deviceName": utf8String(data, offset: 5)], .readDeviceName)
        case "0300":
            // 读取工作模式
            return dataParserGetDataSuccess(["mode": decimalString(content)], .readWorkMode)
        case "0310":
            // 读取待机模式定位策略
            return dataParserGetDataSuccess(["strategy": decimalString(content)], .readStandbyModePositioningStrategy)
        case "0320":
            // 读取定期模式定位策略
            return dataParserGetDataSuccess(["strategy": decimalString(content)], .readPeriodicModePositioningStrategy)
        case "0321":
            // 读取定期模式上报间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readPeriodicModeReportInterval)
        case "0330":
            // 读取定时模式定位策略
            return dataParserGetDataSuccess(["strategy": decimalString(content)], .readTimingModePositioningStrategy)
        case "0331":
            // 读取定时模式时间点
            let list = MKAKSwiftSDKDataAdopter.parseTimingModeReportingTimePoint(content)
            return dataParserGetDataSuccess(["pointList": list], .readTimingModeReportingTimePoint)
        case "0340":
            // 读取运动模式-运动开始事件信息开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readMotionModeEventsNotifyEventOnStart)
        case "0341":
            // 读取运动模式-运动开始定位开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readMotionModeEventsFixOnStart)
        case "0342":
            // 读取运动开始定位策略
            return dataParserGetDataSuccess(["strategy": decimalString(content)], .readMotionModePosStrategyOnStart)
        case "0343":
            // 读取运动开始定位上报次数
            return dataParserGetDataSuccess(["number": decimalString(content)], .readMotionModeNumberOfFixOnStart)
        case "0350":
            // 读取运动模式-运动中事件信息开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readMotionModeEventsNotifyEventInTrip)
        case "0351":
            // 读取运动模式-运动中定位开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readMotionModeEventsFixInTrip)
        case "0352":
            // 读取运动中定位策略
            return dataParserGetDataSuccess(["strategy": decimalString(content)], .readMotionModePosStrategyInTrip)
        case "0353":
            // 读取运动中定位间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readMotionModeReportIntervalInTrip)
        case "0360":
            // 读取运动模式-运动结束事件信息开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readMotionModeEventsNotifyEventOnEnd)
        case "0361":
            // 读取运动模式-运动结束定位开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readMotionModeEventsFixOnEnd)
        case "0362":
            // 读取运动结束定位策略
            return dataParserGetDataSuccess(["strategy": decimalString(content)], .readMotionModePosStrategyOnEnd)
        case "0363":
            // 读取运动结束定位间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readMotionModeReportIntervalOnEnd)
        case "0364":
            // 读取运动结束定位次数
            return dataParserGetDataSuccess(["number": decimalString(content)], .readMotionModeNumberOfFixOnEnd)
        case "0365":
            // 读取运动结束判断时间
            return dataParserGetDataSuccess(["time": decimalString(content)], .readMotionModeTripEndTimeout)
        case "0370":
            // 读取运动模式-静止定位开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readMotionModeEventsFixOnStationaryState)
        case "0371":
            // 读取运动静止状态定位策略
            return dataParserGetDataSuccess(["strategy": decimalString(content)], .readPosStrategyOnStationary)
        case "0372":
            // 读取运动禁止状态上报间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readReportIntervalOnStationary)
        case "0380":
            // 读取定时+定期模式-定位策略
            return dataParserGetDataSuccess(["strategy": decimalString(content)], .readTimeSegmentedModeStrategy)
        case "0381":
            // 读取定时+定期模式-定时时间段
            let list = MKAKSwiftSDKDataAdopter.parseTimeSegmentedModeTimePeriodSetting(content)
            return dataParserGetDataSuccess(["timeList": list], .readTimeSegmentedModeTimePeriodSetting)
        case "0400":
            // 读取蓝牙扫描phy选择
            return dataParserGetDataSuccess(["phyType": decimalString(content)], .readScanningPHYType)
        case "0401":
            // 读取RSSI过滤规则
            return dataParserGetDataSuccess(["rssi": String(MKSwiftBleSDKAdopter.signedHexTurnToInt(content))],
                                            .readRssiFilterValue)
        case "0402":
            // 读取广播内容过滤逻辑
            return dataParserGetDataSuccess(["relationship": decimalString(content)], .readFilterRelationship)
        case "0403":
            // 读取过滤设备类型开关
            let resultDic: [String: Any] = [
                "other": hexSubstring(content, 0, 2) == "01",
                "iBeacon": hexSubstring(content, 2, 2) == "01",
                "uid": hexSubstring(content, 4, 2) == "01",
                "url": hexSubstring(content, 6, 2) == "01",
                "tlm": hexSubstring(content, 8, 2) == "01",
                "bxp_acc": hexSubstring(content, 10, 2) == "01",
                "bxp_th": hexSubstring(content, 12, 2) == "01",
                "bxp_ts": hexSubstring(content, 14, 2) == "01",
                "bxp_deviceInfo": hexSubstring(content, 16, 2) == "01",
                "bxp_button": hexSubstring(content, 18, 2) == "01",
                "bxp_pir": hexSubstring(content, 20, 2) == "01",
                "bxp_tof": hexSubstring(content, 22, 2) == "01",
                "bxp_beacon": hexSubstring(content, 24, 2) == "01",
                "nano_beacon": hexSubstring(content, 26, 2) == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterTypeStatus)
        case "0410":
            // 读取精准过滤MAC开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readFilterByMacPreciseMatch)
        case "0411":
            // 读取反向过滤MAC开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readFilterByMacReverseFilter)
        case "0412":
            // 读取MAC过滤列表
            let macList = MKAKSwiftSDKDataAdopter.parseFilterMacList(content)
            return dataParserGetDataSuccess(["macList": macList], .readFilterMACAddressList)
        case "0418":
            // 读取精准过滤Adv Name开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readFilterByAdvNamePreciseMatch)
        case "0419":
            // 读取反向过滤Adv Name开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readFilterByAdvNameReverseFilter)
        case "0420":
            // 读取iBeacon类型过滤开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readFilterByBeaconStatus)
        case "0421":
            // 读取iBeacon类型过滤的Major范围
            return dataParserGetDataSuccess(minMaxValues(content), .readFilterByBeaconMajorRange)
        case "0422":
            // 读取iBeacon类型过滤的Minor范围
            return dataParserGetDataSuccess(minMaxValues(content), .readFilterByBeaconMinorRange)
        case "0423":
            // 读取iBeacon类型过滤的UUID
            return dataParserGetDataSuccess(["uuid": content], .readFilterByBeaconUUID)
        case "0428":
            // 读取UID类型过滤开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readFilterByUIDStatus)
        case "0429":
            // 读取UID类型过滤的Namespace ID
            return dataParserGetDataSuccess(["namespaceID": content], .readFilterByUIDNamespaceID)
        case "042a":
            // 读取UID类型过滤的Instance ID
            return dataParserGetDataSuccess(["instanceID": content], .readFilterByUIDInstanceID)
        case "0430":
            // 读取URL类型过滤开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readFilterByURLStatus)
        case "0431":
            // 读取URL类型过滤内容
            var url = ""
            if !content.isEmpty {
                url = utf8String(data, offset: 5)
            }
            return dataParserGetDataSuccess(["url": url], .readFilterByURLContent)
        case "0438":
            // 读取TLM类型过滤开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readFilterByTLMStatus)
        case "0439":
            // 读取TLM过滤数据类型
            return dataParserGetDataSuccess(["version": decimalString(content)], .readFilterByTLMVersion)
        case "0440":
            // 读取BXP-iBeacon类型过滤开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readFilterByBXPBeaconStatus)
        case "0441":
            // 读取BXP-iBeacon类型过滤的Major范围
            return dataParserGetDataSuccess(minMaxValues(content), .readFilterByBXPBeaconMajorRange)
        case "0442":
            // 读取BXP-iBeacon类型过滤的Minor范围
            return dataParserGetDataSuccess(minMaxValues(content), .readFilterByBXPBeaconMinorRange)
        case "0443":
            // 读取BXP-iBeacon类型过滤的UUID
            return dataParserGetDataSuccess(["uuid": content], .readFilterByBXPBeaconUUID)
        case "0450":
            // 读取BeaconX Pro-ACC设备过滤开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readBXPAccFilterStatus)
        case "0458":
            // 读取BeaconX Pro-T&H设备过滤开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readBXPTHFilterStatus)
        case "0460":
            // 读取BXP-DeviceInfo类型过滤开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readBXPDeviceInfoFilterStatus)
        case "0468":
            // 读取BXP-Button过滤条件开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readBXPButtonFilterStatus)
        case "0469":
            // 读取BXP-Button报警过滤开关
            let resultDic: [String: Any] = [
                "singlePresse": hexSubstring(content, 0, 2) == "01",
                "doublePresse": hexSubstring(content, 2, 2) == "01",
                "longPresse": hexSubstring(content, 4, 2) == "01",
                "abnormal": hexSubstring(content, 6, 2) == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPButtonAlarmFilterStatus)
        case "0470":
            // 读取BXP-T&S TagID类型开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readFilterByBXPTagIDStatus)
        case "0471":
            // 读取BXP-T&S TagID类型精准过滤tagID开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readPreciseMatchTagIDStatus)
        case "0472":
            // 读取读取BXP-T&S TagID类型反向过滤tagID开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readReverseFilterTagIDStatus)
        case "0473":
            // 读取BXP-T&S TagID过滤规则
            let tagIDList = MKAKSwiftSDKDataAdopter.parseFilterMacList(content)
            return dataParserGetDataSuccess(["tagIDList": tagIDList], .readFilterBXPTagIDList)
        case "0478":
            // 读取BXP-TOF设备过滤开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readFilterBXPTofStatus)
        case "0479":
            // 读取BXP-TOF设备过滤MFG code
            let codeList = MKAKSwiftSDKDataAdopter.parseFilterMacList(content)
            return dataParserGetDataSuccess(["codeList": codeList], .readFilterBXPTofMfgCodeList)
        case "0480":
            // 读取PIR过滤开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readFilterByPirStatus)
        case "0481":
            // 读取PIR设备过滤sensor_detection_status
            return dataParserGetDataSuccess(["status": decimalString(content)], .readFilterByPirDetectionStatus)
        case "0482":
            // 读取PIR设备过滤sensor_sensitivity
            return dataParserGetDataSuccess(["sensitivity": decimalString(content)], .readFilterByPirSensorSensitivity)
        case "0483":
            // 读取PIR设备过滤door_status
            return dataParserGetDataSuccess(["status": decimalString(content)], .readFilterByPirDoorStatus)
        case "0484":
            // 读取PIR设备过滤delay_response_status
            return dataParserGetDataSuccess(["status": decimalString(content)], .readFilterByPirDelayResponseStatus)
        case "0485":
            // 读取PIR设备Major过滤范围
            return dataParserGetDataSuccess(minMaxValues(content), .readFilterByPirMajorRange)
        case "0486":
            // 读取PIR设备Minor过滤范围
            return dataParserGetDataSuccess(minMaxValues(content), .readFilterByPirMinorRange)
        case "0490":
            // 读取NanoBeaconInfo类型过滤开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readFilterByNanoBeaconStatus)
        case "0491":
            // 读取NanoBeaconInfo类型过滤ADV TYPE
            return dataParserGetDataSuccess(["type": decimalString(content)], .readFilterByNanoBeaconAdvType)
        case "0492":
            // 读取NanoBeaconInfo类型过滤Trigger Status
            return dataParserGetDataSuccess(["status": decimalString(content)], .readFilterByNanoBeaconTriggerStatus)
        case "04d0":
            // 读取iBeacon上报内容
            let binary = MKSwiftBleSDKAdopter.binaryByhex(content)
            let resultDic: [String: Any] = [
                "uuid": hexSubstring(binary, 7, 1) == "1",
                "major": hexSubstring(binary, 6, 1) == "1",
                "minor": hexSubstring(binary, 5, 1) == "1",
                "measured": hexSubstring(binary, 4, 1) == "1",
                "content": decimalInt(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readBeaconContent)
        case "04d1":
            // 读取UID上报内容
            let binary = MKSwiftBleSDKAdopter.binaryByhex(content)
            let resultDic: [String: Any] = [
                "namespaceID": hexSubstring(binary, 6, 1) == "1",
                "instanceID": hexSubstring(binary, 5, 1) == "1",
                "measured": hexSubstring(binary, 7, 1) == "1",
                "content": decimalInt(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readUIDContent)
        case "04d2":
            // 读取URL上报内容
            let binary = MKSwiftBleSDKAdopter.binaryByhex(content)
            let resultDic: [String: Any] = [
                "url": hexSubstring(binary, 6, 1) == "1",
                "measured": hexSubstring(binary, 7, 1) == "1",
                "content": decimalInt(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readURLContent)
        case "04d3":
            // 读取TLM上报内容
            let binary = MKSwiftBleSDKAdopter.binaryByhex(content)
            let resultDic: [String: Any] = [
                "version": hexSubstring(binary, 7, 1) == "1",
                "battery": hexSubstring(binary, 6, 1) == "1",
                "temperature": hexSubstring(binary, 5, 1) == "1",
                "ADV_CNT": hexSubstring(binary, 4, 1) == "1",
                "SEC_CNT": hexSubstring(binary, 3, 1) == "1",
                "content": decimalInt(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readTLMContent)
        case "04d4":
            // 读取BXP-ACC上报内容
            let binary = MKSwiftBleSDKAdopter.binaryByhex(content)
            let resultDic: [String: Any] = [
                "txPower": hexSubstring(binary, 7, 1) == "1",
                "rangingData": hexSubstring(binary, 6, 1) == "1",
                "advInterval": hexSubstring(binary, 5, 1) == "1",
                "battery": hexSubstring(binary, 4, 1) == "1",
                "sampleRate": hexSubstring(binary, 3, 1) == "1",
                "fullScale": hexSubstring(binary, 2, 1) == "1",
                "motionThreshold": hexSubstring(binary, 1, 1) == "1",
                "axisData": hexSubstring(binary, 0, 1) == "1",
                "content": decimalInt(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPACCContent)
        case "04d5":
            // 读取BXP-T&H上报内容
            let binary = MKSwiftBleSDKAdopter.binaryByhex(content)
            let resultDic: [String: Any] = [
                "txPower": hexSubstring(binary, 7, 1) == "1",
                "rangingData": hexSubstring(binary, 6, 1) == "1",
                "advInterval": hexSubstring(binary, 5, 1) == "1",
                "battery": hexSubstring(binary, 4, 1) == "1",
                "temperature": hexSubstring(binary, 3, 1) == "1",
                "humidity": hexSubstring(binary, 2, 1) == "1",
                "content": decimalInt(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPTHContent)
        case "04d6":
            // 读取BXP-Device Info上报内容
            let binary = MKSwiftBleSDKAdopter.binaryByhex(content)
            let resultDic: [String: Any] = [
                "txPower": hexSubstring(binary, 7, 1) == "1",
                "rangingData": hexSubstring(binary, 6, 1) == "1",
                "advInterval": hexSubstring(binary, 5, 1) == "1",
                "battery": hexSubstring(binary, 4, 1) == "1",
                "deviceProperty": hexSubstring(binary, 3, 1) == "1",
                "switchStatus": hexSubstring(binary, 2, 1) == "1",
                "firmwareVersion": hexSubstring(binary, 1, 1) == "1",
                "deviceName": hexSubstring(binary, 0, 1) == "1",
                "content": decimalInt(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPDeviceInfoContent)
        case "04d7":
            // 读取BXP-T&S上报内容
            let binaryHigh = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 0, 2))
            let binaryLow = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 2, 2))
            let resultDic: [String: Any] = [
                "sensorStatus": hexSubstring(binaryLow, 7, 1) == "1",
                "hallCount": hexSubstring(binaryLow, 6, 1) == "1",
                "motionCount": hexSubstring(binaryLow, 5, 1) == "1",
                "axisData": hexSubstring(binaryLow, 4, 1) == "1",
                "temperature": hexSubstring(binaryLow, 3, 1) == "1",
                "humidity": hexSubstring(binaryLow, 2, 1) == "1",
                "battery": hexSubstring(binaryLow, 1, 1) == "1",
                "tagID": hexSubstring(binaryLow, 0, 1) == "1",
                "deviceName": hexSubstring(binaryHigh, 7, 1) == "1",
                "content": decimalInt(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPTagContent)
        case "04d9":
            // 读取BXP-Tof上报内容
            let binary = MKSwiftBleSDKAdopter.binaryByhex(content)
            let resultDic: [String: Any] = [
                "mfg": hexSubstring(binary, 7, 1) == "1",
                "beacon": hexSubstring(binary, 6, 1) == "1",
                "battery": hexSubstring(binary, 5, 1) == "1",
                "ranging": hexSubstring(binary, 4, 1) == "1",
                "user": hexSubstring(binary, 3, 1) == "1",
                "subType": hexSubstring(binary, 2, 1) == "1",
                "deviceName": hexSubstring(binary, 1, 1) == "1",
                "content": decimalInt(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPTofContent)
        case "04da":
            // 读取BXP-Pir上报内容
            let binaryHigh = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 0, 2))
            let binaryLow = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 2, 2))
            let resultDic: [String: Any] = [
                "pirDelayResponse": hexSubstring(binaryLow, 7, 1) == "1",
                "doorStatus": hexSubstring(binaryLow, 6, 1) == "1",
                "sensorSensitivity": hexSubstring(binaryLow, 5, 1) == "1",
                "sensorDetection": hexSubstring(binaryLow, 4, 1) == "1",
                "battery": hexSubstring(binaryLow, 3, 1) == "1",
                "major": hexSubstring(binaryLow, 2, 1) == "1",
                "minor": hexSubstring(binaryLow, 1, 1) == "1",
                "rssi1m": hexSubstring(binaryLow, 0, 1) == "1",
                "deviceName": hexSubstring(binaryHigh, 7, 1) == "1",
                "content": decimalInt(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPPirContent)
        case "04db":
            // 读取BXP-iBeacon上报内容
            let binary = MKSwiftBleSDKAdopter.binaryByhex(content)
            let resultDic: [String: Any] = [
                "uuid": hexSubstring(binary, 7, 1) == "1",
                "major": hexSubstring(binary, 6, 1) == "1",
                "minor": hexSubstring(binary, 5, 1) == "1",
                "measured": hexSubstring(binary, 4, 1) == "1",
                "txPower": hexSubstring(binary, 3, 1) == "1",
                "advInterval": hexSubstring(binary, 2, 1) == "1",
                "content": decimalInt(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPBeaconContent)
        case "04dc":
            // 读取BXP-Button上报内容
            let binaryHigh = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 0, 2))
            let binaryLow = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 2, 2))
            let resultDic: [String: Any] = [
                "frameType": hexSubstring(binaryLow, 7, 1) == "1",
                "statusFlag": hexSubstring(binaryLow, 6, 1) == "1",
                "triggerCount": hexSubstring(binaryLow, 5, 1) == "1",
                "deviceID": hexSubstring(binaryLow, 4, 1) == "1",
                "firmwareType": hexSubstring(binaryLow, 3, 1) == "1",
                "deviceName": hexSubstring(binaryLow, 2, 1) == "1",
                "fullScale": hexSubstring(binaryLow, 1, 1) == "1",
                "motionThreshold": hexSubstring(binaryLow, 0, 1) == "1",
                "axisData": hexSubstring(binaryHigh, 7, 1) == "1",
                "temperature": hexSubstring(binaryHigh, 6, 1) == "1",
                "rangingData": hexSubstring(binaryHigh, 5, 1) == "1",
                "battery": hexSubstring(binaryHigh, 4, 1) == "1",
                "txPower": hexSubstring(binaryHigh, 3, 1) == "1",
                "content": decimalInt(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPButtonContent)
        case "04dd":
            // 读取NanoBeacon上报内容
            let binary = MKSwiftBleSDKAdopter.binaryByhex(content)
            let resultDic: [String: Any] = [
                "mfgID": hexSubstring(binary, 7, 1) == "1",
                "advType": hexSubstring(binary, 6, 1) == "1",
                "voltage": hexSubstring(binary, 5, 1) == "1",
                "temperature": hexSubstring(binary, 4, 1) == "1",
                "secCnt": hexSubstring(binary, 3, 1) == "1",
                "triggerStatus": hexSubstring(binary, 2, 1) == "1",
            ]
            return dataParserGetDataSuccess(resultDic, .readNanoBeaconContent)
        case "04ef":
            // 读取Other Type 数据块上报内容
            let list = MKAKSwiftSDKDataAdopter.parseOtherBlockOptionList(content)
            return dataParserGetDataSuccess(["optionList": list], .readOtherBlockOptions)
        case "04f8":
            // 读取Other过滤条件开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readFilterByOtherStatus)
        case "04f9":
            // 读取Other过滤条件的逻辑关系
            let relationship = MKAKSwiftSDKDataAdopter.parseOtherRelationship(content)
            return dataParserGetDataSuccess(["relationship": relationship], .readFilterByOtherRelationship)
        case "04fa":
            // 读取Other的过滤条件列表
            let conditionList = MKAKSwiftSDKDataAdopter.parseOtherFilterConditionList(content)
            return dataParserGetDataSuccess(["conditionList": conditionList], .readFilterByOtherConditions)
        case "0500":
            // 读取LoRaWAN网络状态
            return dataParserGetDataSuccess(["status": decimalString(content)], .readLorawanNetworkStatus)
        case "0501":
            // 读取LoRaWAN频段
            return dataParserGetDataSuccess(["region": decimalString(content)], .readLorawanRegion)
        case "0502":
            // 读取LoRaWAN入网类型
            return dataParserGetDataSuccess(["modem": decimalString(content)], .readLorawanModem)
        case "0503":
            // 读取LoRaWAN DEVEUI
            return dataParserGetDataSuccess(["devEUI": content], .readLorawanDEVEUI)
        case "0504":
            // 读取LoRaWAN APPEUI
            return dataParserGetDataSuccess(["appEUI": content], .readLorawanAPPEUI)
        case "0505":
            // 读取LoRaWAN APPKEY
            return dataParserGetDataSuccess(["appKey": content], .readLorawanAPPKEY)
        case "0506":
            // 读取LoRaWAN DEVADDR
            return dataParserGetDataSuccess(["devAddr": content], .readLorawanDEVADDR)
        case "0507":
            // 读取LoRaWAN APPSKEY
            return dataParserGetDataSuccess(["appSkey": content], .readLorawanAPPSKEY)
        case "0508":
            // 读取LoRaWAN nwkSkey
            return dataParserGetDataSuccess(["nwkSkey": content], .readLorawanNWKSKEY)
        case "050a":
            // 读取ADR_ACK_LIMIT
            return dataParserGetDataSuccess(["value": decimalString(content)], .readLorawanADRACKLimit)
        case "050b":
            // 读取ADR_ACK_DELAY
            return dataParserGetDataSuccess(["value": decimalString(content)], .readLorawanADRACKDelay)
        case "0520":
            // 读取LoRaWAN CH
            let resultDic: [String: Any] = [
                "CHL": decimalString(content, 0, 2),
                "CHH": decimalString(content, 2, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanCH)
        case "0521":
            // 读取LoRaWAN DR
            return dataParserGetDataSuccess(["DR": decimalString(content)], .readLorawanDR)
        case "0522":
            // 读取LoRaWAN 数据发送策略
            let resultDic: [String: Any] = [
                "isOn": hexSubstring(content, 0, 2) == "01",
                "transmissions": decimalString(content, 2, 2),
                "DRL": decimalString(content, 4, 2),
                "DRH": decimalString(content, 6, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanUplinkStrategy)
        case "0523":
            // 读取LoRaWAN duty cycle
            return dataParserGetDataSuccess(["isOn": content == "01"], .readLorawanDutyCycleStatus)
        case "0540":
            // 读取LoRaWAN devtime指令同步间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readLorawanDevTimeSyncInterval)
        case "0541":
            // 读取LoRaWAN LinkCheckReq指令间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readLorawanNetworkCheckInterval)
        case "0551":
            // 读取心跳数据包上行配置
            return dataParserGetDataSuccess(payloadData(content), .readHeartbeatPayloadData)
        case "0552":
            // 读取低电信息包上行配置
            return dataParserGetDataSuccess(payloadData(content), .readLowPowerPayloadData)
        case "0554":
            // 读取事件信息包上行配置
            return dataParserGetDataSuccess(payloadData(content), .readEventPayloadData)
        case "0555":
            // 读取定位包上行配置
            return dataParserGetDataSuccess(payloadData(content), .readPositioningPayloadData)
        case "0557":
            // 读取震动检测包上行配置
            return dataParserGetDataSuccess(payloadData(content), .readShockPayloadData)
        case "0558":
            // 读取闲置检测包上行配置
            return dataParserGetDataSuccess(payloadData(content), .readManDownDetectionPayloadData)
        case "0600":
            // 读取下行请求定位策略
            return dataParserGetDataSuccess(["strategy": decimalString(content)], .readDownlinkPositioningStrategy)
        case "0610":
            // 读取震动检测开关状态
            return dataParserGetDataSuccess(["isOn": content == "01"], .readShockDetectionStatus)
        case "0611":
            // 读取震动检测阈值
            return dataParserGetDataSuccess(["threshold": decimalString(content)], .readShockThresholds)
        case "0612":
            // 读取震动上发间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readShockDetectionReportInterval)
        case "0613":
            // 读取震动次数判断间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readShockTimeout)
        case "0620":
            // 读取闲置功能使能
            return dataParserGetDataSuccess(["isOn": content == "01"], .readManDownDetection)
        case "0621":
            // 读取闲置超时时间
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readIdleDetectionTimeout)
        case "0820":
            // 读取蓝牙定位机制
            return dataParserGetDataSuccess(["priority": decimalString(content)], .readBluetoothFixMechanism)
        case "0821":
            // 读取蓝牙定位超时时间
            return dataParserGetDataSuccess(["timeout": decimalString(content)], .readBlePositioningTimeout)
        case "0822":
            // 读取蓝牙定位MAC数量
            return dataParserGetDataSuccess(["number": decimalString(content)], .readBlePositioningNumberOfMac)
        case "0823":
            // 读取蓝牙beacon电压上报开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readBeaconVoltageReportInBleFix)
        default:
            return [:]
        }
    }

    /// 解析不分包的配置数据
    ///
    /// 注：OC 中 `cmd == "01"` 分支为空、operationID 保持 default，
    /// 与 default 分支一样不会产生有效数据，此处统一返回 `[:]`。
    private static func parseCustomConfigData(_ content: String, cmd: String) -> [String: Any] {
        let success = (content == "01")
        switch cmd {
        case "0000":
            // 关机
            return dataParserGetDataSuccess(["success": success], .powerOff)
        case "0001":
            // 配置LoRaWAN 入网
            return dataParserGetDataSuccess(["success": success], .restartDevice)
        case "0002":
            // 恢复出厂设置
            return dataParserGetDataSuccess(["success": success], .factoryReset)
        case "0020":
            // 配置时间戳
            return dataParserGetDataSuccess(["success": success], .configDeviceTime)
        case "0021":
            // 配置时区
            return dataParserGetDataSuccess(["success": success], .configTimeZone)
        case "0022":
            // 配置设备心跳间隔
            return dataParserGetDataSuccess(["success": success], .configHeartbeatInterval)
        case "0023":
            // 配置指示灯开关状态
            return dataParserGetDataSuccess(["success": success], .configIndicatorSettings)
        case "0024":
            // 配置配置磁铁开机方式选择
            return dataParserGetDataSuccess(["success": success], .configMagnetTurnOnMethod)
        case "0025":
            // 配置霍尔关机功能
            return dataParserGetDataSuccess(["success": success], .configHallPowerOffStatus)
        case "0026":
            // 配置关机信息上报状态
            return dataParserGetDataSuccess(["success": success], .configShutdownPayloadStatus)
        case "0028":
            // 配置三轴唤醒条件
            return dataParserGetDataSuccess(["success": success], .configThreeAxisWakeupConditions)
        case "0029":
            // 配置运动检测判断
            return dataParserGetDataSuccess(["success": success], .configThreeAxisMotionParameters)
        case "002b":
            // 配置三轴传感器总开关
            return dataParserGetDataSuccess(["success": success], .configThreeAxisSensorStatus)
        case "0100":
            // 清除电池电量数据
            return dataParserGetDataSuccess(["success": success], .batteryReset)
        case "0106":
            // 配置低电触发心跳开关状态
            return dataParserGetDataSuccess(["success": success], .configLowPowerPayloadStatus)
        case "0107":
            // 配置低电状态下低电信息包上报间隔
            return dataParserGetDataSuccess(["success": success], .configLowPowerPayloadInterval)
        case "010a":
            // 配置LoRa低电判断条件:低电电压值
            return dataParserGetDataSuccess(["success": success], .configLowPowerLoRaVoltageThreshold)
        case "010b":
            // 配置LoRa低电判断条件:最小采样间隔
            return dataParserGetDataSuccess(["success": success], .configLowPowerLoRaMinSampleInterval)
        case "010c":
            // 配置LoRa低电判断条件:连续采样次数
            return dataParserGetDataSuccess(["success": success], .configLowPowerLoRaSampleTimes)
        case "0200":
            // 配置是否需要连接密码
            return dataParserGetDataSuccess(["success": success], .configNeedPassword)
        case "0201":
            // 配置连接密码
            return dataParserGetDataSuccess(["success": success], .configPassword)
        case "0202":
            // 配置蓝牙广播超时时间
            return dataParserGetDataSuccess(["success": success], .configBroadcastTimeout)
        case "0203":
            // 配置Beacon模式开关
            return dataParserGetDataSuccess(["success": success], .configBeaconStatus)
        case "0204":
            // 配置广播间隔
            return dataParserGetDataSuccess(["success": success], .configAdvInterval)
        case "0205":
            // 配置蓝牙TX Power
            return dataParserGetDataSuccess(["success": success], .configTxPower)
        case "0206":
            // 配置蓝牙广播名称
            return dataParserGetDataSuccess(["success": success], .configDeviceName)
        case "0300":
            // 配置工作模式
            return dataParserGetDataSuccess(["success": success], .configWorkMode)
        case "0310":
            // 配置待机模式定位策略
            return dataParserGetDataSuccess(["success": success], .configStandbyModePositioningStrategy)
        case "0320":
            // 设置定期模式定位策略
            return dataParserGetDataSuccess(["success": success], .configPeriodicModePositioningStrategy)
        case "0321":
            // 设置定期模式上报间隔
            return dataParserGetDataSuccess(["success": success], .configPeriodicModeReportInterval)
        case "0330":
            // 设置定时模式定位策略
            return dataParserGetDataSuccess(["success": success], .configTimingModePositioningStrategy)
        case "0331":
            // 设置定时模式时间点
            return dataParserGetDataSuccess(["success": success], .configTimingModeReportingTimePoint)
        case "0340":
            // 配置运动模式-运动开始事件信息开关
            return dataParserGetDataSuccess(["success": success], .configMotionModeEventsNotifyEventOnStart)
        case "0341":
            // 配置运动模式-运动开始定位开关
            return dataParserGetDataSuccess(["success": success], .configMotionModeEventsFixOnStart)
        case "0342":
            // 设置运动开始定位策略
            return dataParserGetDataSuccess(["success": success], .configMotionModePosStrategyOnStart)
        case "0343":
            // 设置运动开始定位上报次数
            return dataParserGetDataSuccess(["success": success], .configMotionModeNumberOfFixOnStart)
        case "0350":
            // 配置运动模式-运动中事件信息开关
            return dataParserGetDataSuccess(["success": success], .configMotionModeEventsNotifyEventInTrip)
        case "0351":
            // 配置运动模式-运动中定位开关
            return dataParserGetDataSuccess(["success": success], .configMotionModeEventsFixInTrip)
        case "0352":
            // 设置运动中定位策略
            return dataParserGetDataSuccess(["success": success], .configMotionModePosStrategyInTrip)
        case "0353":
            // 设置运动中定位间隔
            return dataParserGetDataSuccess(["success": success], .configMotionModeReportIntervalInTrip)
        case "0360":
            // 配置运动模式-运动结束事件信息开关
            return dataParserGetDataSuccess(["success": success], .configMotionModeEventsNotifyEventOnEnd)
        case "0361":
            // 配置运动模式-运动结束定位开关
            return dataParserGetDataSuccess(["success": success], .configMotionModeEventsFixOnEnd)
        case "0362":
            // 设置运动结束定位策略
            return dataParserGetDataSuccess(["success": success], .configMotionModePosStrategyOnEnd)
        case "0363":
            // 设置运动结束定位间隔
            return dataParserGetDataSuccess(["success": success], .configMotionModeReportIntervalOnEnd)
        case "0364":
            // 设置运动结束定位次数
            return dataParserGetDataSuccess(["success": success], .configMotionModeNumberOfFixOnEnd)
        case "0365":
            // 设置运动结束判断时间
            return dataParserGetDataSuccess(["success": success], .configMotionModeTripEndTimeout)
        case "0370":
            // 配置运动模式-静止定位开关
            return dataParserGetDataSuccess(["success": success], .configMotionModeEventsFixOnStationaryState)
        case "0371":
            // 配置运动静止状态定位策略
            return dataParserGetDataSuccess(["success": success], .configPosStrategyOnStationary)
        case "0372":
            // 配置运动禁止状态上报间隔
            return dataParserGetDataSuccess(["success": success], .configReportIntervalOnStationary)
        case "0380":
            // 配置定时+定期模式-定位策略
            return dataParserGetDataSuccess(["success": success], .configTimeSegmentedModeStrategy)
        case "0381":
            // 定时+定期模式-定时时间段
            return dataParserGetDataSuccess(["success": success], .configTimeSegmentedModeTimePeriodSetting)
        case "0400":
            // 配置扫描PHY过滤
            return dataParserGetDataSuccess(["success": success], .configScanningPHYType)
        case "0401":
            // 配置rssi过滤规则
            return dataParserGetDataSuccess(["success": success], .configRssiFilterValue)
        case "0402":
            // 配置广播内容过滤逻辑
            return dataParserGetDataSuccess(["success": success], .configFilterRelationship)
        case "0410":
            // 配置精准过滤MAC开关
            return dataParserGetDataSuccess(["success": success], .configFilterByMacPreciseMatch)
        case "0411":
            // 配置反向过滤MAC开关
            return dataParserGetDataSuccess(["success": success], .configFilterByMacReverseFilter)
        case "0412":
            // 配置MAC过滤规则
            return dataParserGetDataSuccess(["success": success], .configFilterMACAddressList)
        case "0418":
            // 配置精准过滤Adv Name开关
            return dataParserGetDataSuccess(["success": success], .configFilterByAdvNamePreciseMatch)
        case "0419":
            // 配置反向过滤Adv Name开关
            return dataParserGetDataSuccess(["success": success], .configFilterByAdvNameReverseFilter)
        case "0420":
            // 配置iBeacon类型过滤开关
            return dataParserGetDataSuccess(["success": success], .configFilterByBeaconStatus)
        case "0421":
            // 配置iBeacon类型过滤Major范围
            return dataParserGetDataSuccess(["success": success], .configFilterByBeaconMajor)
        case "0422":
            // 配置iBeacon类型过滤Minor范围
            return dataParserGetDataSuccess(["success": success], .configFilterByBeaconMinor)
        case "0423":
            // 配置iBeacon类型过滤UUID
            return dataParserGetDataSuccess(["success": success], .configFilterByBeaconUUID)
        case "0428":
            // 配置UID类型过滤开关
            return dataParserGetDataSuccess(["success": success], .configFilterByUIDStatus)
        case "0429":
            // 配置UID类型过滤Namespace ID.
            return dataParserGetDataSuccess(["success": success], .configFilterByUIDNamespaceID)
        case "042a":
            // 配置UID类型过滤Instace ID.
            return dataParserGetDataSuccess(["success": success], .configFilterByUIDInstanceID)
        case "0430":
            // 配置URL类型过滤开关
            return dataParserGetDataSuccess(["success": success], .configFilterByURLStatus)
        case "0431":
            // 配置URL类型过滤的内容
            return dataParserGetDataSuccess(["success": success], .configFilterByURLContent)
        case "0438":
            // 配置TLM类型开关
            return dataParserGetDataSuccess(["success": success], .configFilterByTLMStatus)
        case "0439":
            // 配置TLM过滤数据类型
            return dataParserGetDataSuccess(["success": success], .configFilterByTLMVersion)
        case "0440":
            // 配置BXP-iBeacon类型过滤开关
            return dataParserGetDataSuccess(["success": success], .configFilterByBXPBeaconStatus)
        case "0441":
            // 配置BXP-iBeacon类型过滤Major范围
            return dataParserGetDataSuccess(["success": success], .configFilterByBXPBeaconMajor)
        case "0442":
            // 配置BXP-iBeacon类型过滤Minor范围
            return dataParserGetDataSuccess(["success": success], .configFilterByBXPBeaconMinor)
        case "0443":
            // 配置BXP-iBeacon类型过滤UUID
            return dataParserGetDataSuccess(["success": success], .configFilterByBXPBeaconUUID)
        case "0450":
            // 配置BeaconX Pro-ACC设备过滤开关
            return dataParserGetDataSuccess(["success": success], .configBXPAccFilterStatus)
        case "0458":
            // 配置BeaconX Pro-TH设备过滤开关
            return dataParserGetDataSuccess(["success": success], .configBXPTHFilterStatus)
        case "0460":
            // 配置BXP-DeviceInfo过滤开关
            return dataParserGetDataSuccess(["success": success], .configFilterByBXPDeviceInfoStatus)
        case "0468":
            // 配置BXP-Button过滤开关
            return dataParserGetDataSuccess(["success": success], .configFilterByBXPButtonStatus)
        case "0469":
            // 配置BXP-Button类型过滤内容
            return dataParserGetDataSuccess(["success": success], .configFilterByBXPButtonAlarmStatus)
        case "0470":
            // 配置BXP-T&S TagID类型过滤开关
            return dataParserGetDataSuccess(["success": success], .configFilterByBXPTagIDStatus)
        case "0471":
            // 配置BXP-T&S TagID类型精准过滤Tag-ID开关
            return dataParserGetDataSuccess(["success": success], .configPreciseMatchTagIDStatus)
        case "0472":
            // 配置BXP-T&S TagID类型反向过滤Tag-ID开关
            return dataParserGetDataSuccess(["success": success], .configReverseFilterTagIDStatus)
        case "0473":
            // 配置BXP-T&S TagID过滤规则
            return dataParserGetDataSuccess(["success": success], .configFilterBXPTagIDList)
        case "0478":
            // 配置BXP-TOF设备过滤开关
            return dataParserGetDataSuccess(["success": success], .configFilterByTofStatus)
        case "0479":
            // 配置BXP-TOF设备过滤开关
            return dataParserGetDataSuccess(["success": success], .configFilterBXPTofList)
        case "0480":
            // 配置PIR设备过滤开关
            return dataParserGetDataSuccess(["success": success], .configFilterByPirStatus)
        case "0481":
            // 配置PIR设备过滤sensor_detection_status
            return dataParserGetDataSuccess(["success": success], .configFilterByPirDetectionStatus)
        case "0482":
            // 配置PIR设备过滤sensor_sensitivity
            return dataParserGetDataSuccess(["success": success], .configFilterByPirSensorSensitivity)
        case "0483":
            // 配置PIR设备过滤door_status
            return dataParserGetDataSuccess(["success": success], .configFilterByPirDoorStatus)
        case "0484":
            // 配置PIR设备过滤delay_response_status
            return dataParserGetDataSuccess(["success": success], .configFilterByPirDelayResponseStatus)
        case "0485":
            // 配置PIR设备Major过滤范围
            return dataParserGetDataSuccess(["success": success], .configFilterByPirMajor)
        case "0486":
            // 配置PIR设备Minor过滤范围
            return dataParserGetDataSuccess(["success": success], .configFilterByPirMinor)
        case "0490":
            // 配置NanoBeaconInfo类型过滤开关
            return dataParserGetDataSuccess(["success": success], .configFilterByNanoBeaconStatus)
        case "0491":
            // 配置NanoBeaconInfo类型过滤ADV TYPE
            return dataParserGetDataSuccess(["success": success], .configFilterByNanoBeaconAdvType)
        case "0492":
            // 配置NanoBeaconInfo类型过滤Trigger Status
            return dataParserGetDataSuccess(["success": success], .configFilterByNanoBeaconTriggerStatus)
        case "04d0":
            // 配置iBeacon上报内容
            return dataParserGetDataSuccess(["success": success], .configBeaconContent)
        case "04d1":
            // 配置UID上报内容
            return dataParserGetDataSuccess(["success": success], .configUIDContent)
        case "04d2":
            // 配置URL上报内容
            return dataParserGetDataSuccess(["success": success], .configURLContent)
        case "04d3":
            // 配置TLM上报内容
            return dataParserGetDataSuccess(["success": success], .configTLMContent)
        case "04d4":
            // 配置BXP-ACC上报内容
            return dataParserGetDataSuccess(["success": success], .configBXPACCContent)
        case "04d5":
            // 配置BXP-TH上报内容
            return dataParserGetDataSuccess(["success": success], .configBXPTHContent)
        case "04d6":
            // 配置BXP-Device Info上报内容
            return dataParserGetDataSuccess(["success": success], .configBXPDeviceInfoContent)
        case "04d7":
            // 配置BXP-T&S上报内容
            return dataParserGetDataSuccess(["success": success], .configBXPTagContent)
        case "04d9":
            // 配置BXP-Tof上报内容
            return dataParserGetDataSuccess(["success": success], .configBXPTofContent)
        case "04da":
            // 配置BXP-Pir上报内容
            return dataParserGetDataSuccess(["success": success], .configBXPPirContent)
        case "04db":
            // 配置BXP-iBeacon上报内容
            return dataParserGetDataSuccess(["success": success], .configBXPBeaconContent)
        case "04dc":
            // 配置BXP-Button上报内容
            return dataParserGetDataSuccess(["success": success], .configBXPButtonContent)
        case "04dd":
            // 配置NanoBeacon
            return dataParserGetDataSuccess(["success": success], .configNanoBeaconContent)
        case "04ef":
            // 配置Other Block Data
            return dataParserGetDataSuccess(["success": success], .configOtherBlockOptions)
        case "04f8":
            // 配置Other过滤关系开关
            return dataParserGetDataSuccess(["success": success], .configFilterByOtherStatus)
        case "04f9":
            // 配置Other过滤条件逻辑关系
            return dataParserGetDataSuccess(["success": success], .configFilterByOtherRelationship)
        case "04fa":
            // 配置Other过滤条件列表
            return dataParserGetDataSuccess(["success": success], .configFilterByOtherConditions)
        case "0501":
            // 配置LoRaWAN频段
            return dataParserGetDataSuccess(["success": success], .configRegion)
        case "0502":
            // 配置LoRaWAN入网类型
            return dataParserGetDataSuccess(["success": success], .configModem)
        case "0503":
            // 配置LoRaWAN DEVEUI
            return dataParserGetDataSuccess(["success": success], .configDEVEUI)
        case "0504":
            // 配置LoRaWAN APPEUI
            return dataParserGetDataSuccess(["success": success], .configAPPEUI)
        case "0505":
            // 配置LoRaWAN APPKEY
            return dataParserGetDataSuccess(["success": success], .configAPPKEY)
        case "0506":
            // 配置LoRaWAN DEVADDR
            return dataParserGetDataSuccess(["success": success], .configDEVADDR)
        case "0507":
            // 配置LoRaWAN APPSKEY
            return dataParserGetDataSuccess(["success": success], .configAPPSKEY)
        case "0508":
            // 配置LoRaWAN nwkSkey
            return dataParserGetDataSuccess(["success": success], .configNWKSKEY)
        case "050a":
            // 配置ADR_ACK_LIMIT
            return dataParserGetDataSuccess(["success": success], .configLorawanADRACKLimit)
        case "050b":
            // 配置ADR_ACK_DELAY
            return dataParserGetDataSuccess(["success": success], .configLorawanADRACKDelay)
        case "0520":
            // 配置LoRaWAN CH
            return dataParserGetDataSuccess(["success": success], .configCHValue)
        case "0521":
            // 配置LoRaWAN DR
            return dataParserGetDataSuccess(["success": success], .configDRValue)
        case "0522":
            // 配置LoRaWAN 数据发送策略
            return dataParserGetDataSuccess(["success": success], .configUplinkStrategy)
        case "0523":
            // 配置LoRaWAN duty cycle
            return dataParserGetDataSuccess(["success": success], .configDutyCycleStatus)
        case "0540":
            // 配置LoRaWAN devtime指令同步间隔
            return dataParserGetDataSuccess(["success": success], .configTimeSyncInterval)
        case "0541":
            // 配置LoRaWAN LinkCheckReq指令间隔
            return dataParserGetDataSuccess(["success": success], .configNetworkCheckInterval)
        case "0551":
            // 配置心跳包上行配置
            return dataParserGetDataSuccess(["success": success], .configHeartbeatPayload)
        case "0552":
            // 配置低电信息包上行配置
            return dataParserGetDataSuccess(["success": success], .configLowPowerPayload)
        case "0554":
            // 配置事件信息包上行配置
            return dataParserGetDataSuccess(["success": success], .configEventPayloadWithMessageType)
        case "0555":
            // 配置定位包上行配置
            return dataParserGetDataSuccess(["success": success], .configPositioningPayload)
        case "0557":
            // 配置震动检测包上行配置
            return dataParserGetDataSuccess(["success": success], .configShockPayload)
        case "0558":
            // 配置闲置检测包上行配置
            return dataParserGetDataSuccess(["success": success], .configManDownDetectionPayload)
        case "0600":
            // 配置下行请求定位策略
            return dataParserGetDataSuccess(["success": success], .configDownlinkPositioningStrategyy)
        case "0610":
            // 配置震动检测使能
            return dataParserGetDataSuccess(["success": success], .configShockDetectionStatus)
        case "0611":
            // 配置震动检测阈值
            return dataParserGetDataSuccess(["success": success], .configShockThresholds)
        case "0612":
            // 配置震动上发间隔
            return dataParserGetDataSuccess(["success": success], .configShockDetectionReportInterval)
        case "0613":
            // 配置震动次数判断间隔
            return dataParserGetDataSuccess(["success": success], .configShockTimeout)
        case "0620":
            // 配置闲置功能使能
            return dataParserGetDataSuccess(["success": success], .configManDownDetectionStatus)
        case "0621":
            // 配置闲置超时时间
            return dataParserGetDataSuccess(["success": success], .configIdleDetectionTimeout)
        case "0622":
            // 闲置状态清除
            return dataParserGetDataSuccess(["success": success], .configIdleStutasReset)
        case "0820":
            // 配置蓝牙定位机制
            return dataParserGetDataSuccess(["success": success], .configBluetoothFixMechanism)
        case "0821":
            // 配置蓝牙定位超时时间
            return dataParserGetDataSuccess(["success": success], .configBlePositioningTimeout)
        case "0822":
            // 配置蓝牙定位mac数量
            return dataParserGetDataSuccess(["success": success], .configBlePositioningNumberOfMac)
        case "0823":
            // 配置蓝牙beacon电压上报开关
            return dataParserGetDataSuccess(["success": success], .configBeaconVoltageReportInBleFixStatus)
        default:
            return [:]
        }
    }

    // MARK: - 公共解析片段

    /// 电池信息（对应 OC `0101` / `0102` / `0103` 的解析字段）
    private static func batteryInformation(_ content: String) -> [String: Any] {
        [
            "workTimes": decimalString(content, 0, 8),
            "advCount": decimalString(content, 8, 8),
            "axisSleepTime": decimalString(content, 16, 8),
            "axisWakeupTimes": decimalString(content, 24, 8),
            "blePositionTimes": decimalString(content, 32, 8),
            "indicatorTime": decimalString(content, 40, 8),
            "motionStaticUploadReportTime": decimalString(content, 48, 8),
            "motionMoveUploadReportTime": decimalString(content, 56, 8),
            "loraSendCount": decimalString(content, 64, 8),
            "loraPowerConsumption": decimalString(content, 72, 8),
            "batteryPower": decimalString(content, 80, 8),
        ]
    }

    /// 各类信息包上行配置（类型 + 重传次数）
    private static func payloadData(_ content: String) -> [String: Any] {
        [
            "type": decimalString(content, 0, 2),
            "retransmissionTimes": decimalString(content, 2, 2),
        ]
    }

    /// Major / Minor 过滤范围
    private static func minMaxValues(_ content: String) -> [String: Any] {
        [
            "maxValue": decimalString(content, 4, 4),
            "minValue": decimalString(content, 0, 4),
        ]
    }

    // MARK: - Private method

    /// 取十六进制字符串指定位置的子串（对应 OC `substringWithRange:`），越界返回空字符串
    private static func hexSubstring(_ content: String, _ location: Int, _ length: Int) -> String {
        guard location >= 0, length >= 0, location + length <= content.count else {
            return ""
        }
        let start = content.index(content.startIndex, offsetBy: location)
        let end = content.index(start, offsetBy: length)
        return String(content[start..<end])
    }

    /// 整个十六进制字符串转十进制字符串（对应 OC `getDecimalStringWithHex:range:`）
    private static func decimalString(_ content: String) -> String {
        MKSwiftBleSDKAdopter.getDecimalStringWithHex(content,
                                                     range: NSRange(location: 0, length: content.count))
    }

    /// 指定范围的十六进制字符串转十进制字符串
    private static func decimalString(_ content: String, _ location: Int, _ length: Int) -> String {
        MKSwiftBleSDKAdopter.getDecimalStringWithHex(content,
                                                     range: NSRange(location: location, length: length))
    }

    /// 整个十六进制字符串转十进制（对应 OC `getDecimalWithHex:range:`）
    private static func decimalInt(_ content: String) -> Int {
        MKSwiftBleSDKAdopter.getDecimalWithHex(content, range: NSRange(location: 0, length: content.count))
    }

    /// Data 转 UTF8 字符串（对应 OC `initWithData:encoding:`）
    private static func utf8String(_ data: Data, offset: Int = 0) -> String {
        guard offset >= 0, offset <= data.count else {
            return ""
        }
        let subData = data.subdata(in: offset..<data.count)
        guard let string = String(data: subData, encoding: .utf8), !string.isEmpty else {
            return ""
        }
        return string
    }

    /// 组装最终返回结果（对应 OC `dataParserGetDataSuccess:operationID:`）
    private static func dataParserGetDataSuccess(_ returnData: [String: Any],
                                                 _ operationID: MKAKSwiftTaskOperationID) -> [String: Any] {
        if returnData.isEmpty {
            return [:]
        }
        return [
            "returnData": returnData,
            "operationID": operationID.rawValue,
        ]
    }
}
