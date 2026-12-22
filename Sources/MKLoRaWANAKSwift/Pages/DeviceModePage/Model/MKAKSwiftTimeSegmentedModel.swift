//
//  MKAKSwiftTimeSegmentedModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// 时间段模式的时间段模型（对应 OC `MKAKTimeSegmentedTimePeriodModel`）
public typealias MKAKSwiftTimeSegmentedTimePeriodModel = MKLoRaSwiftTimeSegmentedTimePeriodModel

extension MKLoRaSwiftTimeSegmentedTimePeriodModel: MKAKSwiftTimeSegmentedModeTimePeriodSettingProtocol {}

/// Time-Segmented Mode 页数据模型（对应 OC `MKAKTimeSegmentedModel`）
public class MKAKSwiftTimeSegmentedModel: NSObject, MKLoRaSwiftTimeSegmentedPageProtocol {

    /// 0:BLE  1:LoRa TDOA
    public var strategy: Int = 0

    public var pointList: [MKLoRaSwiftTimeSegmentedTimePeriodModel] = []

    public var maxPointList: Int = 3

    private let readQueue = DispatchQueue(label: "TimeSegmentedModeQueue")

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

    public func configData(pointList: [MKLoRaSwiftTimeSegmentedTimePeriodModel],
                           sucBlock: @escaping () -> Void,
                           failedBlock: @escaping (NSError) -> Void) {
        var configList: [MKLoRaSwiftTimeSegmentedTimePeriodModel] = []
        for point in pointList {
            let model = MKAKSwiftTimeSegmentedTimePeriodModel()
            model.startHour = point.startHour
            model.startMinuteGear = point.startMinuteGear
            model.endHour = point.endHour
            model.endMinuteGear = point.endMinuteGear
            model.interval = point.interval
            configList.append(model)
        }

        readQueue.async {
            if !self.configStrategy() {
                self.operationFailedBlock(with: "Config Positioning Strategy Error", block: failedBlock)
                return
            }

            if !self.configReportingTimePoint(configList) {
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
        MKAKSwiftInterface.ak_readTimeSegmentedModeStrategy(sucBlock: { returnData in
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
        MKAKSwiftInterface.ak_configTimeSegmentedModeStrategy(strategy, sucBlock: {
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
        MKAKSwiftInterface.ak_readTimeSegmentedModeTimePeriodSetting(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let pointList = result?["timeList"] as? [[String: Any]] ?? []
            var tempList: [MKLoRaSwiftTimeSegmentedTimePeriodModel] = []
            for params in pointList {
                let pointModel = MKLoRaSwiftTimeSegmentedTimePeriodModel()
                pointModel.startHour = params["startHour"] as? Int ?? 0
                pointModel.startMinuteGear = params["startMinuteGear"] as? Int ?? 0
                pointModel.endHour = params["endHour"] as? Int ?? 0
                pointModel.endMinuteGear = params["endMinuteGear"] as? Int ?? 0
                // SDK 解析出的 reportInterval 是十进制字符串，OC 用 integerValue 取整，这里两种类型都兼容
                if let interval = params["reportInterval"] as? Int {
                    pointModel.interval = interval
                } else {
                    pointModel.interval = Int(MKValid.safeString(params["reportInterval"])) ?? 0
                }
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

    private func configReportingTimePoint(_ pointList: [MKLoRaSwiftTimeSegmentedTimePeriodModel]) -> Bool {
        var localList: [MKAKSwiftTimeSegmentedModeTimePeriodSettingProtocol] = []
        for point in pointList {
            let localPoint = MKAKSwiftTimeSegmentedTimePeriodModel()
            localPoint.startHour = point.startHour
            localPoint.startMinuteGear = point.startMinuteGear
            localPoint.endHour = point.endHour
            localPoint.endMinuteGear = point.endMinuteGear
            localPoint.interval = point.interval
            localList.append(localPoint)
        }
        var success = false
        MKAKSwiftInterface.ak_configTimeSegmentedModeTimePeriodSetting(localList, sucBlock: {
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
