//
//  MKAKSwiftAboutModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// About 页面数据模型（对应 OC `MKAKAboutModel`）
public class MKAKSwiftAboutModel: MKLoRaSwiftAboutPageProtocol {

    public var appName = ""

    public var appVersionLabel = ""

    public var firmwareLabel = ""

    public init() {
        appName = "T002"
        // 与 OC 一致：App 版本号写死在模型里
        appVersionLabel = "APP Version:1.0.1"
        firmwareLabel = "FW Version:V1.0"
    }

    public var aboutIcon: UIImage? {
        MKAKSwiftResource.icon(name: "ak_aboutIcon")
    }

    public var bottomIcon: UIImage? {
        MKAKSwiftResource.icon(name: "ak_aboutBottomIcon")
    }
}
