//
//  MKAKSwiftBXPAccContentModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// BXP-ACC 广播内容数据模型（对应 OC `MKAKBXPAccContentModel`）
public class MKAKSwiftBXPAccContentModel: NSObject,
    MKAKSwiftBXPACCContentProtocol,
    MKLoRaSwiftBXPAccContentPageProtocol {

    public var txPower: Bool = false

    public var rangingData: Bool = false

    public var advInterval: Bool = false

    public var sampleRate: Bool = false

    public var fullScale: Bool = false

    public var motionThreshold: Bool = false

    public var axisData: Bool = false

    public var battery: Bool = false

    private let readQueue = DispatchQueue(label: "BXPACCContentQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readBXPACCContent() {
                self.operationFailedBlock(with: "Read BXPACC Content Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configBXPACCContent() {
                self.operationFailedBlock(with: "Config BXPACC Content Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readBXPACCContent() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readBXPACCContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.txPower = result?["txPower"] as? Bool ?? false
            self.rangingData = result?["rangingData"] as? Bool ?? false
            self.advInterval = result?["advInterval"] as? Bool ?? false
            self.sampleRate = result?["sampleRate"] as? Bool ?? false
            self.fullScale = result?["fullScale"] as? Bool ?? false
            self.motionThreshold = result?["motionThreshold"] as? Bool ?? false
            self.axisData = result?["axisData"] as? Bool ?? false
            self.battery = result?["battery"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBXPACCContent() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configBXPACCContent(self, sucBlock: {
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
            let error = NSError(domain: "BXPACCContent",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
