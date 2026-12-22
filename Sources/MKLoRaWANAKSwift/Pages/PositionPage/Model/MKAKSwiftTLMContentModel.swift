//
//  MKAKSwiftTLMContentModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Eddystone-TLM 广播内容数据模型（对应 OC `MKAKTLMContentModel`）
public class MKAKSwiftTLMContentModel: NSObject,
    MKAKSwiftTLMContentProtocol,
    MKLoRaSwiftTLMContentPageProtocol {

    public var version: Bool = false

    public var battery: Bool = false

    public var temperature: Bool = false

    public var ADV_CNT: Bool = false

    public var SEC_CNT: Bool = false

    private let readQueue = DispatchQueue(label: "TLMContentQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readTLMContent() {
                self.operationFailedBlock(with: "Read TLM Content Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configTLMContent() {
                self.operationFailedBlock(with: "Config TLM Content Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readTLMContent() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readTLMContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.version = result?["version"] as? Bool ?? false
            self.battery = result?["battery"] as? Bool ?? false
            self.temperature = result?["temperature"] as? Bool ?? false
            self.ADV_CNT = result?["ADV_CNT"] as? Bool ?? false
            self.SEC_CNT = result?["SEC_CNT"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTLMContent() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configTLMContent(self, sucBlock: {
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
            let error = NSError(domain: "TLMContent",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
