//
//  MKAKSwiftBleSettingsModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKAKSwiftBleSettingsModel: NSObject, MKLoRaSwiftBleSettingsPageProtocol {

    /// ADV Name
    public var advName: String = ""

    /*
     0,   //RadioTxPower:-46dBm
     1,   //-40dBm
     2,   //-28dBm
     3,   //-22dBm
     4,   //-20dBm
     5,   //-18dBm
     6,   //-16dBm
     7,   //-14dBm
     8,   //-12dBm
     9,   //-10dBm
     10,  //-9dBm
     11,  //-8dBm
     12,  //-7dBm
     13,  //-6dBm
     14,  //-5dBm
     15,  //-4dBm
     16,  //-3dBm
     17,  //-2dBm
     18,  //-1dBm
     19,  //0dBm
     20,  //1dBm
     21,  //2dBm
     22,  //3dBm
     23,  //4dBm
     24,  //5dBm
     25,  //6dBm
     26,  //7dBm
     27,  //8dBm
     */
    public var txPower: Int = 0

    /// ADV Interval
    public var interval: String = ""

    /// Beacon Mode
    public var beaconMode: Bool = false

    /// Broadcast Timeout
    public var timeout: String = ""

    /// Login Password
    public var needPassword: Bool = false

    /// Change Password 弹窗所需的控制器（weak 持有）
    public weak var settingsController: UIViewController?

    private let readQueue = DispatchQueue(label: "BleSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    private var passwordAsciiStr: String = ""

    private var confirmAsciiStr: String = ""

    // MARK: - MKLoRaSwiftBleSettingsPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readAdvName() {
                self.operationFailedBlock(with: "Read Device Name Error", block: failedBlock)
                return
            }
            if !self.readBroadcastTimeout() {
                self.operationFailedBlock(with: "Read Broadcast Timeout Error", block: failedBlock)
                return
            }
            if !self.readNeedPassword() {
                self.operationFailedBlock(with: "Read Need Password Error", block: failedBlock)
                return
            }
            if !self.readTxPower() {
                self.operationFailedBlock(with: "Read Tx Power Error", block: failedBlock)
                return
            }
            if !self.readAdvInterval() {
                self.operationFailedBlock(with: "Read Adv Interval Error", block: failedBlock)
                return
            }
            if !self.readBeaconMode() {
                self.operationFailedBlock(with: "Read Beacon Mode Error", block: failedBlock)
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
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configAdvName() {
                self.operationFailedBlock(with: "Config Device Name Error", block: failedBlock)
                return
            }
            if !self.configBroadcastTimeout() {
                self.operationFailedBlock(with: "Config Broadcast Timeout Error", block: failedBlock)
                return
            }
            if !self.configNeedPassword() {
                self.operationFailedBlock(with: "Config Need Password Error", block: failedBlock)
                return
            }
            if !self.configTxPower() {
                self.operationFailedBlock(with: "Config Tx Power Error", block: failedBlock)
                return
            }
            if !self.configAdvInterval() {
                self.operationFailedBlock(with: "Config Adv Interval Error", block: failedBlock)
                return
            }
            if !self.configBeaconMode() {
                self.operationFailedBlock(with: "Config Beacon Mode Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - MKLoRaSwiftBleSettingsPageProtocol optional

    public var hasLoginPassword: Bool {
        MKAKSwiftConnectModel.shared.hasPassword
    }

    public func bleSettingsPageTxPowerValues() -> [String] {
        ["-46dBm", "-40dBm", "-28dBm", "-22dBm", "-20dBm", "-18dBm",
         "-16dBm", "-14dBm", "-12dBm", "-10dBm", "-9dBm", "-8dBm",
         "-7dBm", "-6dBm", "-5dBm", "-4dBm", "-3dBm", "-2dBm",
         "-1dBm", "0dBm", "1dBm", "2dBm", "3dBm", "4dBm",
         "5dBm", "6dBm", "7dBm", "8dBm"]
    }

    public func bleSettingsPageTxPowerNoteText() -> String? {
        "(-46,-40,-28,-22,-20,-18,-16,-14,-12,-10,-9,-8,-7,-6,-5,-4,-3,-2,-1,0,1,2,3,4,5,6,7,8)"
    }

    public func bleSettingsPageDidSelectChangePassword() {
        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: {
        })

        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            Task { @MainActor in
                self?.setPasswordToDevice()
            }
        })
        let passwordField = MKSwiftAlertViewTextField(textValue: "",
                                                      placeholder: "Enter new password",
                                                      textFieldType: .normal,
                                                      maxLength: 8,
                                                      handler: { [weak self] text in
                                                          guard let self = self else { return }
                                                          self.passwordAsciiStr = text
                                                      })

        let confirmField = MKSwiftAlertViewTextField(textValue: "",
                                                     placeholder: "Enter new password again",
                                                     textFieldType: .normal,
                                                     maxLength: 8,
                                                     handler: { [weak self] text in
                                                         guard let self = self else { return }
                                                         self.confirmAsciiStr = text
                                                     })

        let msg = "Note:The password should be 8 characters."
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.addTextField(passwordField)
        alertView.addTextField(confirmField)
        alertView.showAlert(title: "Change Password",
                            message: msg,
                            notificationName: Notification.Name.mk_ak_needDismissAlert.rawValue)
    }

    // MARK: - Interface

    private func readAdvName() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readDeviceName(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.advName = result?["deviceName"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAdvName() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configDeviceName(advName, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBroadcastTimeout() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readBroadcastTimeout(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.timeout = result?["timeout"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBroadcastTimeout() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configBroadcastTimeout(Int(timeout) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNeedPassword() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readConnectationNeedPassword(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.needPassword = result?["need"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNeedPassword() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configNeedPassword(needPassword, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTxPower() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readTxPower(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.txPower = self.fetchTxPowerValue(result?["txPower"] as? String ?? "")
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTxPower() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configTxPower(MKAKSwiftTxPower(rawValue: txPower) ?? .neg4dBm, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAdvInterval() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readAdvInterval(sucBlock: { returnData in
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

    private func configAdvInterval() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configAdvInterval(Int(interval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBeaconMode() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_readBeaconStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.beaconMode = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBeaconMode() -> Bool {
        var success = false
        MKAKSwiftInterface.ak_configBeaconStatus(beaconMode, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - Private method

    @MainActor
    private func setPasswordToDevice() {
        let password = passwordAsciiStr
        let confirmpassword = confirmAsciiStr
        guard let settingView = settingsController?.view else { return }
        if !MKValid.isStringValid(password)
            || !MKValid.isStringValid(confirmpassword)
            || password.count != 8
            || confirmpassword.count != 8 {
            settingView.showCentralToast("The password should be 8 characters.Please try again.")
            return
        }
        if password != confirmpassword {
            settingView.showCentralToast("Password do not match! Please try again.")
            return
        }
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: settingView, isPenetration: false)
        MKAKSwiftInterface.ak_configPassword(password, sucBlock: { [weak self] in
            MKSwiftHudManager.shared.hide()
            guard let self = self else { return }
            self.settingsController?.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            guard let self = self else { return }
            self.settingsController?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "BleSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if advName.count > 16 {
            return false
        }
        guard MKValid.isStringValid(timeout),
              let timeoutValue = Int(timeout),
              timeoutValue >= 1,
              timeoutValue <= 60 else {
            return false
        }
        guard MKValid.isStringValid(interval),
              let intervalValue = Int(interval),
              intervalValue >= 1,
              intervalValue <= 100 else {
            return false
        }
        return true
    }

    private func fetchTxPowerValue(_ txPower: String) -> Int {
        switch txPower {
        case "-46dBm": return 0
        case "-40dBm": return 1
        case "-28dBm": return 2
        case "-22dBm": return 3
        case "-20dBm": return 4
        case "-18dBm": return 5
        case "-16dBm": return 6
        case "-14dBm": return 7
        case "-12dBm": return 8
        case "-10dBm": return 9
        case "-9dBm": return 10
        case "-8dBm": return 11
        case "-7dBm": return 12
        case "-6dBm": return 13
        case "-5dBm": return 14
        case "-4dBm": return 15
        case "-3dBm": return 16
        case "-2dBm": return 17
        case "-1dBm": return 18
        case "0dBm": return 19
        case "1dBm": return 20
        case "2dBm": return 21
        case "3dBm": return 22
        case "4dBm": return 23
        case "5dBm": return 24
        case "6dBm": return 25
        case "7dBm": return 26
        case "8dBm": return 27
        default: return 19 // 默认返回0dBm（索引19）
        }
    }
}
