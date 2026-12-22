//
//  MKAKSwiftIndicatorSettingsModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit

import MKBaseSwiftModule

// MARK: - 页面协议

public protocol MKAKSwiftIndicatorSettingsPageProtocol: AnyObject {

    /// Low-power
    var lowPower: Bool { get set }

    /// Network Check
    var networkCheck: Bool { get set }

    /// Bluetooth Broadcast
    var broadcast: Bool { get set }

    /// In Fix
    var inFix: Bool { get set }

    /// Fix Successful
    var fixSuccessful: Bool { get set }

    /// Fail To Fix
    var failToFix: Bool { get set }

    /// 读取设备数据
    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    /// 保存数据到设备
    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)
}

// MARK: - Model

public class MKAKSwiftIndicatorSettingsModel: NSObject, MKAKSwiftIndicatorSettingsPageProtocol, MKAKSwiftIndicatorSettingsProtocol {

    /// AJ 页面没有 Device State 开关，仅为满足 SDK 协议保留
    public var deviceState: Bool = false

    public var lowPower: Bool = false

    public var networkCheck: Bool = false

    public var broadcast: Bool = false

    public var inFix: Bool = false

    public var fixSuccessful: Bool = false

    public var failToFix: Bool = false

    private let readQueue = DispatchQueue(label: "indicatorSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readIndicatorSettings() {
                self.operationFailedBlock(with: "Read Indicator Settings Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configIndicatorSettings() {
                self.operationFailedBlock(with: "Config Indicator Settings Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readIndicatorSettings() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readIndicatorSettings(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let settings = result?["indicatorSettings"] as? [String: Any] ?? [:]
            self.lowPower = settings["lowPower"] as? Bool ?? false
            self.networkCheck = settings["networkCheck"] as? Bool ?? false
            self.broadcast = settings["broadcast"] as? Bool ?? false
            self.inFix = settings["inFix"] as? Bool ?? false
            self.fixSuccessful = settings["fixSuccessful"] as? Bool ?? false
            self.failToFix = settings["failToFix"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configIndicatorSettings() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configIndicatorSettings(self, sucBlock: {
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
            let error = NSError(domain: "indicatorSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
