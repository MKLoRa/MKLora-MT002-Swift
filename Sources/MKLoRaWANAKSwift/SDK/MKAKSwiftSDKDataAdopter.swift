//
//  MKAKSwiftSDKDataAdopter.swift
//  MKLoRaWANAKSwiftSDK
//
//  Created by aa on 2026/12/18.
//

import Foundation

import MKSwiftBleModule

/// 数据转换工具（对应 OC `MKAKSDKDataAdopter`）
public enum MKAKSwiftSDKDataAdopter {

    // MARK: - 枚举转换

    /// LoRaWAN 频段对应的指令值
    public static func lorawanRegionString(_ region: MKAKSwiftLoRaWANRegion) -> String {
        switch region {
        case .as923:
            return "00"
        case .au915:
            return "01"
        case .cn470:
            return "02"
        case .cn779:
            return "03"
        case .eu433:
            return "04"
        case .eu868:
            return "05"
        case .kr920:
            return "06"
        case .in865:
            return "07"
        case .us915:
            return "08"
        case .ru864:
            return "09"
        case .as923_1:
            return "0a"
        case .as923_2:
            return "0b"
        case .as923_3:
            return "0c"
        case .as923_4:
            return "0d"
        }
    }

    /// 蓝牙发射功率对应的指令值
    public static func fetchTxPower(_ txPower: MKAKSwiftTxPower) -> String {
        switch txPower {
        case .eight8dBm:
            return "08"
        case .seven7dBm:
            return "07"
        case .six6dBm:
            return "06"
        case .five5dBm:
            return "05"
        case .four4dBm:
            return "04"
        case .three3dBm:
            return "03"
        case .two2dBm:
            return "02"
        case .one1dBm:
            return "01"
        case .zero0dBm:
            return "00"
        case .neg1dBm:
            return "ff"
        case .neg2dBm:
            return "fe"
        case .neg3dBm:
            return "fd"
        case .neg4dBm:
            return "fc"
        case .neg5dBm:
            return "fb"
        case .neg6dBm:
            return "fa"
        case .neg7dBm:
            return "f9"
        case .neg8dBm:
            return "f8"
        case .neg9dBm:
            return "f7"
        case .neg10dBm:
            return "f6"
        case .neg12dBm:
            return "f4"
        case .neg14dBm:
            return "f2"
        case .neg16dBm:
            return "f0"
        case .neg18dBm:
            return "ee"
        case .neg20dBm:
            return "ec"
        case .neg22dBm:
            return "ea"
        case .neg28dBm:
            return "e4"
        case .neg40dBm:
            return "d8"
        case .neg46dBm:
            return "d2"
        }
    }

    /// 蓝牙发射功率指令值对应的文案
    public static func fetchTxPowerValueString(_ content: String) -> String {
        switch content {
        case "08":
            return "8dBm"
        case "07":
            return "7dBm"
        case "06":
            return "6dBm"
        case "05":
            return "5dBm"
        case "04":
            return "4dBm"
        case "03":
            return "3dBm"
        case "02":
            return "2dBm"
        case "01":
            return "1dBm"
        case "00":
            return "0dBm"
        case "ff":
            return "-1dBm"
        case "fe":
            return "-2dBm"
        case "fd":
            return "-3dBm"
        case "fc":
            return "-4dBm"
        case "fb":
            return "-5dBm"
        case "fa":
            return "-6dBm"
        case "f9":
            return "-7dBm"
        case "f8":
            return "-8dBm"
        case "f7":
            return "-9dBm"
        case "f6":
            return "-10dBm"
        case "f4":
            return "-12dBm"
        case "f2":
            return "-14dBm"
        case "f0":
            return "-16dBm"
        case "ee":
            return "-18dBm"
        case "ec":
            return "-20dBm"
        case "ea":
            return "-22dBm"
        case "e4":
            return "-28dBm"
        case "d8":
            return "-40dBm"
        case "d2":
            return "-46dBm"
        default:
            return "0dBm"
        }
    }

    /// 数据格式对应的指令值
    public static func fetchDataFormatString(_ dataType: MKAKSwiftDataFormat) -> String {
        switch dataType {
        case .das:
            return "00"
        case .customer:
            return "01"
        }
    }

