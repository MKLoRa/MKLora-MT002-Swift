//
//  MKAKSwiftOnOffSettingsModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit

import MKBaseSwiftModule

// MARK: - 页面协议

public protocol MKAKSwiftOnOffSettingsPageProtocol: AnyObject {

    /// 0:Continuous approach  1:Multiple approaches
    var onOffMethod: Int { get set }

    /// OFF by Magnet
    var offByButton: Bool { get set }

    /// Shut-Down Payload
    var shutDown: Bool { get set }

    /// 读取设备数据
    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    /// 保存数据到设备
    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)
}

// MARK: - Model

public class MKAKSwiftOnOffSettingsModel: NSObject, MKAKSwiftOnOffSettingsPageProtocol {

    public var onOffMethod: Int = 0

    public var offByButton: Bool = false

    public var shutDown: Bool = false

    private let readQueue = DispatchQueue(label: "BleSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readOnOffMethod() {
                self.operationFailedBlock(with: "Read On Off Method Error", block: failedBlock)
                return
            }

            if !self.readOFFByButton() {
                self.operationFailedBlock(with: "Read OFF By Button Error", block: failedBlock)
                return
            }

            if !self.readShutDownPayload() {
                self.operationFailedBlock(with: "Read Shut-Down Payload Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configOnOffMethod() {
                self.operationFailedBlock(with: "Config On Off Method Error", block: failedBlock)
                return
            }

            if !self.configOffByButton() {
                self.operationFailedBlock(with: "Config OFF By Button Error", block: failedBlock)
                return
            }

            if !self.configShutDownPayload() {
                self.operationFailedBlock(with: "Config Shut-Down Payload Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readOnOffMethod() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readMagnetTurnOnMethod(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.onOffMethod = Int(MKValid.safeString(result?["method"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configOnOffMethod() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configMagnetTurnOnMethod(MKAKSwiftMagnetTurnOnMethod(rawValue: onOffMethod) ?? .multipleApproaches, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readOFFByButton() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readHallPowerOffStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.offByButton = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configOffByButton() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configHallPowerOffStatus(offByButton, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readShutDownPayload() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readShutdownPayloadStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.shutDown = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configShutDownPayload() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configShutdownPayloadStatus(shutDown, sucBlock: {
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
            let error = NSError(domain: "BleSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
