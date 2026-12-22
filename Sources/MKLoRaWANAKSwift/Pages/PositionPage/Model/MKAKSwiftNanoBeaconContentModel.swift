//
//  MKAKSwiftNanoBeaconContentModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// NanoBeacon 广播内容数据模型（对应 OC `MKAKNanoBeaconContentModel`）
public class MKAKSwiftNanoBeaconContentModel: NSObject,
    MKAKSwiftNanoBeaconProtocol,
    MKLoRaSwiftNanoBeaconContentPageProtocol {

    public var mfgID: Bool = false

    public var advType: Bool = false

    public var voltage: Bool = false

    public var temperature: Bool = false

    public var secCnt: Bool = false

    public var triggerStatus: Bool = false

    private let readQueue = DispatchQueue(label: "NanoBeaconContentQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readNanoBeaconContent() {
                self.operationFailedBlock(with: "Read NanoBeacon Content Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configNanoBeaconContent() {
                self.operationFailedBlock(with: "Config NanoBeacon Content Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readNanoBeaconContent() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readNanoBeaconContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.mfgID = result?["mfgID"] as? Bool ?? false
            self.advType = result?["advType"] as? Bool ?? false
            self.voltage = result?["voltage"] as? Bool ?? false
            self.temperature = result?["temperature"] as? Bool ?? false
            self.secCnt = result?["secCnt"] as? Bool ?? false
            self.triggerStatus = result?["triggerStatus"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNanoBeaconContent() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configNanoBeaconContent(self, sucBlock: {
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
            let error = NSError(domain: "MKTofContent",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