    /// 扫描 PHY 对应的指令值
    public static func fetchPHYTypeString(_ mode: MKAKSwiftPHYMode) -> String {
        switch mode {
        case .ble4:
            return "00"
        case .ble5:
            return "01"
        case .ble4AndBle5:
            return "02"
        case .codedBle5:
            return "03"
        }
    }

    /// 设备工作模式对应的指令值
    public static func fetchDeviceModeValue(_ deviceMode: MKAKSwiftDeviceMode) -> String {
        switch deviceMode {
        case .standbyMode:
            return "00"
        case .periodicMode:
            return "01"
        case .timingMode:
            return "02"
        case .motionMode:
            return "03"
        case .timeSegmentedMode:
            return "04"
        }
    }

    /// 定位策略对应的指令值
    public static func fetchPositioningStrategyCommand(_ strategy: MKAKSwiftPositioningStrategy) -> String {
        switch strategy {
        case .ble:
            return "00"
        case .loRaTDOA:
            return "01"
        }
    }

    /// Other 过滤逻辑关系对应的指令值
    public static func parseOtherRelationshipToCmd(_ relationship: MKAKSwiftFilterByOther) -> String {
        switch relationship {
        case .a:
            return "00"
        case .ab:
            return "01"
        case .aOrB:
            return "02"
        case .abc:
            return "03"
        case .abOrC:
            return "04"
        case .aOrBOrC:
            return "05"
        }
    }

    /// LR 定位系统对应的指令值
    public static func fetchLRPositioningSystemString(_ system: MKAKSwiftPositioningSystem) -> String {
        switch system {
        case .gps:
            return "00"
        case .beidou:
            return "01"
        case .gpsAndBeidou:
            return "02"
        }
    }

    /// 蓝牙定位机制对应的指令值
    public static func fetchBluetoothFixMechanismString(_ priority: MKAKSwiftBluetoothFixMechanism) -> String {
        switch priority {
        case .timePriority:
            return "00"
        case .rssiPriority:
            return "01"
        }
    }

    // MARK: - 过滤规则解析

    /// 过滤的 MAC/TagID/MFG code 列表
    public static func parseFilterMacList(_ content: String) -> [String] {
        if content.isEmpty || content.count < 4 {
            return []
        }
        var index = 0
        var dataList: [String] = []
        var i = 0
        while i < content.count {
            if index >= content.count {
                break
            }
            let subLen = MKSwiftBleSDKAdopter.getDecimalWithHex(content,
                                                               range: NSRange(location: index, length: 2))
            index += 2
            if content.count < (index + subLen * 2) {
                break
            }
            let subContent = substring(content, index, subLen * 2)
            index += subLen * 2
            dataList.append(subContent)
            i += 1
        }
        return dataList
    }

    /// 过滤的 Adv Name 列表
    public static func parseFilterAdvNameList(_ contentList: [Data]) -> [String] {
        if contentList.isEmpty {
            return []
        }
        var contentData = Data()
        for tempData in contentList {
            contentData.append(tempData)
        }
        if contentData.isEmpty {
            return []
        }
        var index = 0
        var advNameList: [String] = []
        var i = 0
        while i < contentData.count {
            if index >= contentData.count {
                break
            }
            let lenData = contentData.subdata(in: index..<(index + 1))
            let lenString = MKSwiftBleSDKAdopter.hexStringFromData(lenData)
            let subLen = MKSwiftBleSDKAdopter.getDecimalWithHex(lenString,
                                                               range: NSRange(location: 0, length: lenString.count))
            if index + 1 + subLen > contentData.count {
                break
            }
            let subData = contentData.subdata(in: (index + 1)..<(index + 1 + subLen))
            if let advName = String(data: subData, encoding: .utf8) {
                advNameList.append(advName)
            }
            index += (subLen + 1)
            i += 1
        }
        return advNameList
    }

    /// 过滤的 url
    public static func parseFilterUrlContent(_ contentList: [Data]) -> String {
        if contentList.isEmpty {
            return ""
        }
        var contentData = Data()
        for tempData in contentList {
            contentData.append(tempData)
        }
        if contentData.isEmpty {
            return ""
        }
        guard let url = String(data: contentData, encoding: .utf8), !url.isEmpty else {
            return ""
        }
        return url
    }

