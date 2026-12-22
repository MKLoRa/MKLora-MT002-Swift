//
//  MKAKSwiftLoRaSettingModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// LoRa 设置页面数据模型（对应 OC `MKAKLoRaSettingModel`）
public class MKAKSwiftLoRaSettingModel: MKLoRaSwiftSettingPageProtocol {

    /// 1:ABP,2:OTAA
    public var modem = 1

    /// OTAA模式/ABP模式
    public var devEUI = ""

    /// OTAA模式/ABP模式
    public var appEUI = ""

    /// OTAA模式
    public var appKey = ""

    /// OTAA模式/ABP模式
    public var devAddr = ""

    /// OTAA模式/ABP模式
    public var nwkSKey = ""

    /// OTAA模式/ABP模式
    public var appSKey = ""

    /// 0:AS923
    /// 1:AU915
    /// 2:CN470
    /// 3:CN779
    /// 4:EU433
    /// 5:EU868
    /// 6:KR920
    /// 7:IN865
    /// 8:US915
    /// 9:RU864
    /// 10:AS923-1
    /// 11:AS923-2
    /// 12:AS923-3
    /// 13:AS923-4
    public var region = 0

    /// 底部是否需要高级选项
    public var needAdvanceSetting = true

    /// 底部高级选项是否打开(needAdvanceSetting == true情况下)
    public var advancedStatus = false

    /// 当频段选择为US915、AU915和CN470时，CH设置项显示。
    public var CHL = 0

    /// 当频段选择为US915、AU915和CN470时，CH设置项显示。
    public var CHH = 0

    /// CN779, EU433, EU868, RU864
    public var dutyIsOn = false

    /// It is only used for CN470, CN779, EU433, EU868, KR920, IN865, RU864, AS923-1~4
    /// 0~15
    public var join: Int? = 0

    public var adrIsOn = false

    public var DRL: Int? = 0

    public var DRH: Int? = 0

    /// 1~255
    public var ackLimit: String? = ""

    /// 1~255
    public var ackDelay: String? = ""

