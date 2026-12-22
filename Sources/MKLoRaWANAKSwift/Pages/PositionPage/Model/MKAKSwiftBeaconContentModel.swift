//
//  MKAKSwiftBeaconContentModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// iBeacon 广播内容数据模型（对应 OC `MKAKBeaconContentModel`）
public class MKAKSwiftBeaconContentModel: NSObject,
    MKAKSwiftBeaconContentProtocol,
    MKLoRaSwiftBeaconContentPageProtocol {

    public var uuid: Bool = false

    public var major: Bool = false

    public var minor: Bool = false

    /// Measured RSSI@1M
    public var measured: Bool = false

    private let readQueue = DispatchQueue(label: "BeaconContentQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readBeaconContent() {
                self.operationFailedBlock(with: "Read Beacon Content Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configBeaconContent() {
                self.operationFailedBlock(with: "Config Beacon Content Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readBeaconContent() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readBeaconContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.uuid = result?["uuid"] as? Bool ?? false
            self.major = result?["major"] as? Bool ?? false
            self.minor = result?["minor"] as? Bool ?? false
            self.measured = result?["measured"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBeaconContent() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configBeaconContent(self, sucBlock: {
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
            let error = NSError(domain: "BeaconContent",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
