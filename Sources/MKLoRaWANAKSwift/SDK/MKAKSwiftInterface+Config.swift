//
//  MKAKSwiftInterface+Config.swift
//  MKLoRaWANAKSwiftSDK
//
//  Created by aa on 2026/12/18.
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

/// 多帧指令（过滤的广播名称列表）每一帧的最大字节数
private let maxDataLen = 100

// MARK: - 设备配置接口（对应 OC `MKAKInterface (MKAKConfig)`）

public extension MKAKSwiftInterface {

    // MARK: - System

    /// Device shutdown.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_powerOff(sucBlock: @escaping () -> Void,
                            failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .powerOff,
                   data: "ed01000000",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Restart the device.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_restartDevice(sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .restartDevice,
                   data: "ed01000100",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Reset.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_factoryReset(sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .factoryReset,
                   data: "ed01000200",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Sync device time.
    /// - Parameters:
    ///   - timestamp: UTC
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configDeviceTime(_ timestamp: UInt,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        let value = String(format: "%1lx", timestamp)
        let commandString = "ed01002004" + value
        configData(withTaskID: .configDeviceTime,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the time zone of the device.
    /// - Parameters:
    ///   - timeZone: -24~28  //(The time zone is in units of 30 minutes, UTC-12:00~UTC+14:00.eg:timeZone = -23 ,--> UTC-11:30)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configTimeZone(_ timeZone: Int,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        if timeZone < -24 || timeZone > 28 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let zoneString = MKSwiftBleSDKAdopter.hexStringFromSignedNumber(timeZone)
        let commandString = "ed01002101" + zoneString
        configData(withTaskID: .configTimeZone,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Heartbeat Interval.
    /// - Parameters:
    ///   - interval: 300S~86400S
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configHeartbeatInterval(_ interval: Int,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        if interval < 300 || interval > 86400 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 4)
        let commandString = "ed01002204" + value
        configData(withTaskID: .configHeartbeatInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Indicator Settings.
    /// - Parameters:
    ///   - settingsProtocol: protocol.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configIndicatorSettings(_ settingsProtocol: MKAKSwiftIndicatorSettingsProtocol,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let value = MKAKSwiftSDKDataAdopter.parseIndicatorSettingsCommand(settingsProtocol)
        if value.isEmpty {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01002301" + value
        configData(withTaskID: .configIndicatorSettings,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Choice of how to powe on using magnets.
    ///
    /// 注：OC 中该方法写作 `ad_configMagnetTurnOnMethod:`（`ad_` 为 `ak_` 笔误），
    /// Swift 侧按规范统一为 `ak_configMagnetTurnOnMethod(_:sucBlock:failedBlock:)`。
    /// - Parameters:
    ///   - method: method.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configMagnetTurnOnMethod(_ method: MKAKSwiftMagnetTurnOnMethod,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(method.rawValue), byteLen: 1)
        let commandString = "ed01002401" + value
        configData(withTaskID: .configMagnetTurnOnMethod,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Hall Power Off Status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configHallPowerOffStatus(_ isOn: Bool,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0100250101" : "ed0100250100")
        configData(withTaskID: .configHallPowerOffStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Shutdown Payload Status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configShutdownPayloadStatus(_ isOn: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0100260101" : "ed0100260100")
        configData(withTaskID: .configShutdownPayloadStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure three-axis sensor wake-up conditions.
    /// - Parameters:
    ///   - threshold: 1 x 16ms ~20 x 16ms
    ///   - duration: 1 x 10ms ~ 10 x 10ms
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configThreeAxisWakeupConditions(_ threshold: Int,
                                                   duration: Int,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        if threshold < 1 || threshold > 20 || duration < 1 || duration > 10 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let thresholdString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let durationString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(duration), byteLen: 1)
        let commandString = "ed01002802" + thresholdString + durationString
        configData(withTaskID: .configThreeAxisWakeupConditions,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure three-axis data motion detection judgment parameters.
    /// - Parameters:
    ///   - threshold: 10 x 2mg ~ 250 x 2mg
    ///   - duration: 1 x 5ms ~ 50 x 5ms
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configThreeAxisMotionParameters(_ threshold: Int,
                                                   duration: Int,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        if threshold < 10 || threshold > 250 || duration < 1 || duration > 50 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let thresholdString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let durationString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(duration), byteLen: 1)
        let commandString = "ed01002902" + thresholdString + durationString
        configData(withTaskID: .configThreeAxisMotionParameters,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure 3-Axis Sensor Switch.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configThreeAxisSensorStatus(_ isOn: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01002b0101" : "ed01002b0100")
        configData(withTaskID: .configThreeAxisSensorStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - Battery

    /// Battery Reset.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_batteryReset(sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .batteryReset,
                   data: "ed01010000",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    ///  Whether to trigger a heartbeat when the device is low on battery.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configLowPowerPayloadStatus(_ isOn: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0101060101" : "ed0101060100")
        configData(withTaskID: .configLowPowerPayloadStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Low power information packet reporting interval in low power state.
    /// - Parameters:
    ///   - interval: 1×30mins ~ 255×30mins.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configLowPowerPayloadInterval(_ interval: Int,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 255 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed01010701" + value
        configData(withTaskID: .configLowPowerPayloadInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Low Power LoRa Voltage Threshold.
    /// - Parameters:
    ///   - threshold: 44~64,unit:0.05v. 44=2.2v, 64=3.2v.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configLowPowerLoRaVoltageThreshold(_ threshold: Int,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        if threshold < 44 || threshold > 64 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let commandString = "ed01010a01" + value
        configData(withTaskID: .configLowPowerLoRaVoltageThreshold,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Low Power LoRa Min. Sample Interval.
    /// - Parameters:
    ///   - interval: 1Min~1440Mins.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configLowPowerLoRaMinSampleInterval(_ interval: Int,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 1440 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01010b02" + value
        configData(withTaskID: .configLowPowerLoRaMinSampleInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Low Power LoRa Sample Times.
    /// - Parameters:
    ///   - times: 1~100.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configLowPowerLoRaSampleTimes(_ times: Int,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 100 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01010c01" + value
        configData(withTaskID: .configLowPowerLoRaSampleTimes,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 蓝牙相关参数

    /// Do you need a password when configuring the device connection.
    /// - Parameters:
    ///   - need: need
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configNeedPassword(_ need: Bool,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = (need ? "ed0102000101" : "ed0102000100")
        configData(withTaskID: .configNeedPassword,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the connection password of device.
    /// - Parameters:
    ///   - password: 8-character ascii code
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configPassword(_ password: String,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        if !MKValidator.isValidString(password) || password.utf16.count != 8 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        var commandData = ""
        for asciiCode in password.utf16 {
            commandData += String(format: "%1lx", UInt(asciiCode))
        }
        let commandString = "ed01020108" + commandData
        configData(withTaskID: .configPassword,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the broadcast timeout time in Bluetooth configuration mode.
    /// - Parameters:
    ///   - timeout: 1Min~60Mins
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configBroadcastTimeout(_ timeout: Int,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        if timeout < 1 || timeout > 60 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 1)
        let commandString = "ed01020201" + value
        configData(withTaskID: .configBroadcastTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Beacon status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configBeaconStatus(_ isOn: Bool,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0102030101" : "ed0102030100")
        configData(withTaskID: .configBeaconStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Adv interval of the device.
    /// - Parameters:
    ///   - interval: 1~100(Unit:100ms)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configAdvInterval(_ interval: Int,
                                     sucBlock: @escaping () -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 100 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed01020401" + value
        configData(withTaskID: .configAdvInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the txPower of device.
    /// - Parameters:
    ///   - txPower: txPower
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configTxPower(_ txPower: MKAKSwiftTxPower,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed01020501" + MKAKSwiftSDKDataAdopter.fetchTxPower(txPower)
        configData(withTaskID: .configTxPower,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the broadcast name of the device.
    /// - Parameters:
    ///   - deviceName: 0~16 ascii characters
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configDeviceName(_ deviceName: String,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        if deviceName.utf16.count > 16 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        var tempString = ""
        for asciiCode in deviceName.utf16 {
            tempString += String(format: "%1lx", UInt(asciiCode))
        }
        var lenString = String(format: "%1lx", deviceName.utf16.count)
        if lenString.count == 1 {
            lenString = "0" + lenString
        }
        let commandString = "ed010206" + lenString + tempString
        configData(withTaskID: .configDeviceName,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 模式相关参数

    /// Configure the working mode of the device.
    /// - Parameters:
    ///   - deviceMode: device mode
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configWorkMode(_ deviceMode: MKAKSwiftDeviceMode,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(deviceMode.rawValue), byteLen: 1)
        let commandString = "ed01030001" + value
        configData(withTaskID: .configWorkMode,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Standby Mode positioning strategy.
    /// - Parameters:
    ///   - strategy: strategy
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configStandbyModePositioningStrategy(_ strategy: MKAKSwiftPositioningStrategy,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(strategy.rawValue), byteLen: 1)
        let commandString = "ed01031001" + strategyString
        configData(withTaskID: .configStandbyModePositioningStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Periodic Mode positioning strategy.
    /// - Parameters:
    ///   - strategy: strategy
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configPeriodicModePositioningStrategy(_ strategy: MKAKSwiftPositioningStrategy,
                                                         sucBlock: @escaping () -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(strategy.rawValue), byteLen: 1)
        let commandString = "ed01032001" + strategyString
        configData(withTaskID: .configPeriodicModePositioningStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Periodic Mode reporting interval.
    /// - Parameters:
    ///   - interval: 30s~86400s
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configPeriodicModeReportInterval(_ interval: Int64,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        if interval < 30 || interval > 86400 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 4)
        let commandString = "ed01032104" + value
        configData(withTaskID: .configPeriodicModeReportInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Timing Mode positioning strategy.
    /// - Parameters:
    ///   - strategy: strategy
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configTimingModePositioningStrategy(_ strategy: MKAKSwiftPositioningStrategy,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(strategy.rawValue), byteLen: 1)
        let commandString = "ed01033001" + strategyString
        configData(withTaskID: .configTimingModePositioningStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Timing Mode Reporting Time Point.
    /// - Parameters:
    ///   - dataList: up to 10 groups of filters.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configTimingModeReportingTimePoint(_ dataList: [MKAKSwiftTimingModeReportingTimePointProtocol],
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let dataString = timingModeReportingTimePointString(dataList)
        if dataString.isEmpty {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed010331" + dataString
        configData(withTaskID: .configTimingModeReportingTimePoint,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Notify Event On Start.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configMotionModeEventsNotifyEventOnStart(_ isOn: Bool,
                                                            sucBlock: @escaping () -> Void,
                                                            failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103400101" : "ed0103400100")
        configData(withTaskID: .configMotionModeEventsNotifyEventOnStart,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Fix On Start.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configMotionModeEventsFixOnStart(_ isOn: Bool,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103410101" : "ed0103410100")
        configData(withTaskID: .configMotionModeEventsFixOnStart,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Pos-Strategy On Start.
    /// - Parameters:
    ///   - strategy: strategy
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configMotionModePosStrategyOnStart(_ strategy: MKAKSwiftPositioningStrategy,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(strategy.rawValue), byteLen: 1)
        let commandString = "ed01034201" + strategyString
        configData(withTaskID: .configMotionModePosStrategyOnStart,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Number Of Fix On Start.
    /// - Parameters:
    ///   - number: 1~10
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configMotionModeNumberOfFixOnStart(_ number: Int,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        if number < 1 || number > 10 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        let commandString = "ed01034301" + value
        configData(withTaskID: .configMotionModeNumberOfFixOnStart,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Notify Event In Trip.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configMotionModeEventsNotifyEventInTrip(_ isOn: Bool,
                                                           sucBlock: @escaping () -> Void,
                                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103500101" : "ed0103500100")
        configData(withTaskID: .configMotionModeEventsNotifyEventInTrip,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Fix In Trip.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configMotionModeEventsFixInTrip(_ isOn: Bool,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103510101" : "ed0103510100")
        configData(withTaskID: .configMotionModeEventsFixInTrip,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Pos-Strategy In Trip.
    /// - Parameters:
    ///   - strategy: strategy
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configMotionModePosStrategyInTrip(_ strategy: MKAKSwiftPositioningStrategy,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(strategy.rawValue), byteLen: 1)
        let commandString = "ed01035201" + strategyString
        configData(withTaskID: .configMotionModePosStrategyInTrip,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Report Interval In Trip.
    /// - Parameters:
    ///   - interval: 10s~86400s
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configMotionModeReportIntervalInTrip(_ interval: Int64,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 86400 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 4)
        let commandString = "ed01035304" + value
        configData(withTaskID: .configMotionModeReportIntervalInTrip,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Notify Event On End.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configMotionModeEventsNotifyEventOnEnd(_ isOn: Bool,
                                                          sucBlock: @escaping () -> Void,
                                                          failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103600101" : "ed0103600100")
        configData(withTaskID: .configMotionModeEventsNotifyEventOnEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Fix On End.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configMotionModeEventsFixOnEnd(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103610101" : "ed0103610100")
        configData(withTaskID: .configMotionModeEventsFixOnEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Pos-Strategy On End.
    /// - Parameters:
    ///   - strategy: strategy
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configMotionModePosStrategyOnEnd(_ strategy: MKAKSwiftPositioningStrategy,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(strategy.rawValue), byteLen: 1)
        let commandString = "ed01036201" + strategyString
        configData(withTaskID: .configMotionModePosStrategyOnEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Report Interval On End.
    /// - Parameters:
    ///   - interval: 10s~300s
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configMotionModeReportIntervalOnEnd(_ interval: Int,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 300 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01036302" + value
        configData(withTaskID: .configMotionModeReportIntervalOnEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Number Of Fix On End.
    /// - Parameters:
    ///   - number: 1~10
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configMotionModeNumberOfFixOnEnd(_ number: Int,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        if number < 1 || number > 10 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        let commandString = "ed01036401" + value
        configData(withTaskID: .configMotionModeNumberOfFixOnEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Trip End Timeout.
    /// - Parameters:
    ///   - time: 1~180(Unit:10s)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configMotionModeTripEndTimeout(_ time: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        if time < 1 || time > 180 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(time), byteLen: 1)
        let commandString = "ed01036501" + value
        configData(withTaskID: .configMotionModeTripEndTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Fix On Stationary State.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configMotionModeEventsFixOnStationaryState(_ isOn: Bool,
                                                              sucBlock: @escaping () -> Void,
                                                              failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103700101" : "ed0103700100")
        configData(withTaskID: .configMotionModeEventsFixOnStationaryState,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Pos-Strategy On Stationary.
    /// - Parameters:
    ///   - strategy: strategy
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configPosStrategyOnStationary(_ strategy: MKAKSwiftPositioningStrategy,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(strategy.rawValue), byteLen: 1)
        let commandString = "ed01037101" + strategyString
        configData(withTaskID: .configPosStrategyOnStationary,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Report Interval On Stationary.
    /// - Parameters:
    ///   - interval: 1Min~14400Mins.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configReportIntervalOnStationary(_ interval: Int,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 14400 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01037202" + value
        configData(withTaskID: .configReportIntervalOnStationary,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Time-Segmented Mode Positioning Strategy.
    /// - Parameters:
    ///   - strategy: strategy
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configTimeSegmentedModeStrategy(_ strategy: MKAKSwiftPositioningStrategy,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(strategy.rawValue), byteLen: 1)
        let commandString = "ed01038001" + strategyString
        configData(withTaskID: .configTimeSegmentedModeStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Time-Segmented Mode Time Period Setting.
    /// - Parameters:
    ///   - dataList: up to 3 groups of filters.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configTimeSegmentedModeTimePeriodSetting(_ dataList: [MKAKSwiftTimeSegmentedModeTimePeriodSettingProtocol],
                                                            sucBlock: @escaping () -> Void,
                                                            failedBlock: @escaping (Error) -> Void) {
        let dataString = timeSegmentedModeTimePeriodSettingString(dataList)
        if dataString.isEmpty {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed010381" + dataString
        configData(withTaskID: .configTimeSegmentedModeTimePeriodSetting,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 蓝牙扫描过滤参数

    /// Configure the Scanning Type/PHY.
    /// - Parameters:
    ///   - mode: mode
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configScanningPHYType(_ mode: MKAKSwiftPHYMode,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        let type = MKAKSwiftSDKDataAdopter.fetchPHYTypeString(mode)
        let commandString = "ed01040001" + type
        configData(withTaskID: .configScanningPHYType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The device will uplink valid ADV data with RSSI no less than rssi dBm.
    /// - Parameters:
    ///   - rssi: -127 dBm ~ 0 dBm.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configRssiFilterValue(_ rssi: Int,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        if rssi < -127 || rssi > 0 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let rssiValue = MKSwiftBleSDKAdopter.hexStringFromSignedNumber(rssi)
        let commandString = "ed01040101" + rssiValue
        configData(withTaskID: .configRssiFilterValue,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Broadcast content filtering logic.
    /// - Parameters:
    ///   - relationship: relationship
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterRelationship(_ relationship: MKAKSwiftFilterRelationship,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(relationship.rawValue), byteLen: 1)
        let commandString = "ed01040201" + value
        configData(withTaskID: .configFilterRelationship,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// A switch to accurately filter Mac addresses.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByMacPreciseMatch(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104100101" : "ed0104100100")
        configData(withTaskID: .configFilterByMacPreciseMatch,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch for reverse filtering of MAC addresses.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByMacReverseFilter(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104110101" : "ed0104110100")
        configData(withTaskID: .configFilterByMacReverseFilter,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filtered list of mac addresses.
    /// - Parameters:
    ///   - macList: You can set up to 10 filters.1-6 Bytes.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterMACAddressList(_ macList: [String],
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        if macList.count > 10 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        var macString = ""
        if MKValidator.isValidArray(macList) {
            for mac in macList {
                if (mac.count % 2 != 0) || !MKValidator.isValidString(mac) || mac.count > 12
                    || !MKSwiftBleSDKAdopter.checkHexCharacter(mac) {
                    failedBlock(MKAKSwiftError.operation("Params error"))
                    return
                }
                let tempLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(mac.count / 2), byteLen: 1)
                macString += (tempLen + mac)
            }
        }
        let dataLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(macString.count / 2), byteLen: 1)
        let commandString = "ed010412" + dataLen + macString
        configData(withTaskID: .configFilterMACAddressList,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// A switch to accurately filter Adv Name.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByAdvNamePreciseMatch(_ isOn: Bool,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104180101" : "ed0104180100")
        configData(withTaskID: .configFilterByAdvNamePreciseMatch,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch for reverse filtering of Adv Name.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByAdvNameReverseFilter(_ isOn: Bool,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104190101" : "ed0104190100")
        configData(withTaskID: .configFilterByAdvNameReverseFilter,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filtered list of Adv Name.
    /// - Parameters:
    ///   - nameList: You can set up to 10 filters.1-20 Characters.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterAdvNameList(_ nameList: [String],
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        if nameList.count > 10 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        if !MKValidator.isValidArray(nameList) {
            // 无列表
            configData(withTaskID: .configFilterAdvNameList,
                       data: "ee01041a010000",
                       sucBlock: sucBlock,
                       failedBlock: failedBlock)
            return
        }
        var nameString = ""
        for name in nameList {
            if !MKValidator.isValidString(name) || name.utf16.count > 20
                || !MKSwiftBleSDKAdopter.asciiString(name) {
                failedBlock(MKAKSwiftError.operation("Params error"))
                return
            }
            var nameAscii = ""
            for asciiCode in name.utf16 {
                nameAscii += String(format: "%1lx", UInt(asciiCode))
            }
            let tempLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(nameAscii.count / 2), byteLen: 1)
            nameString += (tempLen + nameAscii)
        }
        let totalLen = nameString.count / 2
        var totalNum = totalLen / maxDataLen
        if totalLen % maxDataLen != 0 {
            totalNum += 1
        }
        var commandList: [String] = []
        for i in 0..<totalNum {
            let tempString: String
            if i == totalNum - 1 {
                // 最后一帧
                tempString = String(nameString.dropFirst(i * 2 * maxDataLen))
            } else {
                tempString = (nameString as NSString).substring(with: NSRange(location: i * 2 * maxDataLen,
                                                                             length: 2 * maxDataLen))
            }
            commandList.append(tempString)
        }
        let totalNumberHex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(totalNum), byteLen: 1)
        // 分帧下发，每 50ms 发送一帧，全部发送完成后等待设备的最终应答
        let queue = DispatchQueue(label: "mk_ak_filterAdvNameListQueue")
        for (commandIndex, tempCommandString) in commandList.enumerated() {
            queue.asyncAfter(deadline: .now() + .milliseconds(50 * commandIndex)) {
                guard let characteristic = MKAKSwiftCentralManager.shared.peripheral()?.mk_ak_custom else {
                    return
                }
                let indexHex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(commandIndex), byteLen: 1)
                let totalLenHex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(tempCommandString.count / 2), byteLen: 1)
                let commandString = "ee01041a" + totalNumberHex + indexHex + totalLenHex + tempCommandString
                MKSwiftBleBaseCentralManager.shared.sendDataToPeripheral(commandString,
                                                                        characteristic: characteristic,
                                                                        type: .withResponse)
            }
        }
        queue.asyncAfter(deadline: .now() + .milliseconds(50 * commandList.count)) {
            let operation = MKAKSwiftOperation(operationID: .configFilterAdvNameList, commandBlock: {
            }, completeBlock: { error, returnData in
                if let error = error {
                    failedBlock(error)
                    return
                }
                let resultDic = returnData as? [String: Any]
                let success = (resultDic?["success"] as? Bool) ?? false
                if !success {
                    failedBlock(MKAKSwiftError.operation("Set params error"))
                    return
                }
                sucBlock()
            })
            MKSwiftBleBaseCentralManager.shared.addOperation(operation)
        }
    }

    /// Switch status of filter by iBeacon.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByBeaconStatus(_ isOn: Bool,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104200101" : "ed0104200100")
        configData(withTaskID: .configFilterByBeaconStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Major filter range of iBeacon.
    /// - Parameters:
    ///   - minValue: 0~65535
    ///   - maxValue: minValue~65535
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByBeaconMajor(minValue: Int,
                                             maxValue: Int,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        if minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed01042104" + minString + maxString
        configData(withTaskID: .configFilterByBeaconMajor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Minor filter range of iBeacon.
    /// - Parameters:
    ///   - minValue: 0~65535(isOn=YES)
    ///   - maxValue: minValue~65535(isOn=YES)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByBeaconMinor(minValue: Int,
                                             maxValue: Int,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        if minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed01042204" + minString + maxString
        configData(withTaskID: .configFilterByBeaconMinor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// UUID status of filter by iBeacon.
    /// - Parameters:
    ///   - uuid: 0~16 Bytes.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByBeaconUUID(_ uuid: String,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if uuid.count > 32 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        if MKValidator.isValidString(uuid) {
            if !MKSwiftBleSDKAdopter.checkHexCharacter(uuid) || uuid.count % 2 != 0 {
                failedBlock(MKAKSwiftError.operation("Params error"))
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(uuid.count / 2), byteLen: 1)
        let commandString = "ed010423" + lenString + uuid
        configData(withTaskID: .configFilterByBeaconUUID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by UID.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByUIDStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104280101" : "ed0104280100")
        configData(withTaskID: .configFilterByUIDStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Namespace ID of filter by UID.
    /// - Parameters:
    ///   - namespaceID: 0~10 Bytes
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByUIDNamespaceID(_ namespaceID: String,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        if namespaceID.count > 20 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        if MKValidator.isValidString(namespaceID) {
            if !MKSwiftBleSDKAdopter.checkHexCharacter(namespaceID) || namespaceID.count % 2 != 0 {
                failedBlock(MKAKSwiftError.operation("Params error"))
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(namespaceID.count / 2), byteLen: 1)
        let commandString = "ed010429" + lenString + namespaceID
        configData(withTaskID: .configFilterByUIDNamespaceID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Instance ID of filter by UID.
    /// - Parameters:
    ///   - instanceID: 0~6 Bytes
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByUIDInstanceID(_ instanceID: String,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        if instanceID.count > 12 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        if MKValidator.isValidString(instanceID) {
            if !MKSwiftBleSDKAdopter.checkHexCharacter(instanceID) || instanceID.count % 2 != 0 {
                failedBlock(MKAKSwiftError.operation("Params error"))
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(instanceID.count / 2), byteLen: 1)
        let commandString = "ed01042a" + lenString + instanceID
        configData(withTaskID: .configFilterByUIDInstanceID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by URL.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByURLStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104300101" : "ed0104300100")
        configData(withTaskID: .configFilterByURLStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content of filter by URL.
    /// - Parameters:
    ///   - content: 0~100 Characters.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByURLContent(_ content: String,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if content.utf16.count > 100 || !MKSwiftBleSDKAdopter.asciiString(content) {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        if content.isEmpty {
            configData(withTaskID: .configFilterByURLContent,
                       data: "ed01043100",
                       sucBlock: sucBlock,
                       failedBlock: failedBlock)
            return
        }
        var tempString = ""
        for asciiCode in content.utf16 {
            tempString += String(format: "%1lx", UInt(asciiCode))
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(content.utf16.count), byteLen: 1)
        let commandString = "ed010431" + lenString + tempString
        configData(withTaskID: .configFilterByURLContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by TLM.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByTLMStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104380101" : "ed0104380100")
        configData(withTaskID: .configFilterByTLMStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// TLM Version of filter by TLM.
    /// - Parameters:
    ///   - version: version
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByTLMVersion(_ version: MKAKSwiftFilterByTLMVersion,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        // null -> 00, _0 -> 01, _1 -> 02
        let versionString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(version.rawValue), byteLen: 1)
        let commandString = "ed01043901" + versionString
        configData(withTaskID: .configFilterByTLMVersion,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by BXP-iBeacon.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByBXPBeaconStatus(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104400101" : "ed0104400100")
        configData(withTaskID: .configFilterByBXPBeaconStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Major filter range of BXP-iBeacon.
    /// - Parameters:
    ///   - minValue: 0~65535(isOn=YES)
    ///   - maxValue: minValue~65535(isOn=YES)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByBXPBeaconMajor(minValue: Int,
                                                maxValue: Int,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        if minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed01044104" + minString + maxString
        configData(withTaskID: .configFilterByBXPBeaconMajor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Minor filter range of BXP-iBeacon.
    /// - Parameters:
    ///   - minValue: 0~65535(isOn=YES)
    ///   - maxValue: minValue~65535(isOn=YES)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByBXPBeaconMinor(minValue: Int,
                                                maxValue: Int,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        if minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed01044204" + minString + maxString
        configData(withTaskID: .configFilterByBXPBeaconMinor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// UUID status of filter by BXP-iBeacon.
    /// - Parameters:
    ///   - uuid: 0~16 Bytes.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByBXPBeaconUUID(_ uuid: String,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        if uuid.count > 32 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        if MKValidator.isValidString(uuid) {
            if !MKSwiftBleSDKAdopter.checkHexCharacter(uuid) || uuid.count % 2 != 0 {
                failedBlock(MKAKSwiftError.operation("Params error"))
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(uuid.count / 2), byteLen: 1)
        let commandString = "ed010443" + lenString + uuid
        configData(withTaskID: .configFilterByBXPBeaconUUID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The filter status of the BeaconX Pro-ACC device.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configBXPAccFilterStatus(_ isOn: Bool,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104500101" : "ed0104500100")
        configData(withTaskID: .configBXPAccFilterStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The filter status of the BeaconX Pro-T&H device.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configBXPTHFilterStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104580101" : "ed0104580100")
        configData(withTaskID: .configBXPTHFilterStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by BXP Device Info.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByBXPDeviceInfoStatus(_ isOn: Bool,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104600101" : "ed0104600100")
        configData(withTaskID: .configFilterByBXPDeviceInfoStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by BXP Button.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByBXPButtonStatus(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104680101" : "ed0104680100")
        configData(withTaskID: .configFilterByBXPButtonStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// BXP-Button type filter content.
    /// - Parameters:
    ///   - singlePress: Filter Single Press alarm message switch.
    ///   - doublePress: Filter Double Press alarm message switch
    ///   - longPress: Filter Long Press alarm message switch
    ///   - abnormalInactivity: Abnormal Inactivity
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByBXPButtonAlarmStatus(_ singlePress: Bool,
                                                      doublePress: Bool,
                                                      longPress: Bool,
                                                      abnormalInactivity: Bool,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed01046904"
            + (singlePress ? "01" : "00")
            + (doublePress ? "01" : "00")
            + (longPress ? "01" : "00")
            + (abnormalInactivity ? "01" : "00")
        configData(withTaskID: .configFilterByBXPButtonAlarmStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by BXP-T&S TagID.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByBXPTagIDStatus(_ isOn: Bool,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104700101" : "ed0104700100")
        configData(withTaskID: .configFilterByBXPTagIDStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Precise Match Tag ID.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configPreciseMatchTagIDStatus(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104710101" : "ed0104710100")
        configData(withTaskID: .configPreciseMatchTagIDStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Reverse Filter Tag ID.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configReverseFilterTagIDStatus(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104720101" : "ed0104720100")
        configData(withTaskID: .configReverseFilterTagIDStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filtered list of BXP-T&S TagID.
    /// - Parameters:
    ///   - tagIDList: You can set up to 10 filters.1-6 Bytes.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterBXPTagIDList(_ tagIDList: [String],
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if tagIDList.count > 10 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        var tagIDString = ""
        if MKValidator.isValidArray(tagIDList) {
            for tagID in tagIDList {
                if (tagID.count % 2 != 0) || !MKValidator.isValidString(tagID) || tagID.count > 12
                    || !MKSwiftBleSDKAdopter.checkHexCharacter(tagID) {
                    failedBlock(MKAKSwiftError.operation("Params error"))
                    return
                }
                let tempLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(tagID.count / 2), byteLen: 1)
                tagIDString += (tempLen + tagID)
            }
        }
        let dataLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(tagIDString.count / 2), byteLen: 1)
        let commandString = "ed010473" + dataLen + tagIDString
        configData(withTaskID: .configFilterBXPTagIDList,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by MK-Tof.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByTofStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104780101" : "ed0104780100")
        configData(withTaskID: .configFilterByTofStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filtered list of BXP-Tof.
    /// - Parameters:
    ///   - codeList: You can set up to 10 filters.1-2 Bytes.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterBXPTofList(_ codeList: [String],
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if codeList.count > 10 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        var codeString = ""
        if MKValidator.isValidArray(codeList) {
            for code in codeList {
                if (code.count % 2 != 0) || !MKValidator.isValidString(code) || code.count > 4
                    || !MKSwiftBleSDKAdopter.checkHexCharacter(code) {
                    failedBlock(MKAKSwiftError.operation("Params error"))
                    return
                }
                let tempLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(code.count / 2), byteLen: 1)
                codeString += (tempLen + code)
            }
        }
        let dataLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(codeString.count / 2), byteLen: 1)
        let commandString = "ed010479" + dataLen + codeString
        configData(withTaskID: .configFilterBXPTofList,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by MK-PIR.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByPirStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104800101" : "ed0104800100")
        configData(withTaskID: .configFilterByPirStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Detection Status of filter by MK-PIR.
    /// - Parameters:
    ///   - status: status
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByPirDetectionStatus(_ status: MKAKSwiftDetectionStatus,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(status.rawValue), byteLen: 1)
        let commandString = "ed01048101" + valueString
        configData(withTaskID: .configFilterByPirDetectionStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Sensor Sensitivity of filter by MK-PIR.
    /// - Parameters:
    ///   - sensitivity: status
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByPirSensorSensitivity(_ sensitivity: MKAKSwiftSensorSensitivity,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(sensitivity.rawValue), byteLen: 1)
        let commandString = "ed01048201" + valueString
        configData(withTaskID: .configFilterByPirSensorSensitivity,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Door status of filter by MK-PIR.
    /// - Parameters:
    ///   - status: status
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByPirDoorStatus(_ status: MKAKSwiftDoorStatus,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(status.rawValue), byteLen: 1)
        let commandString = "ed01048301" + valueString
        configData(withTaskID: .configFilterByPirDoorStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Delay response status of filter by MK-PIR.
    /// - Parameters:
    ///   - status: status
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByPirDelayResponseStatus(_ status: MKAKSwiftDelayResponseStatus,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(status.rawValue), byteLen: 1)
        let commandString = "ed01048401" + valueString
        configData(withTaskID: .configFilterByPirDelayResponseStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Major filter range of MK-PIR.
    /// - Parameters:
    ///   - minValue: 0~65535
    ///   - maxValue: minValue~65535
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByPirMajor(minValue: Int,
                                          maxValue: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed01048504" + minString + maxString
        configData(withTaskID: .configFilterByPirMajor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Minor filter range of MK-PIR.
    /// - Parameters:
    ///   - minValue: 0~65535
    ///   - maxValue: minValue~65535
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByPirMinor(minValue: Int,
                                          maxValue: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed01048604" + minString + maxString
        configData(withTaskID: .configFilterByPirMinor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by Nano Beacon Info.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByNanoBeaconStatus(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104900101" : "ed0104900100")
        configData(withTaskID: .configFilterByNanoBeaconStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Adv Type of filter by Nano Beacon.
    /// - Parameters:
    ///   - type: type
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByNanoBeaconAdvType(_ type: MKAKSwiftNanoBeaconAdvType,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let commandString = "ed01049101" + valueString
        configData(withTaskID: .configFilterByNanoBeaconAdvType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Trigger status of filter by Nano Beacon.
    /// - Parameters:
    ///   - status: status
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByNanoBeaconTriggerStatus(_ status: MKAKSwiftNanoBeaconTriggerStatus,
                                                         sucBlock: @escaping () -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(status.rawValue), byteLen: 1)
        let commandString = "ed01049201" + valueString
        configData(withTaskID: .configFilterByNanoBeaconTriggerStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by iBeacon data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configBeaconContent(_ contentProtocol: MKAKSwiftBeaconContentProtocol,
                                       sucBlock: @escaping () -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        let value = MKAKSwiftSDKDataAdopter.fetchBeaconContentString(contentProtocol)
        if value.isEmpty {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed0104d001" + value
        configData(withTaskID: .configBeaconContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by EddyStone-UID data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configUIDContent(_ contentProtocol: MKAKSwiftUIDContentProtocol,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        let value = MKAKSwiftSDKDataAdopter.fetchUIDContentString(contentProtocol)
        if value.isEmpty {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed0104d101" + value
        configData(withTaskID: .configUIDContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by EddyStone-URL data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configURLContent(_ contentProtocol: MKAKSwiftURLContentProtocol,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        let value = MKAKSwiftSDKDataAdopter.fetchURLContentString(contentProtocol)
        if value.isEmpty {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed0104d201" + value
        configData(withTaskID: .configURLContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by EddyStone-TLM data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configTLMContent(_ contentProtocol: MKAKSwiftTLMContentProtocol,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        let value = MKAKSwiftSDKDataAdopter.fetchTLMContentString(contentProtocol)
        if value.isEmpty {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed0104d301" + value
        configData(withTaskID: .configTLMContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by BXP-ACC data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configBXPACCContent(_ contentProtocol: MKAKSwiftBXPACCContentProtocol,
                                       sucBlock: @escaping () -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        let value = MKAKSwiftSDKDataAdopter.fetchBXPACCContentString(contentProtocol)
        if value.isEmpty {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed0104d401" + value
        configData(withTaskID: .configBXPACCContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by BXP-TH data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configBXPTHContent(_ contentProtocol: MKAKSwiftBXPTHContentProtocol,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        let value = MKAKSwiftSDKDataAdopter.fetchBXPTHContentString(contentProtocol)
        if value.isEmpty {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed0104d501" + value
        configData(withTaskID: .configBXPTHContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by BXP-Device Info data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configBXPDeviceInfoContent(_ contentProtocol: MKAKSwiftBXPDeviceInfoContentProtocol,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        let value = MKAKSwiftSDKDataAdopter.fetchBXPDeviceInfoContentString(contentProtocol)
        if value.isEmpty {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed0104d601" + value
        configData(withTaskID: .configBXPDeviceInfoContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by BXP-Tag data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configBXPTagContent(_ contentProtocol: MKAKSwiftBXPTagContentProtocol,
                                       sucBlock: @escaping () -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        let value = MKAKSwiftSDKDataAdopter.fetchBXPTagContentString(contentProtocol)
        if value.isEmpty {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed0104d702" + value
        configData(withTaskID: .configBXPTagContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by BXP-Tof data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configBXPTofContent(_ contentProtocol: MKAKSwiftBXPTofContentProtocol,
                                       sucBlock: @escaping () -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        let value = MKAKSwiftSDKDataAdopter.fetchBXPTofContentString(contentProtocol)
        if value.isEmpty {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed0104d901" + value
        configData(withTaskID: .configBXPTofContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by BXP-Pir data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configBXPPirContent(_ contentProtocol: MKAKSwiftBXPPirContentProtocol,
                                       sucBlock: @escaping () -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        let value = MKAKSwiftSDKDataAdopter.fetchBXPPirContentString(contentProtocol)
        if value.isEmpty {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed0104da02" + value
        configData(withTaskID: .configBXPPirContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by BXP-iBeacon data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configBXPBeaconContent(_ contentProtocol: MKAKSwiftBXPBeaconContentProtocol,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        let value = MKAKSwiftSDKDataAdopter.fetchBXPBeaconContentString(contentProtocol)
        if value.isEmpty {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed0104db01" + value
        configData(withTaskID: .configBXPBeaconContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by BXP-Button data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configBXPButtonContent(_ contentProtocol: MKAKSwiftBXPButtonContentProtocol,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        let value = MKAKSwiftSDKDataAdopter.fetchBXPButtonContentString(contentProtocol)
        if value.isEmpty {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed0104dc02" + value
        configData(withTaskID: .configBXPButtonContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by NanoBeacon data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configNanoBeaconContent(_ contentProtocol: MKAKSwiftNanoBeaconProtocol,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let value = MKAKSwiftSDKDataAdopter.fetchNanoBeaconContentString(contentProtocol)
        if value.isEmpty {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed0104dd01" + value
        configData(withTaskID: .configNanoBeaconContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by Other Type  Block Options data.
    /// - Parameters:
    ///   - options: options.Max:10
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configOtherBlockOptions(_ options: [MKAKSwiftOtherTypeBlockDataProtocol],
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        if options.count > 10 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        var string = ""
        for option in options {
            if !MKAKSwiftSDKDataAdopter.isConfirmOtherBlockProtocol(option) {
                failedBlock(MKAKSwiftError.operation("Params error"))
                return
            }
            let dataType = option.dataType
            let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(option.maxIndex), byteLen: 1)
            let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(option.minIndex), byteLen: 1)
            string = string + dataType + minString + maxString
        }
        let dataLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(string.count / 2), byteLen: 1)
        let commandString = "ed0104ef" + dataLen + string
        configData(withTaskID: .configOtherBlockOptions,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by Other.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByOtherStatus(_ isOn: Bool,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104f80101" : "ed0104f80100")
        configData(withTaskID: .configFilterByOtherStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Add logical relationships for up to three sets of filter conditions.
    /// - Parameters:
    ///   - relationship: relationship
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByOtherRelationship(_ relationship: MKAKSwiftFilterByOther,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        let type = MKSwiftBleSDKAdopter.fetchHexValue(UInt(relationship.rawValue), byteLen: 1)
        let commandString = "ed0104f901" + type
        configData(withTaskID: .configFilterByOtherRelationship,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Current filter conditions.
    /// - Parameters:
    ///   - conditions: conditions
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configFilterByOtherConditions(_ conditions: [MKAKSwiftBLEFilterRawDataProtocol],
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if conditions.count > 3 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        var dataContent = ""
        for rawFilter in conditions {
            guard let values = confirmRawFilterValues(rawFilter) else {
                failedBlock(MKAKSwiftError.operation("Params error"))
                return
            }
            let start = MKSwiftBleSDKAdopter.fetchHexValue(UInt(values.minIndex), byteLen: 1)
            let end = MKSwiftBleSDKAdopter.fetchHexValue(UInt(values.maxIndex), byteLen: 1)
            let content = values.dataType + start + end + rawFilter.rawData
            let tempLenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(content.count / 2), byteLen: 1)
            dataContent += (tempLenString + content)
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(dataContent.count / 2), byteLen: 1)
        let commandString = "ed0104fa" + lenString + dataContent
        configData(withTaskID: .configFilterByOtherConditions,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 设备 lorawan 信息设置

    /// Configure the region information of LoRaWAN.
    /// - Parameters:
    ///   - region: region
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configRegion(_ region: MKAKSwiftLoRaWANRegion,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed01050101" + MKAKSwiftSDKDataAdopter.lorawanRegionString(region)
        configData(withTaskID: .configRegion,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure LoRaWAN network access type.
    /// - Parameters:
    ///   - modem: modem
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configModem(_ modem: MKAKSwiftLoRaWANModem,
                               sucBlock: @escaping () -> Void,
                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (modem == .abp) ? "ed0105020101" : "ed0105020102"
        configData(withTaskID: .configModem,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the DEVEUI of LoRaWAN.
    /// - Parameters:
    ///   - devEUI: Hexadecimal characters, length must be 16.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configDEVEUI(_ devEUI: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if !MKValidator.isValidString(devEUI) || devEUI.count != 16
            || !MKSwiftBleSDKAdopter.checkHexCharacter(devEUI) {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01050308" + devEUI
        configData(withTaskID: .configDEVEUI,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the APPEUI of LoRaWAN.
    /// - Parameters:
    ///   - appEUI: Hexadecimal characters, length must be 16.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configAPPEUI(_ appEUI: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if !MKValidator.isValidString(appEUI) || appEUI.count != 16
            || !MKSwiftBleSDKAdopter.checkHexCharacter(appEUI) {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01050408" + appEUI
        configData(withTaskID: .configAPPEUI,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the APPKEY of LoRaWAN.
    /// - Parameters:
    ///   - appKey: Hexadecimal characters, length must be 32.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configAPPKEY(_ appKey: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if !MKValidator.isValidString(appKey) || appKey.count != 32
            || !MKSwiftBleSDKAdopter.checkHexCharacter(appKey) {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01050510" + appKey
        configData(withTaskID: .configAPPKEY,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the DEVADDR of LoRaWAN.
    /// - Parameters:
    ///   - devAddr: Hexadecimal characters, length must be 8.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configDEVADDR(_ devAddr: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if !MKValidator.isValidString(devAddr) || devAddr.count != 8
            || !MKSwiftBleSDKAdopter.checkHexCharacter(devAddr) {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01050604" + devAddr
        configData(withTaskID: .configDEVADDR,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the APPSKEY of LoRaWAN.
    /// - Parameters:
    ///   - appSkey: Hexadecimal characters, length must be 32.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configAPPSKEY(_ appSkey: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if !MKValidator.isValidString(appSkey) || appSkey.count != 32
            || !MKSwiftBleSDKAdopter.checkHexCharacter(appSkey) {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01050710" + appSkey
        configData(withTaskID: .configAPPSKEY,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the NWKSKEY of LoRaWAN.
    /// - Parameters:
    ///   - nwkSkey: Hexadecimal characters, length must be 32.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configNWKSKEY(_ nwkSkey: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if !MKValidator.isValidString(nwkSkey) || nwkSkey.count != 32
            || !MKSwiftBleSDKAdopter.checkHexCharacter(nwkSkey) {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01050810" + nwkSkey
        configData(withTaskID: .configNWKSKEY,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The ADR ACK LIMIT Of Lorawan.
    /// - Parameters:
    ///   - value: 1~255
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configLorawanADRACKLimit(_ value: Int,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if value < 1 || value > 255 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(value), byteLen: 1)
        let commandString = "ed01050a01" + valueString
        configData(withTaskID: .configLorawanADRACKLimit,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The ADR ACK DELAY Of Lorawan.
    /// - Parameters:
    ///   - value: 1~255
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configLorawanADRACKDelay(_ value: Int,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if value < 1 || value > 255 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(value), byteLen: 1)
        let commandString = "ed01050b01" + valueString
        configData(withTaskID: .configLorawanADRACKDelay,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the CH of LoRaWAN.It is only used for US915,AU915,CN470.
    /// - Parameters:
    ///   - chlValue: Minimum value of CH.0 ~ 95
    ///   - chhValue: Maximum value of CH. chlValue ~ 95
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configCHL(_ chlValue: Int,
                             CHH chhValue: Int,
                             sucBlock: @escaping () -> Void,
                             failedBlock: @escaping (Error) -> Void) {
        if chlValue < 0 || chlValue > 95 || chhValue < chlValue || chhValue > 95 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let lowValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(chlValue), byteLen: 1)
        let highValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(chhValue), byteLen: 1)
        let commandString = "ed01052002" + lowValue + highValue
        configData(withTaskID: .configCHValue,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the DR of LoRaWAN.It is only used for CN470, CN779, EU433, EU868,KR920, IN865, RU864.
    /// - Parameters:
    ///   - drValue: 0~5
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configDR(_ drValue: Int,
                            sucBlock: @escaping () -> Void,
                            failedBlock: @escaping (Error) -> Void) {
        if drValue < 0 || drValue > 5 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(drValue), byteLen: 1)
        let commandString = "ed01052101" + value
        configData(withTaskID: .configDRValue,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure LoRaWAN uplink data sending strategy.
    /// - Parameters:
    ///   - isOn: ADR is on.
    ///   - transmissions: 1/2
    ///   - DRL: When the ADR switch is off, the range is 0~6.
    ///   - DRH: When the ADR switch is off, the range is DRL~6
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configUplinkStrategy(_ isOn: Bool,
                                        transmissions: Int,
                                        DRL: Int,
                                        DRH: Int,
                                        sucBlock: @escaping () -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        if !isOn && (DRL < 0 || DRL > 6 || DRH < DRL || DRH > 6 || transmissions < 1 || transmissions > 2) {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let lowValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(DRL), byteLen: 1)
        let highValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(DRH), byteLen: 1)
        let transmissionsValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(transmissions), byteLen: 1)
        let commandString = "ed01052204" + (isOn ? "01" : "00") + transmissionsValue + lowValue + highValue
        configData(withTaskID: .configUplinkStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// It is only used for EU868,CN779, EU433 and RU864. Off: The uplink report interval will not be limit by region freqency. On:The uplink report interval will be limit by region freqency.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configDutyCycleStatus(_ isOn: Bool,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0105230101" : "ed0105230100")
        configData(withTaskID: .configDutyCycleStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Time Sync Interval.
    /// - Parameters:
    ///   - interval: 0h~255h.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configTimeSyncInterval(_ interval: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if interval < 0 || interval > 255 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed01054001" + value
        configData(withTaskID: .configTimeSyncInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Network Check Interval Of Lorawan.
    /// - Parameters:
    ///   - interval: 0h~255h.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configLorawanNetworkCheckInterval(_ interval: Int,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        if interval < 0 || interval > 255 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed01054101" + value
        configData(withTaskID: .configNetworkCheckInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Heartbeat Payload Type.
    /// - Parameters:
    ///   - type: type
    ///   - times: Max Retransmission Times.(1~4)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configHeartbeatPayloadWithMessageType(_ type: MKAKSwiftLoRaWANMessageType,
                                                         retransmissionTimes times: Int,
                                                         sucBlock: @escaping () -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055102" + typeValue + timeValue
        configData(withTaskID: .configHeartbeatPayload,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Low-Power Payload Type.
    /// - Parameters:
    ///   - type: type
    ///   - times: Max Retransmission Times.(1~4)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configLowPowerPayloadWithMessageType(_ type: MKAKSwiftLoRaWANMessageType,
                                                        retransmissionTimes times: Int,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055202" + typeValue + timeValue
        configData(withTaskID: .configLowPowerPayload,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Event Payload Type.
    /// - Parameters:
    ///   - type: type
    ///   - times: Max Retransmission Times.(1~4)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configEventPayloadWithMessageType(_ type: MKAKSwiftLoRaWANMessageType,
                                                     retransmissionTimes times: Int,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055402" + typeValue + timeValue
        configData(withTaskID: .configEventPayloadWithMessageType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Positioning Payload Type.
    /// - Parameters:
    ///   - type: type
    ///   - times: Max Retransmission Times.(1~4)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configPositioningPayloadWithMessageType(_ type: MKAKSwiftLoRaWANMessageType,
                                                           retransmissionTimes times: Int,
                                                           sucBlock: @escaping () -> Void,
                                                           failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055502" + typeValue + timeValue
        configData(withTaskID: .configPositioningPayload,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Shock Payload Type.
    /// - Parameters:
    ///   - type: type
    ///   - times: Max Retransmission Times.(1~4)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configShockPayloadWithMessageType(_ type: MKAKSwiftLoRaWANMessageType,
                                                     retransmissionTimes times: Int,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055702" + typeValue + timeValue
        configData(withTaskID: .configShockPayload,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Man Down Detection Payload Type.
    /// - Parameters:
    ///   - type: type
    ///   - times: Max Retransmission Times.(1~4)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configManDownDetectionPayloadWithMessageType(_ type: MKAKSwiftLoRaWANMessageType,
                                                                retransmissionTimes times: Int,
                                                                sucBlock: @escaping () -> Void,
                                                                failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055802" + typeValue + timeValue
        configData(withTaskID: .configManDownDetectionPayload,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 辅助功能

    /// Configure the Positioning Strategy Downlink For Position.
    /// - Parameters:
    ///   - strategy: strategy
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configDownlinkPositioningStrategy(_ strategy: MKAKSwiftPositioningStrategy,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(strategy.rawValue), byteLen: 1)
        let commandString = "ed01060001" + strategyString
        configData(withTaskID: .configDownlinkPositioningStrategyy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the state of the Shock detection switch.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configShockDetectionStatus(_ isOn: Bool,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0106100101" : "ed0106100100")
        configData(withTaskID: .configShockDetectionStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the Shock detection threshold.
    /// - Parameters:
    ///   - threshold: 10 x 10mg ~ 255 x 10mg
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configShockThresholds(_ threshold: Int,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        if threshold < 10 || threshold > 255 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let thresholdString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let commandString = "ed01061101" + thresholdString
        configData(withTaskID: .configShockThresholds,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the report interval of the Shock detection.
    /// - Parameters:
    ///   - interval: 3s~255s
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configShockDetectionReportInterval(_ interval: Int,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        if interval < 3 || interval > 255 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let intervalString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed01061201" + intervalString
        configData(withTaskID: .configShockDetectionReportInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Shock Timeout.
    /// - Parameters:
    ///   - interval: 1s~20s
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configShockTimeout(_ interval: Int,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 20 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let intervalString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed01061301" + intervalString
        configData(withTaskID: .configShockTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Man Down Detection.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configManDownDetectionStatus(_ isOn: Bool,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0106200101" : "ed0106200100")
        configData(withTaskID: .configManDownDetectionStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Idle Detection Timeout.
    /// - Parameters:
    ///   - interval: 1h~8760h
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configIdleDetectionTimeout(_ interval: Int,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 8760 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let intervalString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01062102" + intervalString
        configData(withTaskID: .configIdleDetectionTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Clear the idle state of the device.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configIdleStutasReset(sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .configIdleStutasReset,
                   data: "ed01062200",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 定位参数

    /// Bluetooth Fix Mechanism.
    /// - Parameters:
    ///   - priority: priority
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configBluetoothFixMechanism(_ priority: MKAKSwiftBluetoothFixMechanism,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let type = MKSwiftBleSDKAdopter.fetchHexValue(UInt(priority.rawValue), byteLen: 1)
        let commandString = "ed01082001" + type
        configData(withTaskID: .configBluetoothFixMechanism,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Positioning Timeout Of Ble.
    /// - Parameters:
    ///   - timeout: 1s~10s
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configBlePositioningTimeout(_ timeout: Int,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        if timeout < 1 || timeout > 10 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 1)
        let commandString = "ed01082101" + value
        configData(withTaskID: .configBlePositioningTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The number of MACs for Bluetooth positioning.
    /// - Parameters:
    ///   - number: 1~15
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configBlePositioningNumberOfMac(_ number: Int,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        if number < 1 || number > 15 {
            failedBlock(MKAKSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        let commandString = "ed01082201" + value
        configData(withTaskID: .configBlePositioningNumberOfMac,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Beacon Voltage Report in Bluetooth Fix.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_configBeaconVoltageReportInBleFixStatus(_ isOn: Bool,
                                                           sucBlock: @escaping () -> Void,
                                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0108230101" : "ed0108230100")
        configData(withTaskID: .configBeaconVoltageReportInBleFixStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }
}

// MARK: - Private method

private extension MKAKSwiftInterface {

    /// 下发写指令并处理设备返回结果
    static func configData(withTaskID taskID: MKAKSwiftTaskOperationID,
                           data: String,
                           sucBlock: (() -> Void)?,
                           failedBlock: @escaping (Error) -> Void) {
        let characteristic = MKAKSwiftCentralManager.shared.peripheral()?.mk_ak_custom
        MKAKSwiftCentralManager.shared.addTaskWithTaskID(taskID,
                                                         characteristic: characteristic,
                                                         commandData: data,
                                                         successBlock: { returnData in
            let result = returnData["result"] as? [String: Any]
            let successValue = result?["success"]
            var success = false
            if let flag = successValue as? Bool {
                success = flag
            } else if let flag = successValue as? NSNumber {
                success = flag.boolValue
            } else if let flag = successValue as? String {
                success = (flag == "1" || flag == "01" || flag.lowercased() == "true")
            }
            if !success {
                failedBlock(MKAKSwiftError.operation("Set params error"))
                return
            }
            sucBlock?()
        }, failureBlock: failedBlock)
    }

    /// 定时模式上报时间点指令内容（对应 OC `MKAKSDKDataAdopter fetchTimingModeReportingTimePoint:`）
    static func timingModeReportingTimePointString(_ dataList: [MKAKSwiftTimingModeReportingTimePointProtocol]) -> String {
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

    /// 分时段模式时间段设置指令内容（对应 OC `MKAKSDKDataAdopter fetchimeSegmentedModeTimePeriodSetting:`）
    static func timeSegmentedModeTimePeriodSettingString(_ dataList: [MKAKSwiftTimeSegmentedModeTimePeriodSettingProtocol]) -> String {
        if dataList.count > 3 {
            return ""
        }
        if dataList.isEmpty {
            return "00"
        }
        var resultString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(8 * dataList.count), byteLen: 1)
        for (index, data) in dataList.enumerated() {
            if data.startHour < 0 || data.startHour > 24 || data.startMinuteGear < 0 || data.startMinuteGear > 59 {
                return ""
            }
            if data.endHour < 0 || data.endHour > 24 || data.endMinuteGear < 0 || data.endMinuteGear > 59 {
                return ""
            }
            if data.interval < 30 || data.interval > 86400 {
                return ""
            }
            let startTimeValue = timeValue(withHour: data.startHour, minuteGear: data.startMinuteGear)
            let endTimeValue = timeValue(withHour: data.endHour, minuteGear: data.endMinuteGear)
            if startTimeValue > endTimeValue {
                return ""
            }
            if index > 0 {
                let previousData = dataList[index - 1]
                let preEndTimeValue = timeValue(withHour: previousData.endHour, minuteGear: previousData.endMinuteGear)
                if startTimeValue < preEndTimeValue {
                    return ""
                }
            }
            let startTimeString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(startTimeValue), byteLen: 2)
            let endTimeString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(endTimeValue), byteLen: 2)
            let intervalString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(data.interval), byteLen: 4)
            resultString += (startTimeString + endTimeString + intervalString)
        }
        return resultString
    }

    /// 时分转换为分钟数（24:00 记为 1440）
    static func timeValue(withHour hour: Int, minuteGear: Int) -> Int {
        if hour == 0 && minuteGear == 0 {
            return 0
        }
        if hour == 24 && minuteGear == 0 {
            return 1440
        }
        return 60 * hour + minuteGear
    }

    /// 校验 Other 过滤条件（对应 OC `MKAKSDKDataAdopter isConfirmRawFilterProtocol:`）
    /// - Returns: 规整后的 dataType、minIndex、maxIndex，校验失败返回 nil
    static func confirmRawFilterValues(_ rawFilter: MKAKSwiftBLEFilterRawDataProtocol) -> (dataType: String, minIndex: Int, maxIndex: Int)? {
        // 新需求，DataType 为空等同于 00
        let dataType = rawFilter.dataType.isEmpty ? "00" : rawFilter.dataType
        var minIndex = rawFilter.minIndex
        var maxIndex = rawFilter.maxIndex
        if dataType == "00" {
            minIndex = 0
            maxIndex = 0
        }
        if dataType.count != 2 || !MKSwiftBleSDKAdopter.checkHexCharacter(dataType) {
            return nil
        }
        let rawData = rawFilter.rawData
        if minIndex == 0 && maxIndex == 0 {
            if !MKValidator.isValidString(rawData) || rawData.count > 58
                || !MKSwiftBleSDKAdopter.checkHexCharacter(rawData) || (rawData.count % 2 != 0) {
                return nil
            }
            return (dataType, minIndex, maxIndex)
        }
        if minIndex < 0 || minIndex > 29 || maxIndex < 0 || maxIndex > 29 {
            return nil
        }
        if minIndex == 0 && maxIndex != 0 {
            return nil
        }
        if maxIndex < minIndex {
            return nil
        }
        if !MKValidator.isValidString(rawData) || rawData.count > 58
            || !MKSwiftBleSDKAdopter.checkHexCharacter(rawData) {
            return nil
        }
        let totalLen = (maxIndex - minIndex + 1) * 2
        if rawData.count != totalLen {
            return nil
        }
        return (dataType, minIndex, maxIndex)
    }
}
