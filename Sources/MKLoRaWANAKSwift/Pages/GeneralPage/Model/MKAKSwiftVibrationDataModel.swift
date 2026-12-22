//
//  MKAKSwiftVibrationDataModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/18.
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

public class MKAKSwiftVibrationDataModel: NSObject, MKLoRaSwiftVibrationPageProtocol {

    /// Shock Detection
    public var isOn: Bool = false

    /// Shock Thresholds
    public var vibrationThresholds: String = ""

    /// Report Interval
    public var reportInterval: String = ""

    /// Shock Timeout
    public var vibrationTimeout: String = ""

    private let readQueue = DispatchQueue(label: "vibrationQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - MKLoRaSwiftVibrationPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readVibrationDetection() {
                self.operationFailedBlock(with: "Read Vibration Detection Error", block: failedBlock)
                return
            }
            if !self.readVibrationThresholds() {
                self.operationFailedBlock(with: "Read Shock  Thresholds Error", block: failedBlock)
                return
            }
            if !self.readReportInterval() {
                self.operationFailedBlock(with: "Read Report Interval Error", block: failedBlock)
                return
            }
            if !self.readVibrationTimeout() {
                self.operationFailedBlock(with: "Read Vibration Timeout Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.checkParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configVibrationDetection() {
                self.operationFailedBlock(with: "Config Vibration Detection Error", block: failedBlock)
                return
            }
            if !self.configVibrationThresholds() {
                self.operationFailedBlock(with: "Config Shock  Thresholds Error", block: failedBlock)
                return
            }
            if !self.configReportInterval() {
                self.operationFailedBlock(with: "Config Report Interval Error", block: failedBlock)
                return
            }
            if !self.configVibrationTimeout() {
                self.operationFailedBlock(with: "Config Vibration Timeout Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readVibrationDetection() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readShockDetectionStatus(sucBlock: { returnData in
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

    private func configVibrationDetection() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configShockDetectionStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readVibrationThresholds() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readShockThresholds(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.vibrationThresholds = result?["threshold"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configVibrationThresholds() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configShockThresholds(Int(vibrationThresholds) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportInterval() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readShockDetectionReportInterval(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.reportInterval = result?["interval"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportInterval() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configShockDetectionReportInterval(Int(reportInterval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readVibrationTimeout() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readShockTimeout(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.vibrationTimeout = result?["interval"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configVibrationTimeout() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configShockTimeout(Int(vibrationTimeout) ?? 0, sucBlock: {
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
            let error = NSError(domain: "vibrationParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func checkParams() -> Bool {
        if !MKValid.isStringValid(vibrationThresholds) || (Int(vibrationThresholds) ?? 0) < 10
            || (Int(reportInterval) ?? 0) > 255 {
            return false
        }
        guard MKValid.isStringValid(reportInterval),
              let reportIntervalValue = Int(reportInterval),
              reportIntervalValue >= 3,
              reportIntervalValue <= 255 else {
            return false
        }
        guard MKValid.isStringValid(vibrationTimeout),
              let vibrationTimeoutValue = Int(vibrationTimeout),
              vibrationTimeoutValue >= 1,
              vibrationTimeoutValue <= 20 else {
            return false
        }
        return true
    }
}