    private let readQueue = DispatchQueue(label: "loraParamsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    // MARK: - public method

    /// 用户主动选择了region，底部高级设置需要按照需求设置为默认值
    public func configAdvanceSettingDefaultParams() {
        CHL = 0
        if region == 1 || region == 8 {
            //AU915、US915
            CHL = 8
            CHH = 15
        } else if region == 2 {
            //CN470
            CHL = 8
            CHH = 95
        } else if region == 3 || region == 4 || region == 5
            || region == 6 || region == 7 {
            //CN779、EU433、EU868、KR920、IN865
            CHH = 2
        } else if region == 0 || region == 9 || region == 10
            || region == 11 || region == 12 || region == 13 {
            //AS923、RU864、AS923-1~4
            CHH = 1
        }
        dutyIsOn = false

        adrIsOn = true
        if region == 0 || region == 1 || region == 10
            || region == 11 || region == 12 || region == 13 {
            //AS923、AU915、AS923-1~4
            join = 2
            DRL = 2
            DRH = 2
        } else {
            join = 0
            DRL = 0
            DRH = 0
        }
    }

    public func regionList() -> [String] {
        ["AS923",   // 0
         "AU915",   // 1
         "CN470",   // 2
         "CN779",   // 3
         "EU433",   // 4
         "EU868",   // 5
         "KR920",   // 6
         "IN865",   // 7
         "US915",   // 8
         "RU864",   // 9
         "AS923-1", // 10
         "AS923-2", // 11
         "AS923-3", // 12
         "AS923-4"  // 13
        ]
    }

    public func CHLValueList() -> [String] {
        if region == 1 || region == 8 {
            //AU915、US915
            return loadStringWithMaxValue(63)
        }
        if region == 2 {
            //CN470
            return loadStringWithMaxValue(95)
        }
        if region == 3 || region == 4 || region == 5
            || region == 6 || region == 7 {
            //CN779、EU433、EU868、KR920、IN865
            return loadStringWithMaxValue(2)
        }
        //RU864、AS923、AS923-1~4
        return loadStringWithMaxValue(1)
    }

    public func CHHValueList() -> [String] {
        let chlList = CHLValueList()
        guard CHL < chlList.count else { return [] }
        return Array(chlList[CHL...])
    }

    public func DRValueList() -> [String] {
        if region == 0 || region == 10
            || region == 11 || region == 12 || region == 13 {
            //AS923、AS923-1~4
            return ["2", "3", "4", "5"]
        }
        if region == 1 {
            //AU915
            return ["2", "3", "4", "5", "6"]
        }
        if region == 8 {
            //US915
            return loadStringWithMaxValue(4)
        }
        return loadStringWithMaxValue(5)
    }

    public func DRLValueList() -> [String] {
        DRValueList()
    }

    public func DRHValueList() -> [String] {
        let drlList = DRLValueList()
        var lowIndex = 0
        for (i, value) in drlList.enumerated() where DRL == Int(value) {
            lowIndex = i
            break
        }
        guard lowIndex < drlList.count else { return [] }
        return Array(drlList[lowIndex...])
    }

    // MARK: - readData

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readModem() {
                self.operationFailedBlockWithMsg("Read Modem Error", block: failedBlock)
                return
            }
            if !self.readRegion() {
                self.operationFailedBlockWithMsg("Read Region Error", block: failedBlock)
                return
            }
            if !self.readDevEUI() {
                self.operationFailedBlockWithMsg("Read DevEUI Error", block: failedBlock)
                return
            }
            if !self.readAppEUI() {
                self.operationFailedBlockWithMsg("Read AppEUI Error", block: failedBlock)
                return
            }
            if !self.readAppKey() {
                self.operationFailedBlockWithMsg("Read AppKey Error", block: failedBlock)
                return
            }
            if !self.readDevAddr() {
                self.operationFailedBlockWithMsg("Read Region Error", block: failedBlock)
                return
            }
            if !self.readAppSkey() {
                self.operationFailedBlockWithMsg("Read AppSKEY Error", block: failedBlock)
                return
            }
            if !self.readNwkSkey() {
                self.operationFailedBlockWithMsg("Read NWKSKEY Error", block: failedBlock)
                return
            }
            if !self.needAdvanceSetting {
                DispatchQueue.main.async {
                    sucBlock()
                }
                return
            }
            if self.region == 1 || self.region == 2 || self.region == 8 {
                //AU915、CN470、US915
                if !self.readCHValue() {
                    self.operationFailedBlockWithMsg("Read CH Error", block: failedBlock)
                    return
                }
            }
            //Duty-cycle
            if self.region == 3 || self.region == 4 || self.region == 5 || self.region == 9 {
                //CN779、EU433、EU868、RU864
                if !self.readDutyStatus() {
                    self.operationFailedBlockWithMsg("Read Duty Cycle Error", block: failedBlock)
                    return
                }
            }
            if self.region == 2 || self.region == 3 || self.region == 4
                || self.region == 5 || self.region == 6 || self.region == 7 || self.region == 9 {
                //CN470, CN779, EU433, EU868, KR920, IN865, RU864
                if !self.readJoinValue() {
                    self.operationFailedBlockWithMsg("Read Dr For Join Error", block: failedBlock)
                    return
                }
            }
            if !self.readUplinkStrategy() {
                self.operationFailedBlockWithMsg("Read Uplink  Strategy Error", block: failedBlock)
                return
            }
            if !self.readACKLimit() {
                self.operationFailedBlockWithMsg("Read ADR ACK LIMIT Error", block: failedBlock)
                return
            }
            if !self.readACKDelay() {
                self.operationFailedBlockWithMsg("Read ADR ACK DELAY Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - configData

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.checkParams() {
                self.operationFailedBlockWithMsg("Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }
            if !self.configModem() {
                self.operationFailedBlockWithMsg("Config Modem Error", block: failedBlock)
                return
            }
            if !self.configRegion() {
                self.operationFailedBlockWithMsg("Config Region Error", block: failedBlock)
                return
            }
            if !self.configDevEUI() {
                self.operationFailedBlockWithMsg("Config DevEUI Error", block: failedBlock)
                return
            }
            if !self.configAppEUI() {
                self.operationFailedBlockWithMsg("Config AppEUI Error", block: failedBlock)
                return
            }
            if self.modem == 1 {
                //ABP
                if !self.configDevAddr() {
                    self.operationFailedBlockWithMsg("Config Region Error", block: failedBlock)
                    return
                }
                if !self.configAppSkey() {
                    self.operationFailedBlockWithMsg("Config AppSKEY Error", block: failedBlock)
                    return
                }
                if !self.configNwkSkey() {
                    self.operationFailedBlockWithMsg("Config NWKSKEY Error", block: failedBlock)
                    return
                }
            } else if self.modem == 2 {
                //OTAA
                if !self.configAppKey() {
                    self.operationFailedBlockWithMsg("Config AppKey Error", block: failedBlock)
                    return
                }
            }

            if !self.needAdvanceSetting {
                if !self.restartDevice() {
                    self.operationFailedBlockWithMsg("Connect network error", block: failedBlock)
                    return
                }
                DispatchQueue.main.async {
                    sucBlock()
                }
                return
            }
            if self.region == 1 || self.region == 2 || self.region == 8 {
                //AU915、CN470、US915
                if !self.configCHValue() {
                    self.operationFailedBlockWithMsg("Config CH Error", block: failedBlock)
                    return
                }
            }
            if self.region == 3 || self.region == 4 || self.region == 5 || self.region == 9 {
                //CN779、EU433、EU868、RU864
                if !self.configDutyStatus() {
                    self.operationFailedBlockWithMsg("Config Duty Cycle Error", block: failedBlock)
                    return
                }
            }

            if self.region == 2 || self.region == 3 || self.region == 4
                || self.region == 5 || self.region == 6 || self.region == 7 || self.region == 9 {
                //CN470, CN779, EU433, EU868, KR920, IN865, RU864
                if !self.configJoinValue() {
                    self.operationFailedBlockWithMsg("Config DR For Join Error", block: failedBlock)
                    return
                }
            }
            if !self.configUplinkStrategy() {
                self.operationFailedBlockWithMsg("Config Uplink  Strategy Error", block: failedBlock)
                return
            }
            if !self.configACKLimit() {
                self.operationFailedBlockWithMsg("Config ADR ACK LIMIT Error", block: failedBlock)
                return
            }
            if !self.configACKDelay() {
                self.operationFailedBlockWithMsg("Config ADR ACK DELAY Error", block: failedBlock)
                return
            }
            if !self.restartDevice() {
                self.operationFailedBlockWithMsg("Connect network error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readModem() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readLorawanModem(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.modem = Int(MKValid.safeString(result?["modem"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configModem() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configModem(MKAKSwiftLoRaWANModem(rawValue: modem - 1) ?? .abp, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readRegion() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readLorawanRegion(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.region = Int(MKValid.safeString(result?["region"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configRegion() -> Bool {
        var success = false
        let region = MKAKSwiftLoRaWANRegion(rawValue: self.region) ?? .as923
        MKAKSwiftInterface.ak_configRegion(region, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDevEUI() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readLorawanDEVEUI(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.devEUI = MKValid.safeString(result?["devEUI"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDevEUI() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configDEVEUI(devEUI, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAppEUI() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readLorawanAPPEUI(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.appEUI = MKValid.safeString(result?["appEUI"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAppEUI() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configAPPEUI(appEUI, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAppKey() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readLorawanAPPKEY(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.appKey = MKValid.safeString(result?["appKey"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAppKey() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configAPPKEY(appKey, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDevAddr() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readLorawanDEVADDR(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.devAddr = MKValid.safeString(result?["devAddr"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDevAddr() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configDEVADDR(devAddr, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAppSkey() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readLorawanAPPSKEY(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.appSKey = MKValid.safeString(result?["appSkey"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAppSkey() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configAPPSKEY(appSKey, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNwkSkey() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readLorawanNWKSKEY(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.nwkSKey = MKValid.safeString(result?["nwkSkey"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNwkSkey() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configNWKSKEY(nwkSKey, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readCHValue() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readLorawanCH(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.CHL = Int(MKValid.safeString(result?["CHL"])) ?? 0
            self.CHH = Int(MKValid.safeString(result?["CHH"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configCHValue() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configCHL(CHL, CHH: CHH, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDutyStatus() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readLorawanDutyCycleStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.dutyIsOn = (result?["isOn"] as? Bool) ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDutyStatus() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configDutyCycleStatus(dutyIsOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readJoinValue() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readLorawanDR(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.join = Int(MKValid.safeString(result?["DR"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configJoinValue() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configDR(join ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readUplinkStrategy() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readLorawanUplinkStrategy(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.adrIsOn = (result?["isOn"] as? Bool) ?? false
            self.DRL = Int(MKValid.safeString(result?["DRL"])) ?? 0
            self.DRH = Int(MKValid.safeString(result?["DRH"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configUplinkStrategy() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configUplinkStrategy(adrIsOn,
                                                    transmissions: 1,
                                                    DRL: DRL ?? 0,
                                                    DRH: DRH ?? 0,
                                                    sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readACKLimit() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readLorawanADRACKLimit(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.ackLimit = MKValid.safeString(result?["value"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configACKLimit() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configLorawanADRACKLimit(Int(ackLimit ?? "") ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readACKDelay() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readLorawanADRACKDelay(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.ackDelay = MKValid.safeString(result?["value"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configACKDelay() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configLorawanADRACKDelay(Int(ackDelay ?? "") ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func restartDevice() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_restartDevice(sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - private method

    private func operationFailedBlockWithMsg(_ msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "loraParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func checkParams() -> Bool {
        //0:ABP,1:OTAA
        if modem != 1 && modem != 2 {
            return false
        }
        if !MKValid.isStringValid(devEUI) || devEUI.count != 16 {
            return false
        }
        if !MKValid.isStringValid(appEUI) || appEUI.count != 16 {
            return false
        }
        if modem == 1 {
            //ABP
            if !MKValid.isStringValid(devAddr) || devAddr.count != 8 {
                return false
            }
            if !MKValid.isStringValid(nwkSKey) || nwkSKey.count != 32 {
                return false
            }
            if !MKValid.isStringValid(appSKey) || appSKey.count != 32 {
                return false
            }
        } else {
            //OTAA
            if !MKValid.isStringValid(appKey) || appKey.count != 32 {
                return false
            }
        }
        if region < 0 || region > 13 {
            return false
        }

        if needAdvanceSetting {
            if region == 1 || region == 2 || region == 8 {
                //AU915、CN470、US915
                if CHL < 0 || CHL > 95 || CHH < CHL || CHH > 95 {
                    return false
                }
            }
            if region == 2 || region == 3 || region == 4
                || region == 5 || region == 6 || region == 7 || region == 9
                || region == 10 || region == 11 || region == 12 || region == 13 {
                //CN470、CN779、EU433、EU868、KR920、IN865、RU864、AS923-1~4
                if (join ?? 0) < 0 || (join ?? 0) > 5 {
                    return false
                }
            }
            if (DRL ?? 0) < 0 || (DRL ?? 0) > 6 || (DRH ?? 0) < (DRL ?? 0) || (DRH ?? 0) > 6 {
                return false
            }
            if !MKValid.isStringValid(ackLimit) || (Int(ackLimit ?? "") ?? 0) < 1 || (Int(ackLimit ?? "") ?? 0) > 255 {
                return false
            }
            if !MKValid.isStringValid(ackDelay) || (Int(ackDelay ?? "") ?? 0) < 1 || (Int(ackDelay ?? "") ?? 0) > 255 {
                return false
            }
        }
        return true
    }

    private func loadStringWithMaxValue(_ max: Int) -> [String] {
        var list: [String] = []
        for i in 0...max {
            list.append("\(i)")
        }
        return list
    }
}
