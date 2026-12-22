//
//  MKAKSwiftManDownDataModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/18.
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

public class MKAKSwiftManDownDataModel: NSObject, MKLoRaSwiftManDownPageProtocol {

    /// Man Down Detection
    public var isOn: Bool = false

    /// Idle Detection Timeout
    public var interval: String = ""

    private let readQueue = DispatchQueue(label: "manDownQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - MKLoRaSwiftManDownPageProtocol

    public func read(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readManDownDetection() {
                self.operationFailedBlock(with: "Read Man Down Detection Error", block: failedBlock)
                return
            }
            if !self.readIdleDetectionTimeout() {
                self.operationFailedBlock(with: "Read Idle Detection Timeout Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func config(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.checkParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configManDownDetection() {
                self.operationFailedBlock(with: "Config Man Down Detection Error", block: failedBlock)
                return
            }
            if !self.configIdleDetectionTimeout() {
                self.operationFailedBlock(with: "Config Idle Detection Timeout Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func resetIdleStatus(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        MKAKSwiftInterface.ak_configIdleStutasReset(sucBlock: sucBlock, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    // MARK: - interface

    private func readManDownDetection() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readManDownDetection(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.isOn = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configManDownDetection() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configManDownDetectionStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readIdleDetectionTimeout() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readIdleDetectionTimeout(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.interval = result?["interval"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configIdleDetectionTimeout() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configIdleDetectionTimeout(Int(interval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - Private method

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "manDownParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func checkParams() -> Bool {
        guard MKValid.isStringValid(interval),
              let value = Int(interval),
              value >= 1,
              value <= 8760 else {
            return false
        }
        return true
    }
}
