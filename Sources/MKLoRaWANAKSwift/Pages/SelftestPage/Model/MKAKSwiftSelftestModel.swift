//
//  MKAKSwiftSelftestModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/18.
//

import Foundation

import MKBaseSwiftModule
import MKSwiftBleModule

public class MKAKSwiftSelftestModel {

    public var acceData: String = ""

    public var pcbaStatus: String = ""

    /// 0-2.2v  20-3.2v
    public var voltageThreshold1: Int = 0

    public var sampleInterval1: String = ""

    public var sampleTimes1: String = ""

    private let readQueue = DispatchQueue(label: "selftestQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    // MARK: - Interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            guard self.readPCBAStatus() else {
                self.operationFailedBlock(with: "Read PCBA Status Error", block: failedBlock)
                return
            }
            guard self.readSelftestStatus() else {
                self.operationFailedBlock(with: "Read Self Test Status Error", block: failedBlock)
                return
            }
            guard self.readLowPowerLoRaVoltageThreshold() else {
                self.operationFailedBlock(with: "Read LoRa Voltage Threshold Error", block: failedBlock)
                return
            }
            guard self.readLowPowerLoRaMinSampleInterval() else {
                self.operationFailedBlock(with: "Read LoRa Sample Interval Error", block: failedBlock)
                return
            }
            guard self.readLowPowerLoRaSampleTimes() else {
                self.operationFailedBlock(with: "Read LoRa Sample Times Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            guard self.validParams() else {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }

            guard self.configLowPowerLoRaVoltageThreshold() else {
                self.operationFailedBlock(with: "Config LoRa Voltage Threshold Error", block: failedBlock)
                return
            }
            guard self.configLowPowerLoRaMinSampleInterval() else {
                self.operationFailedBlock(with: "Config LoRa Sample Interval Error", block: failedBlock)
                return
            }
            guard self.configLowPowerLoRaSampleTimes() else {
                self.operationFailedBlock(with: "Config LoRa Sample Times Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readPCBAStatus() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readPCBAStatus(sucBlock: { returnData in
            success = true
            self.pcbaStatus = MKValid.safeString(self.resultDic(returnData)["status"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readSelftestStatus() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readSelftestStatus(sucBlock: { returnData in
            success = true
            let binary = MKSwiftBleSDKAdopter.binaryByhex(MKValid.safeString(self.resultDic(returnData)["status"]))
            self.acceData = self.bit(binary, at: 7)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readLowPowerLoRaVoltageThreshold() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readLowPowerLoRaVoltageThreshold(sucBlock: { returnData in
            success = true
            self.voltageThreshold1 = self.integerValue(self.resultDic(returnData)["threshold"]) - 44
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configLowPowerLoRaVoltageThreshold() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configLowPowerLoRaVoltageThreshold(voltageThreshold1 + 44, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readLowPowerLoRaMinSampleInterval() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readLowPowerLoRaMinSampleInterval(sucBlock: { returnData in
            success = true
            self.sampleInterval1 = MKValid.safeString(self.resultDic(returnData)["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configLowPowerLoRaMinSampleInterval() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configLowPowerLoRaMinSampleInterval(Int(sampleInterval1) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readLowPowerLoRaSampleTimes() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readLowPowerLoRaSampleTimes(sucBlock: { returnData in
            success = true
            self.sampleTimes1 = MKValid.safeString(self.resultDic(returnData)["times"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configLowPowerLoRaSampleTimes() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configLowPowerLoRaSampleTimes(Int(sampleTimes1) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func validParams() -> Bool {
        if voltageThreshold1 < 0 || voltageThreshold1 > 20 {
            return false
        }
        if !MKValid.isStringValid(sampleInterval1)
            || (Int(sampleInterval1) ?? 0) < 1
            || (Int(sampleInterval1) ?? 0) > 1440 {
            return false
        }
        if !MKValid.isStringValid(sampleTimes1)
            || (Int(sampleTimes1) ?? 0) < 1
            || (Int(sampleTimes1) ?? 0) > 100 {
            return false
        }

        return true
    }

    private func bit(_ binary: String, at location: Int) -> String {
        guard location >= 0, location < binary.count else {
            return ""
        }
        let index = binary.index(binary.startIndex, offsetBy: location)
        return String(binary[index])
    }

    private func resultDic(_ returnData: Any) -> [String: Any] {
        (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
    }

    private func integerValue(_ value: Any?) -> Int {
        if let number = value as? NSNumber {
            return number.intValue
        }
        return Int(MKValid.safeString(value)) ?? 0
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "selftest",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
