//
//  CBPeripheral+MKAKSwiftAdd.swift
//  MKLoRaWANAKSwiftSDK
//
//  Created by aa on 2026/12/18.
//

import Foundation
@preconcurrency import CoreBluetooth

// MARK: - 关联对象 key

private var mk_ak_manufacturerKey: UInt8 = 0
private var mk_ak_seriesNumberKey: UInt8 = 0
private var mk_ak_deviceModelKey: UInt8 = 0
private var mk_ak_hardwareKey: UInt8 = 0
private var mk_ak_softwareKey: UInt8 = 0
private var mk_ak_firmwareKey: UInt8 = 0

private var mk_ak_passwordKey: UInt8 = 0
private var mk_ak_disconnectTypeKey: UInt8 = 0
private var mk_ak_customKey: UInt8 = 0
private var mk_ak_logKey: UInt8 = 0

private var mk_ak_passwordNotifySuccessKey: UInt8 = 0
private var mk_ak_disconnectTypeNotifySuccessKey: UInt8 = 0
private var mk_ak_customNotifySuccessKey: UInt8 = 0

// MARK: - CBPeripheral + AD 特征管理

public extension CBPeripheral {

    // MARK: - 系统信息特征（R）

    /// 厂商信息
    var mk_ak_manufacturer: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ak_manufacturerKey) as? CBCharacteristic
    }

    /// 产品型号
    var mk_ak_deviceModel: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ak_deviceModelKey) as? CBCharacteristic
    }

    /// 序列号
    var mk_ak_seriesNumber: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ak_seriesNumberKey) as? CBCharacteristic
    }

    /// 硬件版本
    var mk_ak_hardware: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ak_hardwareKey) as? CBCharacteristic
    }

    /// 软件版本
    var mk_ak_software: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ak_softwareKey) as? CBCharacteristic
    }

    /// 固件版本
    var mk_ak_firmware: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ak_firmwareKey) as? CBCharacteristic
    }

    // MARK: - 自定义特征

    /// 密码特征（W/N）
    var mk_ak_password: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ak_passwordKey) as? CBCharacteristic
    }

    /// 设备断开连接类型（N）
    var mk_ak_disconnectType: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ak_disconnectTypeKey) as? CBCharacteristic
    }

    /// 自定义数据（W/N）
    var mk_ak_custom: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ak_customKey) as? CBCharacteristic
    }

    /// 日志特征（N）
    var mk_ak_log: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ak_logKey) as? CBCharacteristic
    }

    // MARK: - 特征更新

    /// 发现服务后，更新对应服务下的特征
    func mk_ak_updateCharacter(with service: CBService) {
        guard let characteristicList = service.characteristics else { return }
        if service.uuid == CBUUID(string: "180A") {
            // 设备信息
            for characteristic in characteristicList {
                switch characteristic.uuid {
                case CBUUID(string: "2A24"):
                    objc_setAssociatedObject(self, &mk_ak_deviceModelKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A25"):
                    objc_setAssociatedObject(self, &mk_ak_seriesNumberKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A26"):
                    objc_setAssociatedObject(self, &mk_ak_firmwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A27"):
                    objc_setAssociatedObject(self, &mk_ak_hardwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A28"):
                    objc_setAssociatedObject(self, &mk_ak_softwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A29"):
                    objc_setAssociatedObject(self, &mk_ak_manufacturerKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                default:
                    break
                }
            }
            return
        }
        if service.uuid == CBUUID(string: "AA00") {
            // 自定义
            for characteristic in characteristicList {
                switch characteristic.uuid {
                case CBUUID(string: "AA00"):
                    objc_setAssociatedObject(self, &mk_ak_passwordKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case CBUUID(string: "AA01"):
                    objc_setAssociatedObject(self, &mk_ak_disconnectTypeKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case CBUUID(string: "AA02"):
                    objc_setAssociatedObject(self, &mk_ak_customKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case CBUUID(string: "AA04"):
                    objc_setAssociatedObject(self, &mk_ak_logKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                default:
                    break
                }
            }
            return
        }
    }

    /// 监听通知成功的回调
    func mk_ak_updateCurrentNotifySuccess(_ characteristic: CBCharacteristic) {
        switch characteristic.uuid {
        case CBUUID(string: "AA00"):
            objc_setAssociatedObject(self, &mk_ak_passwordNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        case CBUUID(string: "AA01"):
            objc_setAssociatedObject(self, &mk_ak_disconnectTypeNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        case CBUUID(string: "AA02"):
            objc_setAssociatedObject(self, &mk_ak_customNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        default:
            break
        }
    }

    /// 是否已经可以正常通信
    func mk_ak_connectSuccess() -> Bool {
        let passwordSuccess = (objc_getAssociatedObject(self, &mk_ak_passwordNotifySuccessKey) as? Bool) ?? false
        let disconnectTypeSuccess = (objc_getAssociatedObject(self, &mk_ak_disconnectTypeNotifySuccessKey) as? Bool) ?? false
        let customSuccess = (objc_getAssociatedObject(self, &mk_ak_customNotifySuccessKey) as? Bool) ?? false
        guard passwordSuccess, disconnectTypeSuccess, customSuccess else {
            return false
        }
        guard mk_ak_manufacturer != nil,
              mk_ak_deviceModel != nil,
              mk_ak_hardware != nil,
              mk_ak_software != nil,
              mk_ak_firmware != nil else {
            return false
        }
        guard mk_ak_password != nil,
              mk_ak_disconnectType != nil,
              mk_ak_custom != nil,
              mk_ak_log != nil else {
            return false
        }
        return true
    }

    /// 断开连接后清空缓存的特征
    func mk_ak_setNil() {
        objc_setAssociatedObject(self, &mk_ak_manufacturerKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ak_seriesNumberKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ak_deviceModelKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ak_hardwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ak_softwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ak_firmwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)

        objc_setAssociatedObject(self, &mk_ak_passwordKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ak_disconnectTypeKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ak_customKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ak_logKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)

        objc_setAssociatedObject(self, &mk_ak_passwordNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ak_disconnectTypeNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ak_customNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }
}