    /// 将协议中的数值对应到原型中去
    public static func parseOtherRelationship(_ other: String) -> String {
        if other.isEmpty {
            return "0"
        }
        switch other {
        case "00":
            // A
            return "0"
        case "01":
            // A&B
            return "1"
        case "02":
            // A|B
            return "2"
        case "03":
            // A & B & C
            return "3"
        case "04":
            // (A & B) | C
            return "4"
        case "05":
            // A | B | C
            return "5"
        default:
            return "0"
        }
    }

    /// 解析 Other 当前过滤条件列表
    public static func parseOtherFilterConditionList(_ content: String) -> [[String: Any]] {
        if content.isEmpty || content.count < 4 {
            return []
        }
        var index = 0
        var dataList: [[String: Any]] = []
        var i = 0
        while i < content.count {
            if index >= content.count {
                break
            }
            let subLen = MKSwiftBleSDKAdopter.getDecimalWithHex(content,
                                                               range: NSRange(location: index, length: 2))
            index += 2
            if content.count < (index + subLen * 2) {
                break
            }
            let subContent = substring(content, index, subLen * 2)

            guard subContent.count >= 6 else {
                index += subLen * 2
                i += 1
                continue
            }
            let type = substring(subContent, 0, 2)
            let start = MKSwiftBleSDKAdopter.getDecimalStringWithHex(subContent,
                                                                    range: NSRange(location: 2, length: 2))
            let end = MKSwiftBleSDKAdopter.getDecimalStringWithHex(subContent,
                                                                  range: NSRange(location: 4, length: 2))
            let dataString = substring(subContent, 6, subContent.count - 6)

            let dataDic: [String: Any] = [
                "type": type,
                "start": start,
                "end": end,
                "data": dataString,
            ]

            index += subLen * 2
            dataList.append(dataDic)
            i += 1
        }
        return dataList
    }

    /// 校验 raw 过滤数据是否合法
    public static func isConfirmRawFilterProtocol(_ rawProtocol: MKAKSwiftBLEFilterRawDataProtocol) -> Bool {
        if rawProtocol.dataType.isEmpty {
            // 新需求，DataType 为空等同于 00
            rawProtocol.dataType = "00"
        }
        if rawProtocol.dataType == "00" {
            rawProtocol.minIndex = 0
            rawProtocol.maxIndex = 0
        }
        if rawProtocol.dataType.isEmpty
            || rawProtocol.dataType.count != 2
            || !MKSwiftBleSDKAdopter.checkHexCharacter(rawProtocol.dataType) {
            return false
        }
        if rawProtocol.minIndex == 0 && rawProtocol.maxIndex == 0 {
            if rawProtocol.rawData.isEmpty
                || rawProtocol.rawData.count > 58
                || !MKSwiftBleSDKAdopter.checkHexCharacter(rawProtocol.rawData)
                || (rawProtocol.rawData.count % 2 != 0) {
                return false
            }
            return true
        }
        if rawProtocol.minIndex < 0 || rawProtocol.minIndex > 29
            || rawProtocol.maxIndex < 0 || rawProtocol.maxIndex > 29 {
            return false
        }
        if rawProtocol.minIndex == 0 && rawProtocol.maxIndex != 0 {
            return false
        }
        if rawProtocol.maxIndex < rawProtocol.minIndex {
            return false
        }
        if rawProtocol.rawData.isEmpty
            || rawProtocol.rawData.count > 58
            || !MKSwiftBleSDKAdopter.checkHexCharacter(rawProtocol.rawData) {
            return false
        }
        let totalLen = (rawProtocol.maxIndex - rawProtocol.minIndex + 1) * 2
        if rawProtocol.rawData.count != totalLen {
            return false
        }
        return true
    }

    /// 校验 Other Type Block 数据是否合法
    public static func isConfirmOtherBlockProtocol(_ otherProtocol: MKAKSwiftOtherTypeBlockDataProtocol) -> Bool {
        if otherProtocol.dataType.isEmpty {
            // 新需求，DataType 为空等同于 00
            otherProtocol.dataType = "00"
        }
        if otherProtocol.dataType.isEmpty
            || otherProtocol.dataType.count != 2
            || !MKSwiftBleSDKAdopter.checkHexCharacter(otherProtocol.dataType) {
            return false
        }
        if otherProtocol.minIndex < 1 || otherProtocol.minIndex > 29
            || otherProtocol.maxIndex < 1 || otherProtocol.maxIndex > 29 {
            return false
        }
        if otherProtocol.maxIndex < otherProtocol.minIndex {
            return false
        }
        return true
    }

