//
//  MKAKSwiftInterface.swift
//  MKLoRaWANAKSwiftSDK
//
//  Created by aa on 2026/12/18.
//

import Foundation

/// AK SDK 对外接口（对应 OC `MKAKInterface`）
///
/// OC `MKAKInterface.h/.m` 中只有读取/通用类接口，因此：
/// - 读接口（155 个，设备信息、系统参数、电池、蓝牙参数、模式参数、扫描过滤、
///   LoRaWAN、辅助功能、定位参数）：全部在 `MKAKSwiftInterface+Read.swift`
/// - 配置写入接口（对应 OC `MKAKInterface+MKAKConfig`，147 个）：`MKAKSwiftInterface+Config.swift`
///
/// 读接口调用方式：
/// `MKAKSwiftInterface.ak_readXxx(sucBlock:failedBlock:)`
///
/// 写接口调用方式：
/// `MKAKSwiftInterface.ak_configXxx(...sucBlock:failedBlock:)`
///
/// 成功回调返回 `[String: Any]`（`msg` / `code` / `result`），其中 `result` 为解析后的数据字典，
/// 具体字段见各方法注释（与 OC 头文件保持一致）。
///
/// 注：OC 头文件中 `ad_configMagnetTurnOnMethod:`（`ad_` 为 `ak_` 笔误，OC `.m` 中实现为
/// `ak_configMagnetTurnOnMethod:`），Swift 侧统一为 `ak_configMagnetTurnOnMethod(_:sucBlock:failedBlock:)`。
public enum MKAKSwiftInterface {}
