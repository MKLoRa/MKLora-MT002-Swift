//
//  MKAKSwiftStandbyModeModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Standby Mode 页数据模型（对应 OC `MKAKStandbyModeModel`）
public class MKAKSwiftStandbyModeModel: NSObject, MKLoRaSwiftStandbyModePageProtocol {

    /// 0:BLE  1:LoRa TDOA
    public var strategy: Int = 0

    private let readQueue = DispatchQueue(label: "StandbyModeQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readStrategy() {
                self.operationFailedBlock(with: "Read Positioning Strategy Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configStrategy() {
                self.operationFailedBlock(with: "Config Positioning Strategy Error", block: failedBlock)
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
        MKAKSwiftInterface.ak_readStandbyModePositioningStrategy(sucBlock: { returnData in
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
        MKAKSwiftInterface.ak_configStandbyModePositioningStrategy(strategy, sucBlock: {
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
            let error = NSError(domain: "StandbyModeParams",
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
