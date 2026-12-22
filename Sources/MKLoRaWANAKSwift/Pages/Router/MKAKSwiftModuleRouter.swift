//
//  MKAKSwiftModuleRouter.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit

import MKLoRaSwiftCommonModule

/// 模块页面路由（替代 OC CTMediator 的 `Target_LoRaWANAK_Module`）
///
/// OC 通过 `Action_LoRaWANAK_Module_ScanController:` / `Action_LoRaWANAK_Module_AboutController:`
/// 对外提供页面，Swift 直接用静态方法返回控制器，宿主自行决定 push 还是 present。
@MainActor
public enum MKAKSwiftModuleRouter {

    /// 扫描页面
    public static func scanController() -> UIViewController {
        MKAKSwiftScanController()
    }

    /// 关于页面
    public static func aboutController() -> UIViewController {
        let vc = MKLoRaSwiftAboutController()
        vc.pageProtocol = MKAKSwiftAboutModel()
        return vc
    }
}
