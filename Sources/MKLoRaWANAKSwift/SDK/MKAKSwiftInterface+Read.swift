//
//  MKAKSwiftInterface+Read.swift
//  MKLoRaWANAKSwiftSDK
//
//  Created by aa on 2026/12/18.
//

import Foundation
@preconcurrency import CoreBluetooth

// MARK: - 读接口（对应 OC `MKAKInterface.h` 中的全部 `+ ak_readXxxWithSucBlock:failedBlock:`）

public extension MKAKSwiftInterface {

    // MARK: - Device Service Information

    /// Read product model
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readDeviceModel(sucBlock: @escaping (Any) -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        MKAKSwiftCentralManager.shared.addReadTaskWithTaskID(.readDeviceModel,
                                                             characteristic: MKAKSwiftCentralManager.shared.peripheral()?.mk_ak_deviceModel,
                                                             successBlock: { sucBlock($0) },
                                                             failureBlock: failedBlock)
    }

    /// Read device firmware information
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFirmware(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        MKAKSwiftCentralManager.shared.addReadTaskWithTaskID(.readFirmware,
                                                             characteristic: MKAKSwiftCentralManager.shared.peripheral()?.mk_ak_firmware,
                                                             successBlock: { sucBlock($0) },
                                                             failureBlock: failedBlock)
    }

    /// Read device hardware information
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readHardware(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        MKAKSwiftCentralManager.shared.addReadTaskWithTaskID(.readHardware,
                                                             characteristic: MKAKSwiftCentralManager.shared.peripheral()?.mk_ak_hardware,
                                                             successBlock: { sucBlock($0) },
                                                             failureBlock: failedBlock)
    }

    /// Read device software information
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readSoftware(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        MKAKSwiftCentralManager.shared.addReadTaskWithTaskID(.readSoftware,
                                                             characteristic: MKAKSwiftCentralManager.shared.peripheral()?.mk_ak_software,
                                                             successBlock: { sucBlock($0) },
                                                             failureBlock: failedBlock)
    }

    /// Read device manufacturer information
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readManufacturer(sucBlock: @escaping (Any) -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        MKAKSwiftCentralManager.shared.addReadTaskWithTaskID(.readManufacturer,
                                                             characteristic: MKAKSwiftCentralManager.shared.peripheral()?.mk_ak_manufacturer,
                                                             successBlock: { sucBlock($0) },
                                                             failureBlock: failedBlock)
    }

    // MARK: - System

