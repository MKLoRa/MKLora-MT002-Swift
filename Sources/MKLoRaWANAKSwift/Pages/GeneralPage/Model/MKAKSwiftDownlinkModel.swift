//
//  MKAKSwiftDownlinkModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/18.
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

public class MKAKSwiftDownlinkModel: NSObject, MKLoRaSwiftDownlinkPageProtocol {

    /// Positioning Strategy
    public var positioningStrategy: Int = 0

    // MARK: - MKLoRaSwiftDownlinkPageProtocol

    public var strategyDataList: [String] {
        ["BLE", "LoRa TDOA"]
    }

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        MKAKSwiftInterface.ak_readDownlinkPositioningStrategy(sucBlock: { returnData in
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            // SDK 解析出的 strategy 是十进制字符串，OC 用 integerValue 取整，这里两种类型都兼容
            if let strategy = result?["strategy"] as? Int {
                self.positioningStrategy = strategy
            } else {
                self.positioningStrategy = Int(MKValid.safeString(result?["strategy"])) ?? 0
            }
            sucBlock()
        }, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        MKAKSwiftInterface.ak_configDownlinkPositioningStrategy(MKAKSwiftPositioningStrategy(rawValue: positioningStrategy) ?? .ble,
                                                               sucBlock: {
                                                                   sucBlock()
                                                               }, failedBlock: { error in
                                                                   failedBlock(error as NSError)
                                                               })
    }
}
