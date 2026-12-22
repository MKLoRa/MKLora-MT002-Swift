//
//  MKAKSwiftBleFixDataModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Bluetooth Fix 页数据模型（对应 OC `MKAKBleFixDataModel`）
public class MKAKSwiftBleFixDataModel: NSObject, MKLoRaSwiftBleFixPageProtocol {

    /// 导航栏标题
    public var pageTitle: String? = "Bluetooth Fix"

    /// 1~10
    public var timeout: String = ""

    /// 1~5
    public var number: String = ""

    /// 0:Time Priority, 1:Rssi Priority.
    public var priority: Int = 0

    /// 0:1M PHY (BLE 4.x) 1:1M PHY (BLE 5) 2:1M PHY (BLE 4.x + BLE 5) 3:Coded PHY(BLE 5)
    public var phy: Int = 0

    /// -127~0
    public var rssi: Int = 0

    /// 0:Null 1:Only MAC 2:Only ADV Name 3:Only Raw Data
    /// 4:ADV Name & Raw Data 5:MAC & ADV Name & Raw Data 6:ADV Name | Raw Data
    public var relationship: Int = 0

    private let readQueue = DispatchQueue(label: "BleFixQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - page data list

    public func priorityDataList() -> [String] {
        ["Time Priority", "RSSI Priority"]
    }

    public func phyDataList() -> [String] {
        ["1M PHY (BLE 4.x)", "1M PHY (BLE 5)", "1M PHY(BLE4.x+BLE5)", "Coded PHY(BLE 5)"]
    }

    public func relationshipDataList() -> [String] {
        ["Null",
         "Only MAC",
         "Only ADV Name",
         "Only Raw Data",
         "ADV Name & Raw Data",
         "MAC & ADV Name & Raw Data",
         "ADV Name | Raw Data"]
    }

    // MARK: - interface

    public func timeoutTextFieldValueChanged(_ value: String) {
        timeout = value
    }

    public func numberOfMACTextFieldValueChanged(_ value: String) {
        number = value
    }

    public func priorityChanged(_ dataListIndex: Int) {
        priority = dataListIndex
    }

    public func phyChanged(_ dataListIndex: Int) {
        phy = dataListIndex
    }

    public func rssiSliderValueChanged(_ value: Int) {
        rssi = value
    }

    public func relationshipChanged(_ dataListIndex: Int) {
        relationship = dataListIndex
    }

    public func bleFixPagePushFilterByMac(from controller: UIViewController) {
        let vc = MKLoRaSwiftFilterByMacController()
        let model = MKAKSwiftFilterByMacModel()
        model.pageTitle = "Filter by MAC"
        vc.pageProtocol = model
        controller.navigationController?.pushViewController(vc, animated: true)
    }

    public func bleFixPagePushFilterByAdvName(from controller: UIViewController) {
        let vc = MKLoRaSwiftFilterByAdvNameController()
        let model = MKAKSwiftFilterByAdvNameModel()
        model.pageTitle = "Filter by ADV Name"
        vc.pageProtocol = model
        controller.navigationController?.pushViewController(vc, animated: true)
    }

    public func bleFixPagePushFilterByRawData(from controller: UIViewController) {
        let vc = MKLoRaSwiftFilterByRawDataController()
        vc.pageProtocol = MKAKSwiftFilterByRawDataModel()
        controller.navigationController?.pushViewController(vc, animated: true)
    }

    // MARK: - section5 payload contents

    public func hasPayloadContentsSection() -> Bool {
        true
    }

    public func payloadContentsTitle() -> String? {
        "Report Contents Selection"
    }

    public func bleFixPagePushPayloadContents(from controller: UIViewController) {
        let vc = MKLoRaSwiftPayloadContentController()
        vc.pageProtocol = MKAKSwiftPayloadContentModel()
        controller.navigationController?.pushViewController(vc, animated: true)
    }

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readBlePositioningTimeout() {
                self.operationFailedBlock(with: "Read Timeout Error", block: failedBlock)
                return
            }

            if !self.readBlePositioningMac() {
                self.operationFailedBlock(with: "Read Number Error", block: failedBlock)
                return
            }

            if !self.readBlePriority() {
                self.operationFailedBlock(with: "Read Ble Priority Error", block: failedBlock)
                return
            }

            if !self.readPHYMode() {
                self.operationFailedBlock(with: "Read PHY Mode Error", block: failedBlock)
                return
            }

            if !self.readFilterRssi() {
                self.operationFailedBlock(with: "Read Filter Rssi Error", block: failedBlock)
                return
            }

            if !self.readFilterRelationship() {
                self.operationFailedBlock(with: "Read Filter Relationship Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }

            if !self.configBlePositioningTimeout() {
                self.operationFailedBlock(with: "Config Timeout Error", block: failedBlock)
                return
            }

            if !self.configBlePositioningMac() {
                self.operationFailedBlock(with: "Config Number Error", block: failedBlock)
                return
            }

            if !self.configBlePriority() {
                self.operationFailedBlock(with: "Config Ble Priority Error", block: failedBlock)
                return
            }

            if !self.configPHYMode() {
                self.operationFailedBlock(with: "Config PHY Mode Error", block: failedBlock)
                return
            }

            if !self.configFilterRssi() {
                self.operationFailedBlock(with: "Config Filter Rssi Error", block: failedBlock)
                return
            }

            if !self.configFilterRelationship() {
                self.operationFailedBlock(with: "Config Filter Relationship Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readBlePositioningTimeout() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readBlePositioningTimeout(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.timeout = MKValid.safeString(result?["timeout"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBlePositioningTimeout() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configBlePositioningTimeout(Int(timeout) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBlePositioningMac() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readBlePositioningNumberOfMac(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.number = MKValid.safeString(result?["number"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBlePositioningMac() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configBlePositioningNumberOfMac(Int(number) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBlePriority() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readBluetoothFixMechanism(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.priority = Int(MKValid.safeString(result?["priority"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBlePriority() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configBluetoothFixMechanism(MKAKSwiftBluetoothFixMechanism(rawValue: priority) ?? .timePriority,
                                                          sucBlock: {
                                                              success = true
                                                              self.semaphore.signal()
                                                          }, failedBlock: { _ in
                                                              self.semaphore.signal()
                                                          })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPHYMode() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readScanningPHYType(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.phy = Int(MKValid.safeString(result?["phyType"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPHYMode() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configScanningPHYType(MKAKSwiftPHYMode(rawValue: phy) ?? .ble4, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFilterRssi() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readRssiFilterValue(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.rssi = Int(MKValid.safeString(result?["rssi"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFilterRssi() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configRssiFilterValue(rssi, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFilterRelationship() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readFilterRelationship(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.relationship = Int(MKValid.safeString(result?["relationship"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFilterRelationship() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configFilterRelationship(MKAKSwiftFilterRelationship(rawValue: relationship) ?? .null,
                                                       sucBlock: {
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
            let error = NSError(domain: "BleFixParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if !MKValid.isStringValid(timeout) || (Int(timeout) ?? 0) < 1 || (Int(timeout) ?? 0) > 10 {
            return false
        }
        if !MKValid.isStringValid(number) || (Int(number) ?? 0) < 1 || (Int(number) ?? 0) > 15 {
            return false
        }
        if rssi < -127 || rssi > 0 {
            return false
        }
        return true
    }
}
