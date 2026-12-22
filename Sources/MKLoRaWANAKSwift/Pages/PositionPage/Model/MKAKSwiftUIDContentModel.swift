//
//  MKAKSwiftUIDContentModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Eddystone-UID 广播内容数据模型（对应 OC `MKAKUIDContentModel`）
public class MKAKSwiftUIDContentModel: NSObject,
    MKAKSwiftUIDContentProtocol,
    MKLoRaSwiftUIDContentPageProtocol {

    /// RSSI@0M
    public var measured: Bool = false

    public var namespaceID: Bool = false

    public var instanceID: Bool = false

    private let readQueue = DispatchQueue(label: "UIDContentQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readUIDContent() {
                self.operationFailedBlock(with: "Read UID Content Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configUIDContent() {
                self.operationFailedBlock(with: "Config UID Content Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readUIDContent() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readUIDContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.measured = result?["measured"] as? Bool ?? false
            self.namespaceID = result?["namespaceID"] as? Bool ?? false
            self.instanceID = result?["instanceID"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configUIDContent() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configUIDContent(self, sucBlock: {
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
            let error = NSError(domain: "UIDContent",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