    /// 解析 Other Type Block Options 列表
    public static func parseOtherBlockOptionList(_ content: String) -> [[String: Any]] {
        if content.isEmpty || content.count < 6 {
            return []
        }
        var totalNumber = content.count / 6
        if content.count % 6 != 0 {
            totalNumber += 1
        }
        var dataList: [[String: Any]] = []
        for i in 0..<totalNumber {
            let subContent = substring(content, i * 6, 6)
            if subContent.count < 6 {
                continue
            }
            let type = substring(subContent, 0, 2)
            let start = MKSwiftBleSDKAdopter.getDecimalStringWithHex(subContent,
                                                                    range: NSRange(location: 2, length: 2))
            let end = MKSwiftBleSDKAdopter.getDecimalStringWithHex(subContent,
                                                                  range: NSRange(location: 4, length: 2))
            let dataDic: [String: Any] = [
                "type": type,
                "start": start,
                "end": end,
            ]
            dataList.append(dataDic)
        }
        return dataList
    }

    // MARK: - 时间点 / 时间段

    /// 组装定时模式上报时间点
    public static func fetchTimingModeReportingTimePoint(_ dataList: [MKAKSwiftTimingModeReportingTimePointProtocol]) -> String {
        if dataList.count > 10 {
            return ""
        }
        if dataList.isEmpty {
            return "00"
        }
        var resultString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(2 * dataList.count), byteLen: 1)
        for data in dataList {
            if data.hour < 0 || data.hour > 23 || data.minuteGear < 0 || data.minuteGear > 59 {
                return ""
            }
            let timeValue: Int
            if data.hour == 0 && data.minuteGear == 0 {
                timeValue = 1440
            } else {
                timeValue = 60 * data.hour + data.minuteGear
            }
            resultString += MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeValue), byteLen: 2)
        }
        return resultString
    }

    /// 组装定时+定期模式时间段设置
    public static func fetchimeSegmentedModeTimePeriodSetting(_ dataList: [MKAKSwiftTimeSegmentedModeTimePeriodSettingProtocol]) -> String {
        if dataList.count > 3 {
            return ""
        }
        if dataList.isEmpty {
            return "00"
        }
        var resultString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(8 * dataList.count), byteLen: 1)

        for i in 0..<dataList.count {
            let data = dataList[i]
            if data.startHour < 0 || data.startHour > 24 || data.startMinuteGear < 0 || data.startMinuteGear > 59 {
                return ""
            }
            if data.endHour < 0 || data.endHour > 24 || data.endMinuteGear < 0 || data.endMinuteGear > 59 {
                return ""
            }
            if data.interval < 30 || data.interval > 86400 {
                return ""
            }
            let startTimeValue: Int
            if data.startHour == 0 && data.startMinuteGear == 0 {
                startTimeValue = 0
            } else if data.startHour == 24 && data.startMinuteGear == 0 {
                startTimeValue = 1440
            } else {
                startTimeValue = 60 * data.startHour + data.startMinuteGear
            }
            let endTimeValue: Int
            if data.endHour == 0 && data.endMinuteGear == 0 {
                endTimeValue = 0
            } else if data.endHour == 24 && data.endMinuteGear == 0 {
                endTimeValue = 1440
            } else {
                endTimeValue = 60 * data.endHour + data.endMinuteGear
            }
            if startTimeValue > endTimeValue {
                return ""
            }

            if i > 0 {
                let previousData = dataList[i - 1]
                let preEndTimeValue: Int
                if previousData.endHour == 0 && previousData.endMinuteGear == 0 {
                    preEndTimeValue = 0
                } else if previousData.endHour == 24 && previousData.endMinuteGear == 0 {
                    preEndTimeValue = 1440
                } else {
                    preEndTimeValue = 60 * previousData.endHour + previousData.endMinuteGear
                }

                if startTimeValue < preEndTimeValue {
                    return ""
                }
            }

            let startTimeString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(startTimeValue), byteLen: 2)
            let endTimeString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(endTimeValue), byteLen: 2)
            let intervalString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(data.interval), byteLen: 4)
            resultString += startTimeString + endTimeString + intervalString
        }
        return resultString
    }

    /// 解析定时模式上报时间点
    public static func parseTimingModeReportingTimePoint(_ content: String) -> [[String: Any]] {
        if content.isEmpty || content.count < 4 {
            return []
        }
        if content == "00" {
            return []
        }
        let totalByte = content.count / 4
        var tempList: [[String: Any]] = []

        for i in 0..<totalByte {
            let tempString = substring(content, i * 4, 4)
            let tempValue = MKSwiftBleSDKAdopter.getDecimalWithHex(tempString,
                                                                  range: NSRange(location: 0, length: tempString.count))
            var hour = 0
            var minuteGear = 0
            if tempValue < 1440 {
                hour = tempValue / 60
                minuteGear = tempValue % 60
            }
            tempList.append([
                "hour": hour,
                "minuteGear": minuteGear,
            ])
        }

        return tempList
    }

    /// 解析定时+定期模式时间段设置
    public static func parseTimeSegmentedModeTimePeriodSetting(_ content: String) -> [[String: Any]] {
        if content.isEmpty || content.count < 16 {
            return []
        }
        if content == "00" {
            return []
        }
        let totalByte = content.count / 16
        var tempList: [[String: Any]] = []

        for i in 0..<totalByte {
            let tempString = substring(content, i * 16, 16)

            let startTempValue = MKSwiftBleSDKAdopter.getDecimalWithHex(tempString,
                                                                       range: NSRange(location: 0, length: 4))
            var startHour = 0
            var startMinuteGear = 0
            if startTempValue < 1440 {
                startHour = startTempValue / 60
                startMinuteGear = startTempValue % 60
            } else if startTempValue == 1440 {
                startHour = 24
                startMinuteGear = 0
            }

            let endTempValue = MKSwiftBleSDKAdopter.getDecimalWithHex(tempString,
                                                                     range: NSRange(location: 4, length: 4))
            var endHour = 0
            var endMinuteGear = 0
            if endTempValue < 1440 {
                endHour = endTempValue / 60
                endMinuteGear = endTempValue % 60
            } else if endTempValue == 1440 {
                endHour = 24
                endMinuteGear = 0
            }

            let interval = MKSwiftBleSDKAdopter.getDecimalStringWithHex(tempString,
                                                                        range: NSRange(location: 8, length: 8))

            tempList.append([
                "startHour": startHour,
                "startMinuteGear": startMinuteGear,
                "endHour": endHour,
                "endMinuteGear": endMinuteGear,
                "reportInterval": interval,
            ])
        }

        return tempList
    }

    // MARK: - 指示灯

    /// 解析指示灯开关状态
    public static func fetchIndicatorSettings(_ content: String) -> [String: Any] {
        let binary = MKSwiftBleSDKAdopter.binaryByhex(content)
        func bit(_ location: Int) -> Bool {
            guard location >= 0, location < binary.count else {
                return false
            }
            let index = binary.index(binary.startIndex, offsetBy: location)
            return String(binary[index]) == "1"
        }
        let failToFix = bit(2)
        let fixSuccessful = bit(3)
        let inFix = bit(4)
        let networkCheck = bit(5)
        let broadcast = bit(6)
        let lowPower = bit(7)

        return [
            "broadcast": broadcast,
            "lowPower": lowPower,
            "networkCheck": networkCheck,
            "inFix": inFix,
            "fixSuccessful": fixSuccessful,
            "failToFix": failToFix,
        ]
    }

    /// 组装指示灯开关状态指令
    public static func parseIndicatorSettingsCommand(_ settings: MKAKSwiftIndicatorSettingsProtocol) -> String {
        let lowPower = bitString(settings.lowPower)
        let networkCheck = bitString(settings.networkCheck)
        let inFix = bitString(settings.inFix)
        let fixSuccessful = bitString(settings.fixSuccessful)
        let failToFix = bitString(settings.failToFix)
        let broadcast = bitString(settings.broadcast)

        let string = "00" + failToFix + fixSuccessful + inFix + networkCheck + broadcast + lowPower

        return MKSwiftBleSDKAdopter.getHexByBinary(string)
    }

    // MARK: - 上报内容组装

    /// iBeacon 上报内容
    public static func fetchBeaconContentString(_ contentProtocol: MKAKSwiftBeaconContentProtocol) -> String {
        let string = "0000"
            + bitString(contentProtocol.measured)
            + bitString(contentProtocol.minor)
            + bitString(contentProtocol.major)
            + bitString(contentProtocol.uuid)
        return MKSwiftBleSDKAdopter.getHexByBinary(string)
    }

    /// UID 上报内容
    public static func fetchUIDContentString(_ contentProtocol: MKAKSwiftUIDContentProtocol) -> String {
        let binary = "00000"
            + bitString(contentProtocol.instanceID)
            + bitString(contentProtocol.namespaceID)
            + bitString(contentProtocol.measured)
        return MKSwiftBleSDKAdopter.getHexByBinary(binary)
    }

    /// URL 上报内容
    public static func fetchURLContentString(_ contentProtocol: MKAKSwiftURLContentProtocol) -> String {
        let binary = "000000"
            + bitString(contentProtocol.url)
            + bitString(contentProtocol.measured)
        return MKSwiftBleSDKAdopter.getHexByBinary(binary)
    }

    /// TLM 上报内容
    public static func fetchTLMContentString(_ contentProtocol: MKAKSwiftTLMContentProtocol) -> String {
        let string = "000"
            + bitString(contentProtocol.SEC_CNT)
            + bitString(contentProtocol.ADV_CNT)
            + bitString(contentProtocol.temperature)
            + bitString(contentProtocol.battery)
            + bitString(contentProtocol.version)
        return MKSwiftBleSDKAdopter.getHexByBinary(string)
    }

    /// BXP-iBeacon 上报内容
    public static func fetchBXPBeaconContentString(_ contentProtocol: MKAKSwiftBXPBeaconContentProtocol) -> String {
        let string = "00"
            + bitString(contentProtocol.advInterval)
            + bitString(contentProtocol.txPower)
            + bitString(contentProtocol.measured)
            + bitString(contentProtocol.minor)
            + bitString(contentProtocol.major)
            + bitString(contentProtocol.uuid)
        return MKSwiftBleSDKAdopter.getHexByBinary(string)
    }

    /// BXP-Device Info 上报内容
    public static func fetchBXPDeviceInfoContentString(_ contentProtocol: MKAKSwiftBXPDeviceInfoContentProtocol) -> String {
        let string = bitString(contentProtocol.deviceName)
            + bitString(contentProtocol.firmwareVersion)
            + bitString(contentProtocol.switchStatus)
            + bitString(contentProtocol.deviceProperty)
            + bitString(contentProtocol.battery)
            + bitString(contentProtocol.advInterval)
            + bitString(contentProtocol.rangingData)
            + bitString(contentProtocol.txPower)
        return MKSwiftBleSDKAdopter.getHexByBinary(string)
    }

    /// BXP-ACC 上报内容
    public static func fetchBXPACCContentString(_ contentProtocol: MKAKSwiftBXPACCContentProtocol) -> String {
        let string = bitString(contentProtocol.axisData)
            + bitString(contentProtocol.motionThreshold)
            + bitString(contentProtocol.fullScale)
            + bitString(contentProtocol.sampleRate)
            + bitString(contentProtocol.battery)
            + bitString(contentProtocol.advInterval)
            + bitString(contentProtocol.rangingData)
            + bitString(contentProtocol.txPower)
        return MKSwiftBleSDKAdopter.getHexByBinary(string)
    }

    /// BXP-TH 上报内容
    public static func fetchBXPTHContentString(_ contentProtocol: MKAKSwiftBXPTHContentProtocol) -> String {
        let string = "00"
            + bitString(contentProtocol.humidity)
            + bitString(contentProtocol.temperature)
            + bitString(contentProtocol.battery)
            + bitString(contentProtocol.advInterval)
            + bitString(contentProtocol.rangingData)
            + bitString(contentProtocol.txPower)
        return MKSwiftBleSDKAdopter.getHexByBinary(string)
    }

    /// BXP-Button 上报内容
    public static func fetchBXPButtonContentString(_ contentProtocol: MKAKSwiftBXPButtonContentProtocol) -> String {
        let lowString = bitString(contentProtocol.motionThreshold)
            + bitString(contentProtocol.fullScale)
            + bitString(contentProtocol.deviceName)
            + bitString(contentProtocol.firmwareType)
            + bitString(contentProtocol.deviceID)
            + bitString(contentProtocol.triggerCount)
            + bitString(contentProtocol.statusFlag)
            + bitString(contentProtocol.frameType)
        let highString = "000"
            + bitString(contentProtocol.txPower)
            + bitString(contentProtocol.battery)
            + bitString(contentProtocol.rangingData)
            + bitString(contentProtocol.temperature)
            + bitString(contentProtocol.axisData)
        let hexLow = MKSwiftBleSDKAdopter.getHexByBinary(lowString)
        let hexHigh = MKSwiftBleSDKAdopter.getHexByBinary(highString)
        return hexHigh + hexLow
    }

    /// NanoBeacon 上报内容
    public static func fetchNanoBeaconContentString(_ contentProtocol: MKAKSwiftNanoBeaconProtocol) -> String {
        let string = "00"
            + bitString(contentProtocol.triggerStatus)
            + bitString(contentProtocol.secCnt)
            + bitString(contentProtocol.temperature)
            + bitString(contentProtocol.voltage)
            + bitString(contentProtocol.advType)
            + bitString(contentProtocol.mfgID)
        return MKSwiftBleSDKAdopter.getHexByBinary(string)
    }

    /// BXP-Tag 上报内容
    public static func fetchBXPTagContentString(_ contentProtocol: MKAKSwiftBXPTagContentProtocol) -> String {
        let lowString = bitString(contentProtocol.tagID)
            + bitString(contentProtocol.battery)
            + bitString(contentProtocol.humidity)
            + bitString(contentProtocol.temperature)
            + bitString(contentProtocol.axisData)
            + bitString(contentProtocol.motionCount)
            + bitString(contentProtocol.hallCount)
            + bitString(contentProtocol.sensorStatus)
        let highString = "0000000" + bitString(contentProtocol.deviceName)
        let hexLow = MKSwiftBleSDKAdopter.getHexByBinary(lowString)
        let hexHigh = MKSwiftBleSDKAdopter.getHexByBinary(highString)
        return hexHigh + hexLow
    }

    /// BXP-Tof 上报内容
    public static func fetchBXPTofContentString(_ contentProtocol: MKAKSwiftBXPTofContentProtocol) -> String {
        let string = "0"
            + bitString(contentProtocol.deviceName)
            + bitString(contentProtocol.subType)
            + bitString(contentProtocol.user)
            + bitString(contentProtocol.ranging)
            + bitString(contentProtocol.battery)
            + bitString(contentProtocol.beacon)
            + bitString(contentProtocol.mfg)
        return MKSwiftBleSDKAdopter.getHexByBinary(string)
    }

    /// BXP-Pir 上报内容
    public static func fetchBXPPirContentString(_ contentProtocol: MKAKSwiftBXPPirContentProtocol) -> String {
        let lowString = bitString(contentProtocol.rssi1m)
            + bitString(contentProtocol.minor)
            + bitString(contentProtocol.major)
            + bitString(contentProtocol.battery)
            + bitString(contentProtocol.sensorDetection)
            + bitString(contentProtocol.sensorSensitivity)
            + bitString(contentProtocol.doorStatus)
            + bitString(contentProtocol.pirDelayResponse)
        let highString = "0000000" + bitString(contentProtocol.deviceName)
        let hexLow = MKSwiftBleSDKAdopter.getHexByBinary(lowString)
        let hexHigh = MKSwiftBleSDKAdopter.getHexByBinary(highString)
        return hexHigh + hexLow
    }

    // MARK: - Private method

    /// 取字符串指定位置的子串（对应 OC `substringWithRange:`），越界返回空字符串
    private static func substring(_ content: String, _ location: Int, _ length: Int) -> String {
        guard location >= 0, length >= 0, location + length <= content.count else {
            return ""
        }
        let start = content.index(content.startIndex, offsetBy: location)
        let end = content.index(start, offsetBy: length)
        return String(content[start..<end])
    }

    /// Bool 转 0/1 位
    private static func bitString(_ value: Bool) -> String {
        value ? "1" : "0"
    }
}
