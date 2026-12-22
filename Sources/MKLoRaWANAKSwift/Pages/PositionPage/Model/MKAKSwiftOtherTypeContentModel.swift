//
//  MKAKSwiftOtherTypeContentModel.swift
//  MKLoRaWANSwift-AJ
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKSwiftBleModule
import MKLoRaSwiftCommonModule

/// Other 类型数据块选项（对应 OC `MKAKOtherBlockOptionModel`）
public class MKAKSwiftOtherBlockOptionModel: NSObject,
    MKAKSwiftOtherTypeBlockDataProtocol,
    MKLoRaSwiftOtherBlockOptionModelProtocol {

    /// The currently filtered data type, refer to the definition of different Bluetooth data types by the International Bluetooth Organization, 1 byte of hexadecimal data
    public var dataType: String = ""

    /// Data location to start filtering.1~29.
    public var minIndex: Int = 0

    /// Data location to end filtering.minIndex~29.
    public var maxIndex: Int = 0

    public func validParams() -> Bool {
        if !MKValid.isStringValid(dataType) {
            //新需求，DataType为空等同于00，
            dataType = "00"
        }
        if !MKValid.isStringValid(dataType)
            || dataType.count != 2
            || !MKSwiftBleSDKAdopter.checkHexCharacter(dataType) {
            return false
        }

        if minIndex < 1 || minIndex > 29 || maxIndex < 1 || maxIndex > 29 {
            return false
        }
        if maxIndex < minIndex {
            return false
        }
        return true
    }
}

/// Other 类型广播内容数据模型（对应 OC `MKAKOtherTypeContentModel`）
public class MKAKSwiftOtherTypeContentModel: NSObject, MKLoRaSwiftOtherTypeContentPageProtocol {

    public var blockList: [[String: Any]] {
        get {
            optionModelList.map { model in
                ["dataType": MKValid.safeString(model.dataType),
                 "minIndex": model.minIndex,
                 "maxIndex": model.maxIndex]
            }
        }
        set {
            optionModelList = newValue.map { item in
                let model = MKAKSwiftOtherBlockOptionModel()
                model.dataType = MKValid.safeString(item["dataType"])
                model.minIndex = intValue(item["minIndex"])
                model.maxIndex = intValue(item["maxIndex"])
                return model
            }
        }
    }

    private var optionModelList: [MKAKSwiftOtherBlockOptionModel] = []

    private let readQueue = DispatchQueue(label: "OtherContentQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readOtherBlockOptions() {
                self.operationFailedBlock(with: "Read Other Block Options Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configBlockOptionList(_ list: [[String: Any]],
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (NSError) -> Void) {
        var optionList: [MKAKSwiftOtherBlockOptionModel] = []
        for item in list {
            let model = MKAKSwiftOtherBlockOptionModel()
            model.dataType = MKValid.safeString(item["dataType"])
            model.minIndex = intValue(item["minIndex"])
            model.maxIndex = intValue(item["maxIndex"])
            optionList.append(model)
        }
        readQueue.async {
            if !self.configOtherBlockOptions(optionList) {
                self.operationFailedBlock(with: "Config Other Block Options Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    /// 兼容 NSNumber 与十进制字符串（SDK 回包的 start/end 为字符串）
    private func intValue(_ value: Any?) -> Int {
        if let number = value as? NSNumber {
            return number.intValue
        }
        return Int(MKValid.safeString(value)) ?? 0
    }

    private func readOtherBlockOptions() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readOtherBlockOptions(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let list = result?["optionList"] as? [[String: Any]] ?? []
            for dic in list {
                let model = MKAKSwiftOtherBlockOptionModel()
                let type = MKValid.safeString(dic["type"])
                model.dataType = (type == "00" ? "" : type)
                model.minIndex = self.intValue(dic["start"])
                model.maxIndex = self.intValue(dic["end"])
                self.optionModelList.append(model)
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configOtherBlockOptions(_ optionsList: [MKAKSwiftOtherBlockOptionModel]) -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configOtherBlockOptions(optionsList, sucBlock: {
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
            let error = NSError(domain: "OtherContentParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
