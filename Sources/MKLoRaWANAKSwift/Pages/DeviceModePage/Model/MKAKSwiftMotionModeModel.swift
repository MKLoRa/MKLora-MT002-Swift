//
//  MKAKSwiftMotionModeModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Motion Mode 页数据模型（对应 OC `MKAKMotionModeModel`）
public class MKAKSwiftMotionModeModel: NSObject, MKLoRaSwiftMotionModePageProtocol {

    public var fixOnStart: Bool = false

    public var numberOfFixOnStart: String = ""

    /// 0:BLE  1:LoRa TDOA
    public var posStrategyOnStart: Int = 0

    public var fixInTrip: Bool = false

    public var reportIntervalInTrip: String = ""

    /// 0:BLE  1:LoRa TDOA
    public var posStrategyInTrip: Int = 0

    public var fixOnEnd: Bool = false

    public var tripEndTimeout: String = ""

    public var numberOfFixOnEnd: String = ""

    public var reportIntervalOnEnd: String = ""

    /// 0:BLE  1:LoRa TDOA
    public var posStrategyOnEnd: Int = 0

    public var fixOnStationary: Bool = false

    public var reportIntervalOnStationary: String = ""

    /// 0:BLE  1:LoRa TDOA
    public var posStrategyOnStationary: Int = 0

    public var notifyEventOnStart: Bool = false

    public var notifyEventInTrip: Bool = false

    public var notifyEventOnEnd: Bool = false

    private let readQueue = DispatchQueue(label: "motionModeQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readNotifyEventOnStart() {
                self.operationFailedBlock(with: "Read Notify Event On Start Error", block: failedBlock)
                return
            }

            if !self.readFixOnStart() {
                self.operationFailedBlock(with: "Read Fix On Start Error", block: failedBlock)
                return
            }

            if !self.readNotifyEventInTrip() {
                self.operationFailedBlock(with: "Read Notify Event In Trip Error", block: failedBlock)
                return
            }

            if !self.readFixInTrip() {
                self.operationFailedBlock(with: "Read Fix In Trip Error", block: failedBlock)
                return
            }

            if !self.readNotifyEventOnEnd() {
                self.operationFailedBlock(with: "Read Notify Event On End Error", block: failedBlock)
                return
            }

            if !self.readFixOnEnd() {
                self.operationFailedBlock(with: "Read Fix On End Error", block: failedBlock)
                return
            }

            if !self.readFixOnStationary() {
                self.operationFailedBlock(with: "Read Fix On Stationary Error", block: failedBlock)
                return
            }

            if !self.readNumberOfFixOnStart() {
                self.operationFailedBlock(with: "Read Number Of Fix On Start Error", block: failedBlock)
                return
            }

            if !self.readPosStrategyOnStart() {
                self.operationFailedBlock(with: "Read Pos-Strategy On Start Error", block: failedBlock)
                return
            }

            if !self.readReportIntervalInTrip() {
                self.operationFailedBlock(with: "Read Report Interval In Trip Error", block: failedBlock)
                return
            }

            if !self.readPosStrategyInTrip() {
                self.operationFailedBlock(with: "Read Pos-Strategy In Trip Error", block: failedBlock)
                return
            }

            if !self.readTripEndTimeout() {
                self.operationFailedBlock(with: "Read Trip End Timeout Error", block: failedBlock)
                return
            }

            if !self.readReportOnStationary() {
                self.operationFailedBlock(with: "Read Report Interval On Stationary Error", block: failedBlock)
                return
            }

            if !self.readPosStrategyOnStationary() {
                self.operationFailedBlock(with: "Read Pos-Strategy On Stationary Error", block: failedBlock)
                return
            }

            if !self.readNumberOfFixOnEnd() {
                self.operationFailedBlock(with: "Read Number Of Fix On End Error", block: failedBlock)
                return
            }

            if !self.readReportIntervalOnEnd() {
                self.operationFailedBlock(with: "Read Report Interval On End Error", block: failedBlock)
                return
            }