    /// Read the mac address of the device.
    ///
    /// ```
    /// [
    ///   "macAddress": "AA:BB:CC:DD:EE:FF"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readMacAddress(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMacAddress,
                 cmdFlag: "0015",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the time zone of the device.
    ///
    /// ```
    /// [
    ///   "timeZone": -23       // UTC-11:30
    /// ]
    /// ```
    /// -24~28((The time zone is in units of 30 minutes, UTC-12:00~UTC+14:00))
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readTimeZone(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTimeZone,
                 cmdFlag: "0021",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Heartbeat Interval.
    ///
    /// ```
    /// [
    ///   "interval": "720"     //Unit:S.
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readHeartbeatInterval(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readHeartbeatInterval,
                 cmdFlag: "0022",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Indicator Settings.
    ///
    /// ```
    /// [
    ///   "lowPower": true,
    ///   "networkCheck": false,
    ///   "inFix": true,
    ///   "fixSuccessful": false,
    ///   "failToFix": true,
    ///   "broadcast": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readIndicatorSettings(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readIndicatorSettings,
                 cmdFlag: "0023",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Choice of how to powe on using magnets.
    ///
    /// ```
    /// [
    ///   "method": "0",     //"0": Multiple approaches  "1": Continuous approach
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readMagnetTurnOnMethod(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMagnetTurnOnMethod,
                 cmdFlag: "0024",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Hall Power Off Status.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readHallPowerOffStatus(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readHallPowerOffStatus,
                 cmdFlag: "0025",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Shutdown Payload Status.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readShutdownPayloadStatus(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readShutdownPayloadStatus,
                 cmdFlag: "0026",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read three-axis sensor wake-up conditions.
    ///
    /// ```
    /// [
    ///   "threshold": threshold,        //x 16mg
    ///   "duration": duration,          //x 10ms
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readThreeAxisWakeupConditions(sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readThreeAxisWakeupConditions,
                 cmdFlag: "0028",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read three-axis data motion detection judgment parameters.
    ///
    /// ```
    /// [
    ///   "threshold": threshold,        //x 2mg
    ///   "duration": duration,          //x 5ms
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readThreeAxisMotionParameters(sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readThreeAxisMotionParameters,
                 cmdFlag: "0029",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read 3-Axis Sensor Switch.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readThreeAxisSensorStatus(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readThreeAxisSensorStatus,
                 cmdFlag: "002b",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read battery voltage.
    ///
    /// ```
    /// [
    ///   "voltage": "3000",        //Unit:mV
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readBatteryVoltage(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBatteryVoltage,
                 cmdFlag: "0040",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the PCBA Status of the device.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readPCBAStatus(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPCBAStatus,
                 cmdFlag: "0041",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the Selftest Status of the device.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readSelftestStatus(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readSelftestStatus,
                 cmdFlag: "0042",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    // MARK: - Battery

    /// Current Cycle Battery Information.
    ///
    /// ```
    /// [
    ///   "workTimes": "65535",                    // Device working times. (Unit: s)
    ///   "advCount": "65535",                     // The number of Bluetooth broadcasts by the device.
    ///   "axisSleepTime": "65535",                // Three-axis sensor sleep time. (Unit: s)
    ///   "axisWakeupTimes": "65535",              // Three-axis sensor wake-up time. (Unit: s)
    ///   "lightSensorPower": "50000",             // Light sensor power consumption. (Unit: 0.001mAH)
    ///   "blePositionTimes": "65535",             // Bluetooth positioning time. (Unit: s)
    ///   "gpsPositionTimes": "65535",             // GPS positioning time. (Unit: s)
    ///   "powerIndicatorTime": "65535",           // Power indicator working time. (Unit: s)
    ///   "networkIndicatorTime": "65535",         // Network indicator working time. (Unit: s)
    ///   "locationIndicatorTime": "65535",        // Location indicator working time. (Unit: s)
    ///   "motionStaticUploadReportTime": "65535", // Motion static upload report count.
    ///   "motionMoveUploadReportTime": "65535",   // Motion move upload report count.
    ///   "loraSendCount": "10000",                // Number of LoRaWAN transmissions.
    ///   "loraPowerConsumption": "50000",         // Power consumption of LoRaWAN sending and receiving data. (Unit: mAS)
    ///   "batteryPower": "33500"                  // Total battery power consumption. (Unit: 0.001mAH)
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readBatteryInformation(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBatteryInformation,
                 cmdFlag: "0101",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Last Cycle Battery Information.
    ///
    /// ```
    /// [
    ///   "workTimes": "65535",                    // Device working times. (Unit: s)
    ///   "advCount": "65535",                     // The number of Bluetooth broadcasts by the device.
    ///   "axisSleepTime": "65535",                // Three-axis sensor sleep time. (Unit: s)
    ///   "axisWakeupTimes": "65535",              // Three-axis sensor wake-up time. (Unit: s)
    ///   "lightSensorPower": "50000",             // Light sensor power consumption. (Unit: 0.001mAH)
    ///   "blePositionTimes": "65535",             // Bluetooth positioning time. (Unit: s)
    ///   "gpsPositionTimes": "65535",             // GPS positioning time. (Unit: s)
    ///   "powerIndicatorTime": "65535",           // Power indicator working time. (Unit: s)
    ///   "networkIndicatorTime": "65535",         // Network indicator working time. (Unit: s)
    ///   "locationIndicatorTime": "65535",        // Location indicator working time. (Unit: s)
    ///   "motionStaticUploadReportTime": "65535", // Motion static upload report count.
    ///   "motionMoveUploadReportTime": "65535",   // Motion move upload report count.
    ///   "loraSendCount": "10000",                // Number of LoRaWAN transmissions.
    ///   "loraPowerConsumption": "50000",         // Power consumption of LoRaWAN sending and receiving data. (Unit: mAS)
    ///   "batteryPower": "33500"                  // Total battery power consumption. (Unit: 0.001mAH)
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readLastCycleBatteryInformation(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLastCycleBatteryInformation,
                 cmdFlag: "0102",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// All Cycles Battery Information.
    ///
    /// ```
    /// [
    ///   "workTimes": "65535",                    // Device working times. (Unit: s)
    ///   "advCount": "65535",                     // The number of Bluetooth broadcasts by the device.
    ///   "axisSleepTime": "65535",                // Three-axis sensor sleep time. (Unit: s)
    ///   "axisWakeupTimes": "65535",              // Three-axis sensor wake-up time. (Unit: s)
    ///   "lightSensorPower": "50000",             // Light sensor power consumption. (Unit: 0.001mAH)
    ///   "blePositionTimes": "65535",             // Bluetooth positioning time. (Unit: s)
    ///   "gpsPositionTimes": "65535",             // GPS positioning time. (Unit: s)
    ///   "powerIndicatorTime": "65535",           // Power indicator working time. (Unit: s)
    ///   "networkIndicatorTime": "65535",         // Network indicator working time. (Unit: s)
    ///   "locationIndicatorTime": "65535",        // Location indicator working time. (Unit: s)
    ///   "motionStaticUploadReportTime": "65535", // Motion static upload report count.
    ///   "motionMoveUploadReportTime": "65535",   // Motion move upload report count.
    ///   "loraSendCount": "10000",                // Number of LoRaWAN transmissions.
    ///   "loraPowerConsumption": "50000",         // Power consumption of LoRaWAN sending and receiving data. (Unit: mAS)
    ///   "batteryPower": "33500"                  // Total battery power consumption. (Unit: 0.001mAH)
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readAllCycleBatteryInformation(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readAllCycleBatteryInformation,
                 cmdFlag: "0103",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Whether to trigger a heartbeat when the device is low on battery.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readLowPowerPayloadStatus(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerPayloadStatus,
                 cmdFlag: "0106",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Low power information packet reporting interval in low power state.
    ///
    /// ```
    /// [
    ///   "interval": "30",  //Unit:x30mins
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readLowPowerPayloadInterval(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerPayloadInterval,
                 cmdFlag: "0107",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Low Power LoRa Voltage Threshold.
    ///
    /// ```
    /// [
    ///   "threshold": "58",  //Unit:0.05v   58=2.9v
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readLowPowerLoRaVoltageThreshold(sucBlock: @escaping (Any) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerLoRaVoltageThreshold,
                 cmdFlag: "010a",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Low Power LoRa Min. Sample Interval.
    ///
    /// ```
    /// [
    ///   "interval": "60",  //Unit:mins
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readLowPowerLoRaMinSampleInterval(sucBlock: @escaping (Any) -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerLoRaMinSampleInterval,
                 cmdFlag: "010b",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Low Power LoRa Sample Times.
    ///
    /// ```
    /// [
    ///   "times": "10",  //Unit:times
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readLowPowerLoRaSampleTimes(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerLoRaSampleTimes,
                 cmdFlag: "010c",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    // MARK: - 蓝牙相关参数

    /// Is a password required when the device is connected.
    ///
    /// ```
    /// [
    ///   "need": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readConnectationNeedPassword(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readConnectationNeedPassword,
                 cmdFlag: "0200",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// When the connected device requires a password, read the current connection password.
    ///
    /// ```
    /// [
    ///   "password": "xxxxxxxxx"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readPassword(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPassword,
                 cmdFlag: "0201",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the broadcast timeout time in Bluetooth configuration mode.
    ///
    /// ```
    /// [
    ///   "timeout": "10"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readBroadcastTimeout(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBroadcastTimeout,
                 cmdFlag: "0202",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Beacon status.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readBeaconStatus(sucBlock: @escaping (Any) -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBeaconStatus,
                 cmdFlag: "0203",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the adv interval of the device.
    ///
    /// ```
    /// [
    ///   "interval": "10", //Unit:100ms
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readAdvInterval(sucBlock: @escaping (Any) -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readAdvInterval,
                 cmdFlag: "0204",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the txPower of device.
    ///
    /// ```
    /// [
    ///   "txPower": "0dBm"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readTxPower(sucBlock: @escaping (Any) -> Void,
                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTxPower,
                 cmdFlag: "0205",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the broadcast name of the device.
    ///
    /// ```
    /// [
    ///   "deviceName": "MOKO"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readDeviceName(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readDeviceName,
                 cmdFlag: "0206",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    // MARK: - 模式相关参数

    /// Read the working mode of the device.
    ///
    /// ```
    /// [
    ///   "mode": "2"
    /// ]
    /// ```
    /// 0：Standby mode
    /// 1：Timing mode
    /// 2：Periodic mode
    /// 3：Motion Mode
    /// 4: Time-Segmented Mode
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readWorkMode(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readWorkMode,
                 cmdFlag: "0300",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Standby Mode positioning strategy.
    ///
    /// ```
    /// [
    ///   "strategy": 1
    /// ]
    /// ```
    /// 0: BLE
    /// 1: LoRa TDOA
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readStandbyModePositioningStrategy(sucBlock: @escaping (Any) -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readStandbyModePositioningStrategy,
                 cmdFlag: "0310",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Periodic Mode positioning strategy.
    ///
    /// ```
    /// [
    ///   "strategy": 1
    /// ]
    /// ```
    /// 0: BLE
    /// 1: LoRa TDOA
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readPeriodicModePositioningStrategy(sucBlock: @escaping (Any) -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPeriodicModePositioningStrategy,
                 cmdFlag: "0320",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Periodic Mode reporting interval.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readPeriodicModeReportInterval(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPeriodicModeReportInterval,
                 cmdFlag: "0321",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Timing Mode positioning strategy.
    ///
    /// ```
    /// [
    ///   "strategy": 1
    /// ]
    /// ```
    /// 0: BLE
    /// 1: LoRa TDOA
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readTimingModePositioningStrategy(sucBlock: @escaping (Any) -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTimingModePositioningStrategy,
                 cmdFlag: "0330",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Timing Mode Reporting Time Point.
    ///
    /// ```
    /// [
    ///   [
    ///     "hour": 0,
    ///     "minuteGear": 0
    ///   ],
    ///   [
    ///     "hour": 0,
    ///     "minuteGear": 1
    ///   ]
    /// ]
    /// ```
    /// hour: 0~23, minuteGear: 0-59
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readTimingModeReportingTimePoint(sucBlock: @escaping (Any) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTimingModeReportingTimePoint,
                 cmdFlag: "0331",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Notify Event On Start.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readMotionModeEventsNotifyEventOnStart(sucBlock: @escaping (Any) -> Void,
                                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeEventsNotifyEventOnStart,
                 cmdFlag: "0340",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Fix On Start.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readMotionModeEventsFixOnStart(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeEventsFixOnStart,
                 cmdFlag: "0341",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Pos-Strategy On Start.
    ///
    /// ```
    /// [
    ///   "strategy": 1
    /// ]
    /// ```
    /// 0: BLE
    /// 1: LoRa TDOA
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readMotionModePosStrategyOnStart(sucBlock: @escaping (Any) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModePosStrategyOnStart,
                 cmdFlag: "0342",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Number Of Fix On Start.
    ///
    /// ```
    /// [
    ///   "number": "1"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readMotionModeNumberOfFixOnStart(sucBlock: @escaping (Any) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeNumberOfFixOnStart,
                 cmdFlag: "0343",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Notify Event In Trip.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readMotionModeEventsNotifyEventInTrip(sucBlock: @escaping (Any) -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeEventsNotifyEventInTrip,
                 cmdFlag: "0350",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Fix In Trip.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readMotionModeEventsFixInTrip(sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeEventsFixInTrip,
                 cmdFlag: "0351",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Pos-Strategy In Trip.
    ///
    /// ```
    /// [
    ///   "strategy": 1
    /// ]
    /// ```
    /// 0: BLE
    /// 1: LoRa TDOA
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readMotionModePosStrategyInTrip(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModePosStrategyInTrip,
                 cmdFlag: "0352",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Report Interval In Trip.
    ///
    /// ```
    /// [
    ///   "interval": "5"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readMotionModeReportIntervalInTrip(sucBlock: @escaping (Any) -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeReportIntervalInTrip,
                 cmdFlag: "0353",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Notify Event On End.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readMotionModeEventsNotifyEventOnEnd(sucBlock: @escaping (Any) -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeEventsNotifyEventOnEnd,
                 cmdFlag: "0360",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Fix On End.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readMotionModeEventsFixOnEnd(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeEventsFixOnEnd,
                 cmdFlag: "0361",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Pos-Strategy On End.
    ///
    /// ```
    /// [
    ///   "strategy": 1
    /// ]
    /// ```
    /// 0: BLE
    /// 1: LoRa TDOA
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readMotionModePosStrategyOnEnd(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModePosStrategyOnEnd,
                 cmdFlag: "0362",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Report Interval On End.
    ///
    /// ```
    /// [
    ///   "interval": "120"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readMotionModeReportIntervalOnEnd(sucBlock: @escaping (Any) -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeReportIntervalOnEnd,
                 cmdFlag: "0363",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Number Of Fix On End.
    ///
    /// ```
    /// [
    ///   "number": "1"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readMotionModeNumberOfFixOnEnd(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeNumberOfFixOnEnd,
                 cmdFlag: "0364",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Trip End Timeout.(Unit:10s)
    ///
    /// ```
    /// [
    ///   "time": "5"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readMotionModeTripEndTimeout(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeTripEndTimeout,
                 cmdFlag: "0365",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Fix On Stationary State.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readMotionModeEventsFixOnStationaryState(sucBlock: @escaping (Any) -> Void,
                                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeEventsFixOnStationaryState,
                 cmdFlag: "0370",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Pos-Strategy On Stationary.
    ///
    /// ```
    /// [
    ///   "strategy": 1
    /// ]
    /// ```
    /// 0: BLE
    /// 1: LoRa TDOA
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readPosStrategyOnStationary(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPosStrategyOnStationary,
                 cmdFlag: "0371",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Report Interval On Stationary.
    ///
    /// ```
    /// [
    ///   "interval": "120"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readReportIntervalOnStationary(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readReportIntervalOnStationary,
                 cmdFlag: "0372",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Time-Segmented Mode Positioning Strategy.
    ///
    /// ```
    /// [
    ///   "strategy": 1
    /// ]
    /// ```
    /// 0: BLE
    /// 1: LoRa TDOA
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readTimeSegmentedModeStrategy(sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTimeSegmentedModeStrategy,
                 cmdFlag: "0380",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Time-Segmented Mode Time Period Setting.
    ///
    /// ```
    /// [
    ///   "startHour": 0,
    ///   "startMinuteGear": 0,
    ///   "endHour": 1,
    ///   "endMinuteGear": 1,
    ///   "reportInterval": "50",   // Report Interval. Unit:s
    /// ]
    /// ```
    /// startHour: 0~23, startMinuteGear: 0-59, endHour: 0~23, endMinuteGear: 0-59
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readTimeSegmentedModeTimePeriodSetting(sucBlock: @escaping (Any) -> Void,
                                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTimeSegmentedModeTimePeriodSetting,
                 cmdFlag: "0381",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    // MARK: - 蓝牙扫描过滤参数

    /// Read the Scanning Type/PHY.
    ///
    /// ```
    /// [
    ///   "phyType": "0",            //0: 1M PHY (BLE 4.x)  1: 1M PHY (BLE 5)  2: 1M PHY (BLE 4.x + BLE 5)  3: Coded PHY(BLE 5)
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readScanningPHYType(sucBlock: @escaping (Any) -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readScanningPHYType,
                 cmdFlag: "0400",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// The device will uplink valid ADV data with RSSI no less than xx dBm.
    ///
    /// ```
    /// [
    ///   "rssi": "-127"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readRssiFilterValue(sucBlock: @escaping (Any) -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readRssiFilterValue,
                 cmdFlag: "0401",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Broadcast content filtering logic.
    ///
    /// ```
    /// [
    ///   "relationship": "4"
    /// ]
    /// ```
    /// "0": Null, "1": MAC, "2": ADV Name, "3": Raw Data,
    /// "4": ADV Name & Raw Data, "5": MAC & ADV Name & Raw Data,
    /// "6": ADV Name | Raw Data
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterRelationship(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterRelationship,
                 cmdFlag: "0402",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read switch status of filtered device types.
    ///
    /// ```
    /// [
    ///   "other": true,
    ///   "iBeacon": true,
    ///   "uid": true,
    ///   "url": true,
    ///   "tlm": true,
    ///   "bxp_acc": true,
    ///   "bxp_th": true,
    ///   "bxp_ts": true,
    ///   "bxp_deviceInfo": true,
    ///   "bxp_button": true,
    ///   "bxp_pir": true,
    ///   "bxp_tof": true,
    ///   "bxp_beacon": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterTypeStatus(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterTypeStatus,
                 cmdFlag: "0403",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// A switch to accurately filter Mac addresses.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByMacPreciseMatch(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByMacPreciseMatch,
                 cmdFlag: "0410",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch for reverse filtering of MAC addresses.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByMacReverseFilter(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByMacReverseFilter,
                 cmdFlag: "0411",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Filtered list of mac addresses.
    ///
    /// ```
    /// [
    ///   "macList": [
    ///     "aabb",
    ///     "aabbccdd",
    ///     "ddeeff"
    ///   ]
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterMACAddressList(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterMACAddressList,
                 cmdFlag: "0412",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// A switch to accurately filter Adv Name.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByAdvNamePreciseMatch(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByAdvNamePreciseMatch,
                 cmdFlag: "0418",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch for reverse filtering of Adv Name.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByAdvNameReverseFilter(sucBlock: @escaping (Any) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByAdvNameReverseFilter,
                 cmdFlag: "0419",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Filtered list of adv name.
    ///
    /// ```
    /// [
    ///   "nameList": [
    ///     "moko",
    ///     "LW004-PB",
    ///     "asdf"
    ///   ]
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterAdvNameList(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        MKAKSwiftCentralManager.shared.addTaskWithTaskID(.readFilterAdvNameList,
                                                         characteristic: MKAKSwiftCentralManager.shared.peripheral()?.mk_ak_custom,
                                                         commandData: "ee00041a00",
                                                         successBlock: { returnData in
            let contentList = (returnData["result"] as? [Data]) ?? []
            let advList = MKAKSwiftSDKDataAdopter.parseFilterAdvNameList(contentList)
            let resultDic: [String: Any] = [
                "msg": "success",
                "code": "1",
                "result": [
                    "nameList": advList,
                ],
            ]
            sucBlock(resultDic)
        }, failureBlock: failedBlock)
    }

    /// Switch status of filter by iBeacon.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByBeaconStatus(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBeaconStatus,
                 cmdFlag: "0420",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Major filter range of iBeacon.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    ///   "minValue": "00",         //isOn=YES
    ///   "maxValue": "11",         //isOn=YES
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByBeaconMajorRange(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBeaconMajorRange,
                 cmdFlag: "0421",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Minor filter range of iBeacon.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    ///   "minValue": "00",         //isOn=YES
    ///   "maxValue": "11",         //isOn=YES
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByBeaconMinorRange(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBeaconMinorRange,
                 cmdFlag: "0422",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// UUID status of filter by iBeacon.
    ///
    /// ```
    /// [
    ///   "uuid": "xx"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByBeaconUUID(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBeaconUUID,
                 cmdFlag: "0423",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch status of filter by UID.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByUIDStatus(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByUIDStatus,
                 cmdFlag: "0428",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Namespace ID of filter by UID.
    ///
    /// ```
    /// [
    ///   "namespaceID": "aabb"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByUIDNamespaceID(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByUIDNamespaceID,
                 cmdFlag: "0429",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Instance ID of filter by UID.
    ///
    /// ```
    /// [
    ///   "instanceID": "aabb"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByUIDInstanceID(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByUIDInstanceID,
                 cmdFlag: "042a",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch status of filter by URL.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByURLStatus(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByURLStatus,
                 cmdFlag: "0430",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content of filter by URL.
    ///
    /// ```
    /// [
    ///   "url": "moko.com"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByURLContent(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByURLContent,
                 cmdFlag: "0431",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch status of filter by TLM.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByTLMStatus(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByTLMStatus,
                 cmdFlag: "0438",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// TLM Version of filter by TLM.
    ///
    /// ```
    /// [
    ///   "version": "0",       //"0":Null(Do not filter data)  "1":Unencrypted TLM data. "2":Encrypted TLM data.
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByTLMVersion(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByTLMVersion,
                 cmdFlag: "0439",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch status of filter by BXP-iBeacon.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByBXPBeaconStatus(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBXPBeaconStatus,
                 cmdFlag: "0440",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Major filter range of BXP-iBeacon.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    ///   "minValue": "00",         //isOn=YES
    ///   "maxValue": "11",         //isOn=YES
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByBXPBeaconMajorRange(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBXPBeaconMajorRange,
                 cmdFlag: "0441",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Minor filter range of BXP-iBeacon.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    ///   "minValue": "00",         //isOn=YES
    ///   "maxValue": "11",         //isOn=YES
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByBXPBeaconMinorRange(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBXPBeaconMinorRange,
                 cmdFlag: "0442",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// UUID status of filter by BXP-iBeacon.
    ///
    /// ```
    /// [
    ///   "uuid": "xx"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByBXPBeaconUUID(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBXPBeaconUUID,
                 cmdFlag: "0443",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the filter status of the BeaconX Pro-ACC device.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readBXPAccFilterStatus(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPAccFilterStatus,
                 cmdFlag: "0450",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the filter status of the BeaconX Pro-T&H device.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readBXPTHFilterStatus(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPTHFilterStatus,
                 cmdFlag: "0458",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the filter status of the BXP Device Info.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByBXPDeviceInfoStatus(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPDeviceInfoFilterStatus,
                 cmdFlag: "0460",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the filter status of the BXP Button Info.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readBXPButtonFilterStatus(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPButtonFilterStatus,
                 cmdFlag: "0468",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the Alarm Filter status of the BXP Button Info.
    ///
    /// ```
    /// [
    ///   "singlePresse": true,
    ///   "doublePresse": true,
    ///   "longPresse": true,
    ///   "abnormal": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readBXPButtonAlarmFilterStatus(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPButtonAlarmFilterStatus,
                 cmdFlag: "0469",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch status of filter by BXP-T&S.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByBXPTagIDStatus(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBXPTagIDStatus,
                 cmdFlag: "0470",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Precise Match Tag ID.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readPreciseMatchTagIDStatus(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPreciseMatchTagIDStatus,
                 cmdFlag: "0471",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Reverse Filter Tag ID.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readReverseFilterTagIDStatus(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readReverseFilterTagIDStatus,
                 cmdFlag: "0472",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Filtered list of BXP-T&S TagID addresses.
    ///
    /// ```
    /// [
    ///   "tagIDList": [
    ///     "aabb",
    ///     "aabbccdd",
    ///     "ddeeff"
    ///   ]
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterBXPTagIDList(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterBXPTagIDList,
                 cmdFlag: "0473",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// BXP-TOF equipment filter switch.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterBXPTofStatus(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterBXPTofStatus,
                 cmdFlag: "0478",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// BXP-TOF equipment filter MFG code.
    ///
    /// ```
    /// [
    ///   "codeList": ["AABB", "CCDD"]
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterBXPTofMfgCodeList(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterBXPTofMfgCodeList,
                 cmdFlag: "0479",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch status of filter by MK-PIR.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByPirStatus(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByPirStatus,
                 cmdFlag: "0480",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Detection Status of filter by MK-PIR.
    ///
    /// ```
    /// [
    ///   "status": "0",            //0: No motion detected  1:Motion detected   2:All
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByPirDetectionStatus(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByPirDetectionStatus,
                 cmdFlag: "0481",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Sensor Sensitivity of filter by MK-PIR.
    ///
    /// ```
    /// [
    ///   "sensitivity": "0",       //0:Low 1:Medium 2:High 3:All
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByPirSensorSensitivity(sucBlock: @escaping (Any) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByPirSensorSensitivity,
                 cmdFlag: "0482",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Door status of filter by MK-PIR.
    ///
    /// ```
    /// [
    ///   "status": "0",            //0:Close  1:Open  2:All
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByPirDoorStatus(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByPirDoorStatus,
                 cmdFlag: "0483",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Delay response status of filter by MK-PIR.
    ///
    /// ```
    /// [
    ///   "status": "0",            //0:Low delay  1:Medium delay  2:High delay  3:All
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByPirDelayResponseStatus(sucBlock: @escaping (Any) -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByPirDelayResponseStatus,
                 cmdFlag: "0484",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Major filter range of MK-PIR.
    ///
    /// ```
    /// [
    ///   "minValue": "00",
    ///   "maxValue": "11",
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByPirMajorRange(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByPirMajorRange,
                 cmdFlag: "0485",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Minor filter range of MK-PIR.
    ///
    /// ```
    /// [
    ///   "minValue": "00",
    ///   "maxValue": "11",
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByPirMinorRange(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByPirMinorRange,
                 cmdFlag: "0486",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch status of filter by Nano Beacon Info.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByNanoBeaconStatus(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByNanoBeaconStatus,
                 cmdFlag: "0490",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Adv type of filter by Nano Beacon.
    ///
    /// ```
    /// [
    ///   "type": "0",  //"0": All  "1": Normal Adv Type  "2": Trigger Adv Type
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByNanoBeaconAdvType(sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByNanoBeaconAdvType,
                 cmdFlag: "0491",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Trigger status of filter by Nano Beacon.
    ///
    /// ```
    /// [
    ///   "status": "0",    //"0": All  "1": No Alarm  "2": Cut-off Alarm  "3": Button Alarm  "4": Button Alarm and Cut-off Alarm
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByNanoBeaconTriggerStatus(sucBlock: @escaping (Any) -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByNanoBeaconTriggerStatus,
                 cmdFlag: "0492",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by iBeacon data.
    ///
    /// ```
    /// [
    ///   "uuid": true,
    ///   "major": false,
    ///   "minor": false,
    ///   "measured": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readBeaconContent(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBeaconContent,
                 cmdFlag: "04d0",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by EddyStone-UID data.
    ///
    /// ```
    /// [
    ///   "measured": true,
    ///   "namespaceID": true,
    ///   "instanceID": false,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readUIDContent(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readUIDContent,
                 cmdFlag: "04d1",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by EddyStone-URL data.
    ///
    /// ```
    /// [
    ///   "measured": true,
    ///   "url": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readURLContent(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readURLContent,
                 cmdFlag: "04d2",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by EddyStone-TLM data.
    ///
    /// ```
    /// [
    ///   "version": false,
    ///   "battery": false,
    ///   "temperature": true,
    ///   "ADV_CNT": true,
    ///   "SEC_CNT": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readTLMContent(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTLMContent,
                 cmdFlag: "04d3",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by BXP-ACC data.
    ///
    /// ```
    /// [
    ///   "txPower": true,
    ///   "rangingData": false,
    ///   "advInterval": false,
    ///   "sampleRate": true,
    ///   "fullScale": true,
    ///   "motionThreshold": false,
    ///   "axisData": true,
    ///   "battery": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readBXPACCContent(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPACCContent,
                 cmdFlag: "04d4",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by BXP-TH data.
    ///
    /// ```
    /// [
    ///   "txPower": true,
    ///   "rangingData": false,
    ///   "advInterval": false,
    ///   "temperature": true,
    ///   "humidity": true,
    ///   "battery": false,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readBXPTHContent(sucBlock: @escaping (Any) -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPTHContent,
                 cmdFlag: "04d5",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by BXP-deviceInfo data.
    ///
    /// ```
    /// [
    ///   "txPower": true,
    ///   "rangingData": false,
    ///   "advInterval": false,
    ///   "battery": true,
    ///   "deviceProperty": true,
    ///   "switchStatus": false,
    ///   "firmwareVersion": true,
    ///   "deviceName": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readBXPDeviceInfoContent(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPDeviceInfoContent,
                 cmdFlag: "04d6",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by BXP-Tag data.
    ///
    /// ```
    /// [
    ///   "sensorStatus": true,
    ///   "hallCount": true,
    ///   "motionCount": true,
    ///   "axisData": true,
    ///   "temperature": true,
    ///   "humidity": true,
    ///   "battery": true,
    ///   "tagID": true,
    ///   "deviceName": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readBXPTagContent(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPTagContent,
                 cmdFlag: "04d7",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by BXP-Tof data.
    ///
    /// ```
    /// [
    ///   "mfg": true,
    ///   "beacon": true,
    ///   "battery": true,
    ///   "ranging": true,
    ///   "user": true,
    ///   "subType": false,
    ///   "deviceName": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readBXPTofContent(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPTofContent,
                 cmdFlag: "04d9",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by BXP-Pir data.
    ///
    /// ```
    /// [
    ///   "pirDelayResponse": true,
    ///   "doorStatus": true,
    ///   "sensorSensitivity": true,
    ///   "sensorDetection": true,
    ///   "battery": true,
    ///   "major": false,
    ///   "minor": true,
    ///   "rssi1m": true,
    ///   "deviceName": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readBXPPirContent(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPPirContent,
                 cmdFlag: "04da",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by BXP-iBeacon data.
    ///
    /// ```
    /// [
    ///   "uuid": true,
    ///   "major": false,
    ///   "minor": false,
    ///   "measured": true,
    ///   "txPower": true,
    ///   "advInterval": false,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readBXPBeaconContent(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPBeaconContent,
                 cmdFlag: "04db",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by BXP-Button data.
    ///
    /// ```
    /// [
    ///   "frameType": true,
    ///   "statusFlag": true,
    ///   "triggerCount": true,
    ///   "deviceID": true,
    ///   "firmwareType": firmwareType,
    ///   "deviceName": true,
    ///   "fullScale": true,
    ///   "motionThreshold": true,
    ///   "axisData": true,
    ///   "temperature": true,
    ///   "rangingData": true,
    ///   "battery": true,
    ///   "txPower": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readBXPButtonContent(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPButtonContent,
                 cmdFlag: "04dc",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by NanoBeacon data.
    ///
    /// ```
    /// [
    ///   "mfgID": true,
    ///   "advType": true,
    ///   "voltage": true,
    ///   "temperature": true,
    ///   "secCnt": true,
    ///   "triggerStatus": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readNanoBeaconContent(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readNanoBeaconContent,
                 cmdFlag: "04dd",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by Other Type  Block Options data.
    ///
    /// ```
    /// [
    ///   "optionList": [
    ///     [
    ///       "type": "00",
    ///       "start": "0",
    ///       "end": "3",
    ///     ],
    ///     [
    ///       "type": "03",
    ///       "start": "1",
    ///       "end": "2",
    ///     ]
    ///   ]
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readOtherBlockOptions(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readOtherBlockOptions,
                 cmdFlag: "04ef",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch status of filter by Other.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByOtherStatus(sucBlock: @escaping (Any) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByOtherStatus,
                 cmdFlag: "04f8",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Add logical relationships for up to three sets of filter conditions.
    ///
    /// ```
    /// [
    ///   "relationship": "0",
    /// ]
    /// ```
    /// 0:A  1:A & B  2:A | B  3:A & B & C  4:(A & B) | C  5:A | B | C
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByOtherRelationship(sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByOtherRelationship,
                 cmdFlag: "04f9",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Current filter.
    ///
    /// ```
    /// [
    ///   "conditionList": [
    ///     [
    ///       "type": "00",
    ///       "start": "0",
    ///       "end": "3",
    ///       "data": "001122"
    ///     ],
    ///     [
    ///       "type": "03",
    ///       "start": "1",
    ///       "end": "2",
    ///       "data": "0011"
    ///     ]
    ///   ]
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readFilterByOtherConditions(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByOtherConditions,
                 cmdFlag: "04fa",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    // MARK: - LoRaWAN

    /// Read the current network status of LoRaWAN.
    ///
    /// ```
    /// 0: Connecting
    /// 1: OTAA network access or ABP mode.
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readLorawanNetworkStatus(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanNetworkStatus,
                 cmdFlag: "0500",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the region information of LoRaWAN.
    ///
    /// ```
    /// 0: AS923
    /// 1: AU915
    /// 2: CN470
    /// 3: CN779
    /// 4: EU433
    /// 5: EU868
    /// 6: KR920
    /// 7: IN865
    /// 8: US915
    /// 9: RU864
    /// 10: AS923-1
    /// 11: AS923-2
    /// 12: AS923-3
    /// 13: AS923-4
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readLorawanRegion(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanRegion,
                 cmdFlag: "0501",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read LoRaWAN network access type.
    ///
    /// ```
    /// 1: ABP
    /// 2: OTAA
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readLorawanModem(sucBlock: @escaping (Any) -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanModem,
                 cmdFlag: "0502",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the DEVEUI of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readLorawanDEVEUI(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDEVEUI,
                 cmdFlag: "0503",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the APPEUI of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readLorawanAPPEUI(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanAPPEUI,
                 cmdFlag: "0504",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the APPKEY of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readLorawanAPPKEY(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanAPPKEY,
                 cmdFlag: "0505",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the DEVADDR of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readLorawanDEVADDR(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDEVADDR,
                 cmdFlag: "0506",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the APPSKEY of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readLorawanAPPSKEY(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanAPPSKEY,
                 cmdFlag: "0507",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the NWKSKEY of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readLorawanNWKSKEY(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanNWKSKEY,
                 cmdFlag: "0508",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read The ADR ACK LIMIT Of Lorawan.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readLorawanADRACKLimit(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanADRACKLimit,
                 cmdFlag: "050a",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read The ADR ACK DELAY Of Lorawan.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readLorawanADRACKDelay(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanADRACKDelay,
                 cmdFlag: "050b",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read lorawan CH.It is only used for US915,AU915,CN470.
    ///
    /// ```
    /// [
    ///   "CHL": 0,
    ///   "CHH": 2
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readLorawanCH(sucBlock: @escaping (Any) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanCH,
                 cmdFlag: "0520",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read lorawan DR.It is only used for CN470, CN779, EU433, EU868,KR920, IN865, RU864.
    ///
    /// ```
    /// [
    ///   "DR": 1
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readLorawanDR(sucBlock: @escaping (Any) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDR,
                 cmdFlag: "0521",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Uplink Strategy  Of Lorawan.
    ///
    /// ```
    /// [
    ///   "isOn": isOn,
    ///   "transmissions": transmissions,
    ///   "DRL": DRL,            // DR For Payload Low.
    ///   "DRH": DRH,            // DR For Payload High.
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readLorawanUplinkStrategy(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanUplinkStrategy,
                 cmdFlag: "0522",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read lorawan duty cycle status.It is only used for EU868,CN779, EU433 and RU864.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readLorawanDutyCycleStatus(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDutyCycleStatus,
                 cmdFlag: "0523",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read lorawan devtime command synchronization interval.(Hour)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readLorawanTimeSyncInterval(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDevTimeSyncInterval,
                 cmdFlag: "0540",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Network Check Interval Of Lorawan.(Hour)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readLorawanNetworkCheckInterval(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanNetworkCheckInterval,
                 cmdFlag: "0541",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Heartbeat Payload Type.
    ///
    /// ```
    /// [
    ///   "type": "0",                   // "0":Unconfirmed "1":Confirmed
    ///   "retransmissionTimes": "1",
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readHeartbeatPayloadData(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readHeartbeatPayloadData,
                 cmdFlag: "0551",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Low-Power Payload Message Type Settings.
    ///
    /// ```
    /// [
    ///   "payloadType": "0",            // "0":Unconfirmed "1":Confirmed
    ///   "number": "1",
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readLowPowerPayloadData(sucBlock: @escaping (Any) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerPayloadData,
                 cmdFlag: "0552",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Event Payload Type.
    ///
    /// ```
    /// [
    ///   "type": "0",                   // "0":Unconfirmed "1":Confirmed
    ///   "retransmissionTimes": "1",
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readEventPayloadData(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readEventPayloadData,
                 cmdFlag: "0554",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Positioning Payload Type.
    ///
    /// ```
    /// [
    ///   "type": "0",                   // "0":Unconfirmed "1":Confirmed
    ///   "retransmissionTimes": "1",
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readPositioningPayloadData(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPositioningPayloadData,
                 cmdFlag: "0555",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Shock Payload Type.
    ///
    /// ```
    /// [
    ///   "type": "0",                   // "0":Unconfirmed "1":Confirmed
    ///   "retransmissionTimes": "1",
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readShockPayloadData(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readShockPayloadData,
                 cmdFlag: "0557",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Man Down Detection Payload Type.
    ///
    /// ```
    /// [
    ///   "type": "0",                   // "0":Unconfirmed "1":Confirmed
    ///   "retransmissionTimes": "1",
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readManDownDetectionPayloadData(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readManDownDetectionPayloadData,
                 cmdFlag: "0558",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    // MARK: - 辅助功能

    /// Read the Positioning Strategy Downlink For Position.
    ///
    /// ```
    /// [
    ///   "strategy": 1
    /// ]
    /// ```
    /// 0: BLE
    /// 1: LoRa TDOA
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readDownlinkPositioningStrategy(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readDownlinkPositioningStrategy,
                 cmdFlag: "0600",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the state of the Shock detection switch.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readShockDetectionStatus(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readShockDetectionStatus,
                 cmdFlag: "0610",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the Shock detection threshold.
    ///
    /// ```
    /// [
    ///   "threshold": threshold,        //x 10mg
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readShockThresholds(sucBlock: @escaping (Any) -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readShockThresholds,
                 cmdFlag: "0611",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the report interval of the Shock detection.(Unit:s)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readShockDetectionReportInterval(sucBlock: @escaping (Any) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readShockDetectionReportInterval,
                 cmdFlag: "0612",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Shock Timeout.(Unit:s)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readShockTimeout(sucBlock: @escaping (Any) -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readShockTimeout,
                 cmdFlag: "0613",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Man Down Detection.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readManDownDetection(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readManDownDetection,
                 cmdFlag: "0620",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Idle Detection Timeout.(Unit:h)
    ///
    /// ```
    /// [
    ///   "interval": "168"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readIdleDetectionTimeout(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readIdleDetectionTimeout,
                 cmdFlag: "0621",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    // MARK: - 定位参数

    /// Bluetooth Fix Mechanism.
    ///
    /// ```
    /// [
    ///   "priority": "0",       // "0":Time Priority, "1":Rssi Priority.
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readBluetoothFixMechanism(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBluetoothFixMechanism,
                 cmdFlag: "0820",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Positioning Timeout Of Ble.
    ///
    /// ```
    /// [
    ///   "timeout": "5"            //unit:s
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readBlePositioningTimeout(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBlePositioningTimeout,
                 cmdFlag: "0821",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// The number of MACs for Bluetooth positioning.
    ///
    /// ```
    /// [
    ///   "number": "3"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readBlePositioningNumberOfMac(sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBlePositioningNumberOfMac,
                 cmdFlag: "0822",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Beacon Voltage Report in Bluetooth Fix.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ak_readBeaconVoltageReportInBleFix(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBeaconVoltageReportInBleFix,
                 cmdFlag: "0823",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }
}

// MARK: - Private method

extension MKAKSwiftInterface {

    /// 通过自定义特征下发读命令：`ed00 + cmdFlag + 00`
    private static func readData(withTaskID taskID: MKAKSwiftTaskOperationID,
                                 cmdFlag: String,
                                 sucBlock: @escaping (Any) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed00" + cmdFlag + "00"
        MKAKSwiftCentralManager.shared.addTaskWithTaskID(taskID,
                                                         characteristic: MKAKSwiftCentralManager.shared.peripheral()?.mk_ak_custom,
                                                         commandData: commandString,
                                                         successBlock: { sucBlock($0) },
                                                         failureBlock: failedBlock)
    }
}
