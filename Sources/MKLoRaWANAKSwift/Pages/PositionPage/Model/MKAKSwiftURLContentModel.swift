//
//  MKAKSwiftURLContentModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Eddystone-URL 广播内容数据模型（对应 OC `MKAKURLContentModel`）
public class MKAKSwiftURLContentModel: NSObject,
    MKAKSwiftURLContentProtocol,
    MKLoRaSwiftURLContentPageProtocol {

    /// RSSI@0M
    public var measured: Bool = false

    public var url: Bool = false

    private let readQueue = DispatchQueue(label: "URLContentQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readURLContent() {
                self.operationFailedBlock(with: "Read URL Content Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configURLContent() {
                self.operationFailedBlock(with: "Config URL Content Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readURLContent() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readURLContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.measured = result?["measured"] as? Bool ?? false
            self.url = result?["url"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configURLContent() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configURLContent(self, sucBlock: {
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
            let error = NSError(domain: "URLContent",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