            if !self.readPosStrategyOnEnd() {
                self.operationFailedBlock(with: "Read Pos-Strategy On End Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }

            if !self.configNotifyEventOnStart() {
                self.operationFailedBlock(with: "Config Notify Event On Start Error", block: failedBlock)
                return
            }

            if !self.configFixOnStart() {
                self.operationFailedBlock(with: "Config Fix On Start Error", block: failedBlock)
                return
            }

            if !self.configNotifyEventInTrip() {
                self.operationFailedBlock(with: "Config Notify Event In Trip Error", block: failedBlock)
                return
            }

            if !self.configFixInTrip() {
                self.operationFailedBlock(with: "Config Fix In Trip Error", block: failedBlock)
                return
            }

            if !self.configNotifyEventOnEnd() {
                self.operationFailedBlock(with: "Config Notify Event On End Error", block: failedBlock)
                return
            }

            if !self.configFixOnEnd() {
                self.operationFailedBlock(with: "Config Fix On End Error", block: failedBlock)
                return
            }

            if !self.configFixOnStationary() {
                self.operationFailedBlock(with: "Config Fix On Stationary Error", block: failedBlock)
                return
            }

            if !self.configNumberOfFixOnStart() {
                self.operationFailedBlock(with: "Config Number Of Fix On Start Error", block: failedBlock)
                return
            }

            if !self.configPosStrategyOnStart() {
                self.operationFailedBlock(with: "Config Pos-Strategy On Start Error", block: failedBlock)
                return
            }

            if !self.configReportIntervalInTrip() {
                self.operationFailedBlock(with: "Config Report Interval In Trip Error", block: failedBlock)
                return
            }

            if !self.configPosStrategyInTrip() {
                self.operationFailedBlock(with: "Config Pos-Strategy In Trip Error", block: failedBlock)
                return
            }

            if !self.configTripEndTimeout() {
                self.operationFailedBlock(with: "Config Trip End Timeout Error", block: failedBlock)
                return
            }

            if !self.configReportOnStationary() {
                self.operationFailedBlock(with: "Config Report Interval On Stationary Error", block: failedBlock)
                return
            }

            if !self.configPosStrategyOnStationary() {
                self.operationFailedBlock(with: "Config Pos-Strategy On Stationary Error", block: failedBlock)
                return
            }

            if !self.configNumberOfFixOnEnd() {
                self.operationFailedBlock(with: "Config Number Of Fix On End Error", block: failedBlock)
                return
            }

            if !self.configReportIntervalOnEnd() {
                self.operationFailedBlock(with: "Config Report Interval On End Error", block: failedBlock)
                return
            }

            if !self.configPosStrategyOnEnd() {
                self.operationFailedBlock(with: "Config Pos-Strategy On End Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readNotifyEventOnStart() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readMotionModeEventsNotifyEventOnStart(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.notifyEventOnStart = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNotifyEventOnStart() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configMotionModeEventsNotifyEventOnStart(notifyEventOnStart, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFixOnStart() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readMotionModeEventsFixOnStart(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.fixOnStart = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFixOnStart() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configMotionModeEventsFixOnStart(fixOnStart, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNotifyEventInTrip() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readMotionModeEventsNotifyEventInTrip(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.notifyEventInTrip = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNotifyEventInTrip() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configMotionModeEventsNotifyEventInTrip(notifyEventInTrip, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFixInTrip() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readMotionModeEventsFixInTrip(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.fixInTrip = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFixInTrip() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configMotionModeEventsFixInTrip(fixInTrip, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNotifyEventOnEnd() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readMotionModeEventsNotifyEventOnEnd(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.notifyEventOnEnd = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNotifyEventOnEnd() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configMotionModeEventsNotifyEventOnEnd(notifyEventOnEnd, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFixOnEnd() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readMotionModeEventsFixOnEnd(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.fixOnEnd = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFixOnEnd() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configMotionModeEventsFixOnEnd(fixOnEnd, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFixOnStationary() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readMotionModeEventsFixOnStationaryState(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.fixOnStationary = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFixOnStationary() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configMotionModeEventsFixOnStationaryState(fixOnStationary, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNumberOfFixOnStart() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readMotionModeNumberOfFixOnStart(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.numberOfFixOnStart = MKValid.safeString(result?["number"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNumberOfFixOnStart() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configMotionModeNumberOfFixOnStart(Int(numberOfFixOnStart) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPosStrategyOnStart() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readMotionModePosStrategyOnStart(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.posStrategyOnStart = Int(MKValid.safeString(result?["strategy"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPosStrategyOnStart() -> Bool {
        var success = false
        let strategy = MKAKSwiftPositioningStrategy(rawValue: posStrategyOnStart) ?? .ble
        MKAKSwiftInterface.ak_configMotionModePosStrategyOnStart(strategy, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportIntervalInTrip() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readMotionModeReportIntervalInTrip(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.reportIntervalInTrip = MKValid.safeString(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportIntervalInTrip() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configMotionModeReportIntervalInTrip(Int64(reportIntervalInTrip) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPosStrategyInTrip() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readMotionModePosStrategyInTrip(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.posStrategyInTrip = Int(MKValid.safeString(result?["strategy"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPosStrategyInTrip() -> Bool {
        var success = false
        let strategy = MKAKSwiftPositioningStrategy(rawValue: posStrategyInTrip) ?? .ble
        MKAKSwiftInterface.ak_configMotionModePosStrategyInTrip(strategy, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTripEndTimeout() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readMotionModeTripEndTimeout(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.tripEndTimeout = MKValid.safeString(result?["time"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTripEndTimeout() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configMotionModeTripEndTimeout(Int(tripEndTimeout) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportOnStationary() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readReportIntervalOnStationary(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.reportIntervalOnStationary = MKValid.safeString(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportOnStationary() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configReportIntervalOnStationary(Int(reportIntervalOnStationary) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPosStrategyOnStationary() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readPosStrategyOnStationary(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.posStrategyOnStationary = Int(MKValid.safeString(result?["strategy"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPosStrategyOnStationary() -> Bool {
        var success = false
        let strategy = MKAKSwiftPositioningStrategy(rawValue: posStrategyOnStationary) ?? .ble
        MKAKSwiftInterface.ak_configPosStrategyOnStationary(strategy, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNumberOfFixOnEnd() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readMotionModeNumberOfFixOnEnd(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.numberOfFixOnEnd = MKValid.safeString(result?["number"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNumberOfFixOnEnd() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configMotionModeNumberOfFixOnEnd(Int(numberOfFixOnEnd) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportIntervalOnEnd() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readMotionModeReportIntervalOnEnd(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.reportIntervalOnEnd = MKValid.safeString(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportIntervalOnEnd() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configMotionModeReportIntervalOnEnd(Int(reportIntervalOnEnd) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPosStrategyOnEnd() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readMotionModePosStrategyOnEnd(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.posStrategyOnEnd = Int(MKValid.safeString(result?["strategy"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPosStrategyOnEnd() -> Bool {
        var success = false
        let strategy = MKAKSwiftPositioningStrategy(rawValue: posStrategyOnEnd) ?? .ble
        MKAKSwiftInterface.ak_configMotionModePosStrategyOnEnd(strategy, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "motionModeParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if numberOfFixOnStart.isEmpty || (Int(numberOfFixOnStart) ?? 0) < 1 || (Int(numberOfFixOnStart) ?? 0) > 10 {
            return false
        }
        if reportIntervalInTrip.isEmpty || (Int(reportIntervalInTrip) ?? 0) < 10 || (Int(reportIntervalInTrip) ?? 0) > 86400 {
            return false
        }
        if tripEndTimeout.isEmpty || (Int(tripEndTimeout) ?? 0) < 1 || (Int(tripEndTimeout) ?? 0) > 180 {
            return false
        }
        if numberOfFixOnEnd.isEmpty || (Int(numberOfFixOnEnd) ?? 0) < 1 || (Int(numberOfFixOnEnd) ?? 0) > 10 {
            return false
        }
        if reportIntervalOnStationary.isEmpty || (Int(reportIntervalOnStationary) ?? 0) < 1 || (Int(reportIntervalOnStationary) ?? 0) > 14400 {
            return false
        }
        if reportIntervalOnEnd.isEmpty || (Int(reportIntervalOnEnd) ?? 0) < 10 || (Int(reportIntervalOnEnd) ?? 0) > 300 {
            return false
        }
        return true
    }

    // MARK: - Strategy list

    /// On Start / On End / On Stationary 的 Positioning Strategy 列表（对齐 OC `posStrategyDataList`）
    public var posStrategyDataList: [String] {
        ["BLE", "LoRa TDOA"]
    }

    /// In Trip 的 Positioning Strategy 列表（对齐 OC `posStrategyInTripDataList`）
    public var posStrategyInTripDataList: [String] {
        ["BLE", "LoRa TDOA"]
    }
}
