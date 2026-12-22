//
//  MKAKSwiftBXPTHContentModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// BXP-T&H 广播内容数据模型（对应 OC `MKAKBXPTHContentModel`）
public class MKAKSwiftBXPTHContentModel: NSObject,
    MKAKSwiftBXPTHContentProtocol,
    MKLoRaSwiftBXPTHContentPageProtocol {

    public var txPower: Bool = false

    public var rangingData: Bool = false

    public var advInterval: Bool = false

    public var temperature: Bool = false

    public var humidity: Bool = false

    public var battery: Bool = false

    private let readQueue = DispatchQueue(label: "BXPTHContentQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readBXPTHContent() {
                self.operationFailedBlock(with: "Read BXPTH Content Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configBXPTHContent() {
                self.operationFailedBlock(with: "Config BXPTH Content Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readBXPTHContent() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readBXPTHContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.txPower = result?["txPower"] as? Bool ?? false
            self.rangingData = result?["rangingData"] as? Bool ?? false
            self.advInterval = result?["advInterval"] as? Bool ?? false
            self.temperature = result?["temperature"] as? Bool ?? false
            self.humidity = result?["humidity"] as? Bool ?? false
            self.battery = result?["battery"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBXPTHContent() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configBXPTHContent(self, sucBlock: {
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
            let error = NSError(domain: "BXPTHContent",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
