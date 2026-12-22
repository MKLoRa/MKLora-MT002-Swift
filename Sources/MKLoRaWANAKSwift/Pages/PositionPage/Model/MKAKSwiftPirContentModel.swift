//
//  MKAKSwiftPirContentModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// MK-PIR 广播内容数据模型（对应 OC `MKAKPirContentModel`）
public class MKAKSwiftPirContentModel: NSObject,
    MKAKSwiftBXPPirContentProtocol,
    MKLoRaSwiftPirContentPageProtocol {

    public var pirDelayResponse: Bool = false

    public var doorStatus: Bool = false

    public var sensorSensitivity: Bool = false

    public var sensorDetection: Bool = false

    public var battery: Bool = false

    public var major: Bool = false

    public var minor: Bool = false

    public var rssi1m: Bool = false

    public var deviceName: Bool = false

    private let readQueue = DispatchQueue(label: "MKPirContentQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readBXPPirContent() {
                self.operationFailedBlock(with: "Read MK-Pir Content Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configBXPPirContent() {
                self.operationFailedBlock(with: "Config MK-Pir Content Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readBXPPirContent() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readBXPPirContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.pirDelayResponse = result?["pirDelayResponse"] as? Bool ?? false
            self.doorStatus = result?["doorStatus"] as? Bool ?? false
            self.sensorSensitivity = result?["sensorSensitivity"] as? Bool ?? false
            self.sensorDetection = result?["sensorDetection"] as? Bool ?? false
            self.battery = result?["battery"] as? Bool ?? false
            self.major = result?["major"] as? Bool ?? false
            self.minor = result?["minor"] as? Bool ?? false
            self.rssi1m = result?["rssi1m"] as? Bool ?? false
            self.deviceName = result?["deviceName"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBXPPirContent() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configBXPPirContent(self, sucBlock: {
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
            let error = NSError(domain: "MKPirContent",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
