//
//  MKAKSwiftUpdateModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/18.
//

import Foundation
import CoreBluetooth

import MKLoRaSwiftCommonModule

public class MKAKSwiftUpdateModel: NSObject, MKLoRaSwiftUpdatePageProtocol {

    // MARK: - MKLoRaSwiftUpdatePageProtocol

    public func mk_lora_update_useDFUWapper() -> Bool {
        true
    }

    public func mk_lora_update_peripheral() -> CBPeripheral? {
        MKAKSwiftCentralManager.shared.peripheral()
    }

    public func mk_lora_update_disconnect() {
        MKAKSwiftCentralManager.shared.disconnect()
    }

    public func mk_lora_update_startDfuNotificationName() -> String? {
        "mk_ak_startDfuProcessNotification"
    }

    public func mk_lora_update_dfuStateChangedNotificationName() -> String? {
        "mk_ak_dfuStateChangedNotification"
    }

    public func mk_lora_update_cleanUpAfterUpdate() {
        MKAKSwiftCentralManager.sharedDealloc()
        NotificationCenter.default.post(name: .mk_ak_centralDeallocNotification, object: nil)
    }
}
