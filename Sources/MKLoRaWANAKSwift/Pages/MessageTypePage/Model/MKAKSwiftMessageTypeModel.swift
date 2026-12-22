//
//  MKAKSwiftMessageTypeModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/18.
//

import Foundation

import MKBaseSwiftModule

public class MKAKSwiftMessageTypeModel {

    /// Heartbeat Payload Type
    public var heartbeatType: Int = 0

    /// Heartbeat Max Retransmission Times
    public var heartbeatMaxTimes: Int = 0

    /// Low Power Payload Type
    public var lowPowerType: Int = 0

    /// Low Power Max Retransmission Times
    public var lowPowerMaxTimes: Int = 0

    /// Event Payload Type
    public var eventType: Int = 0

    /// Event Max Retransmission Times
    public var eventMaxTimes: Int = 0

    /// Positioning Payload Type
    public var positionType: Int = 0

    /// Positioning Max Retransmission Times
    public var positionMaxTimes: Int = 0

    /// Shock Payload Type
    public var shockType: Int = 0

    /// Shock Max Retransmission Times
    public var shockMaxTimes: Int = 0

    /// Man Down Detection Payload Type
    public var manDownType: Int = 0

    /// Man Down Detection Max Retransmission Times
    public var manDownTMaxTimes: Int = 0

    private let readQueue = DispatchQueue(label: "MessageTypeQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    // MARK: - Interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            guard self.readHeartbeatPayload() else {
                self.operationFailedBlock(with: "Read Heartbeat Payload Error", block: failedBlock)
                return
            }

            guard self.readLowPowerPayload() else {
                self.operationFailedBlock(with: "Read Low-Power Message Type Error", block: failedBlock)
                return
            }

            guard self.readPositioningPayload() else {
                self.operationFailedBlock(with: "Read Positioning Payload Error", block: failedBlock)
                return
            }

            guard self.readShockPayload() else {
                self.operationFailedBlock(with: "Read Shock Payload Error", block: failedBlock)
                return
            }

            guard self.readManDownPayload() else {
                self.operationFailedBlock(with: "Read Man Down Payload Error", block: failedBlock)
                return
            }

            guard self.readEventPayload() else {
                self.operationFailedBlock(with: "Read Event Payload Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            guard self.configHeartbeatPayload() else {
                self.operationFailedBlock(with: "Config Heartbeat Payload Error", block: failedBlock)
                return
            }

            guard self.configLowPowerPayload() else {
                self.operationFailedBlock(with: "Config Low-Power Message Type Error", block: failedBlock)
                return
            }

            guard self.configPositioningPayload() else {
                self.operationFailedBlock(with: "Config Positioning Payload Error", block: failedBlock)
                return
            }

            guard self.configShockPayload() else {
                self.operationFailedBlock(with: "Config Shock Payload Error", block: failedBlock)
                return
            }

            guard self.configManDownPayload() else {
                self.operationFailedBlock(with: "Config Man Down Payload Error", block: failedBlock)
                return
            }

            guard self.configEventPayload() else {
                self.operationFailedBlock(with: "Config Event Payload Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readHeartbeatPayload() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readHeartbeatPayloadData(sucBlock: { returnData in
            success = true
            let result = self.resultDic(returnData)
            self.heartbeatType = self.integerValue(result["type"])
            self.heartbeatMaxTimes = self.integerValue(result["retransmissionTimes"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configHeartbeatPayload() -> Bool {
        var success = false
        let messageType = MKAKSwiftLoRaWANMessageType(rawValue: heartbeatType) ?? .unconfirmMessage
        MKAKSwiftInterface.ak_configHeartbeatPayloadWithMessageType(messageType,
                                                                   retransmissionTimes: heartbeatMaxTimes + 1,
                                                                   sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readLowPowerPayload() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readLowPowerPayloadData(sucBlock: { returnData in
            success = true
            let result = self.resultDic(returnData)
            self.lowPowerType = self.integerValue(result["type"])
            self.lowPowerMaxTimes = self.integerValue(result["retransmissionTimes"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configLowPowerPayload() -> Bool {
        var success = false
        let messageType = MKAKSwiftLoRaWANMessageType(rawValue: lowPowerType) ?? .unconfirmMessage
        MKAKSwiftInterface.ak_configLowPowerPayloadWithMessageType(messageType,
                                                                   retransmissionTimes: lowPowerMaxTimes + 1,
                                                                   sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readPositioningPayload() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readPositioningPayloadData(sucBlock: { returnData in
            success = true
            let result = self.resultDic(returnData)
            self.positionType = self.integerValue(result["type"])
            self.positionMaxTimes = self.integerValue(result["retransmissionTimes"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configPositioningPayload() -> Bool {
        var success = false
        let messageType = MKAKSwiftLoRaWANMessageType(rawValue: positionType) ?? .unconfirmMessage
        MKAKSwiftInterface.ak_configPositioningPayloadWithMessageType(messageType,
                                                                      retransmissionTimes: positionMaxTimes + 1,
                                                                      sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readShockPayload() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readShockPayloadData(sucBlock: { returnData in
            success = true
            let result = self.resultDic(returnData)
            self.shockType = self.integerValue(result["type"])
            self.shockMaxTimes = self.integerValue(result["retransmissionTimes"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configShockPayload() -> Bool {
        var success = false
        let messageType = MKAKSwiftLoRaWANMessageType(rawValue: shockType) ?? .unconfirmMessage
        MKAKSwiftInterface.ak_configShockPayloadWithMessageType(messageType,
                                                                retransmissionTimes: shockMaxTimes + 1,
                                                                sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readManDownPayload() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readManDownDetectionPayloadData(sucBlock: { returnData in
            success = true
            let result = self.resultDic(returnData)
            self.manDownType = self.integerValue(result["type"])
            self.manDownTMaxTimes = self.integerValue(result["retransmissionTimes"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configManDownPayload() -> Bool {
        var success = false
        let messageType = MKAKSwiftLoRaWANMessageType(rawValue: manDownType) ?? .unconfirmMessage
        MKAKSwiftInterface.ak_configManDownDetectionPayloadWithMessageType(messageType,
                                                                           retransmissionTimes: manDownTMaxTimes + 1,
                                                                           sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readEventPayload() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readEventPayloadData(sucBlock: { returnData in
            success = true
            let result = self.resultDic(returnData)
            self.eventType = self.integerValue(result["type"])
            self.eventMaxTimes = self.integerValue(result["retransmissionTimes"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configEventPayload() -> Bool {
        var success = false
        let messageType = MKAKSwiftLoRaWANMessageType(rawValue: eventType) ?? .unconfirmMessage
        MKAKSwiftInterface.ak_configEventPayloadWithMessageType(messageType,
                                                                retransmissionTimes: eventMaxTimes + 1,
                                                                sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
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
            let error = NSError(domain: "MessageTypeParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
