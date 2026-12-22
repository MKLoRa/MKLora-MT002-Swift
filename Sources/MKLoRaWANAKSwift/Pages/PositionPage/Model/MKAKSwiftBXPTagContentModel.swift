//
//  MKAKSwiftBXPTagContentModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// BXP-T&S 广播内容数据模型（对应 OC `MKAKBXPTagContentModel`）
public class MKAKSwiftBXPTagContentModel: NSObject,
    MKAKSwiftBXPTagContentProtocol,
    MKLoRaSwiftBXPTagContentPageProtocol {

    public var sensorStatus: Bool = false

    public var hallCount: Bool = false

    public var motionCount: Bool = false

    public var axisData: Bool = false

    public var battery: Bool = false

    public var tagID: Bool = false

    public var deviceName: Bool = false

    public var temperature: Bool = false

    public var humidity: Bool = false

    private let readQueue = DispatchQueue(label: "BXPTagContentQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readBXPTagContent() {
                self.operationFailedBlock(with: "Read BXPTag Content Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configBXPTagContent() {
                self.operationFailedBlock(with: "Config BXPTag Content Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readBXPTagContent() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readBXPTagContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.sensorStatus = result?["sensorStatus"] as? Bool ?? false
            self.hallCount = result?["hallCount"] as? Bool ?? false
            self.motionCount = result?["motionCount"] as? Bool ?? false
            self.axisData = result?["axisData"] as? Bool ?? false
            self.battery = result?["battery"] as? Bool ?? false
            self.tagID = result?["tagID"] as? Bool ?? false
            self.deviceName = result?["deviceName"] as? Bool ?? false
            self.temperature = result?["temperature"] as? Bool ?? false
            self.humidity = result?["humidity"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBXPTagContent() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configBXPTagContent(self, sucBlock: {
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
            let error = NSError(domain: "BXPTagContent",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
