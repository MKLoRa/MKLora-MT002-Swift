//
//  MKAKSwiftTimingModeModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// 定时模式上报时间点模型（对应 OC `MKAKTimingModeTimePointModel`）
public typealias MKAKSwiftTimingModeTimePointModel = MKLoRaSwiftTimingModeTimePointModel

extension MKLoRaSwiftTimingModeTimePointModel: MKAKSwiftTimingModeReportingTimePointProtocol {}

/// Timing Mode 页数据模型（对应 OC `MKAKTimingModeModel`）
public class MKAKSwiftTimingModeModel: NSObject, MKLoRaSwiftTimingModePageProtocol {

    /// 0:BLE  1:LoRa TDOA
    public var strategy: Int = 0

    public var pointList: [MKLoRaSwiftTimingModeTimePointModel] = []

    public var maxPointList: Int = 10

    private let readQueue = DispatchQueue(label: "timingModeQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readStrategy() {
                self.operationFailedBlock(with: "Read Positioning Strategy Error", block: failedBlock)
                return
            }

            if !self.readReportingTimePoint() {
                self.operationFailedBlock(with: "Read Reporting Time Point Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(pointList: [MKLoRaSwiftTimingModeTimePointModel],
                           sucBlock: @escaping () -> Void,
                           failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configStrategy() {
                self.operationFailedBlock(with: "Config Positioning Strategy Error", block: failedBlock)
                return
            }

            if !self.configReportingTimePoint(pointList) {
                self.operationFailedBlock(with: "Config Reporting Time Point Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readStrategy() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readTimingModePositioningStrategy(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.strategy = Int(MKValid.safeString(result?["strategy"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configStrategy() -> Bool {
        var success = false
        let strategy = MKAKSwiftPositioningStrategy(rawValue: self.strategy) ?? .ble
        MKAKSwiftInterface.ak_configTimingModePositioningStrategy(strategy, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportingTimePoint() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readTimingModeReportingTimePoint(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let pointList = result?["pointList"] as? [[String: Any]] ?? []
            var tempList: [MKLoRaSwiftTimingModeTimePointModel] = []
            for params in pointList {
                let pointModel = MKAKSwiftTimingModeTimePointModel()
                pointModel.hour = params["hour"] as? Int ?? 0
                pointModel.minuteGear = params["minuteGear"] as? Int ?? 0
                tempList.append(pointModel)
            }
            self.pointList = tempList
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportingTimePoint(_ pointList: [MKLoRaSwiftTimingModeTimePointModel]) -> Bool {
        var localList: [MKAKSwiftTimingModeReportingTimePointProtocol] = []
        for point in pointList {
            let localPoint = MKAKSwiftTimingModeTimePointModel()
            localPoint.hour = point.hour
            localPoint.minuteGear = point.minuteGear
            localList.append(localPoint)
        }
        var success = false
        MKAKSwiftInterface.ak_configTimingModeReportingTimePoint(localList, sucBlock: {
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
            let error = NSError(domain: "timingModeParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    // MARK: - Strategy list

    /// Positioning Strategy 列表（对齐 OC `strategyDataList`）
    public var strategyDataList: [String] {
        ["BLE", "LoRa TDOA"]
    }
}
