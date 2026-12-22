//
//  MKAKSwiftModuleNotification.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/18.
//

import Foundation

/// AK 模块内部使用的通知名（SDK 层的通知名见 `MKAKSwiftDefines.swift`）
public extension Notification.Name {

    /// 返回扫描页面
    static let mk_ak_popToRootViewControllerNotification =
        Notification.Name("mk_ak_popToRootViewControllerNotification")

    /// DFU 升级完成后中央管理器被销毁
    static let mk_ak_centralDeallocNotification =
        Notification.Name("mk_ak_centralDeallocNotification")

    /// 进入 Debugger 模式
    static let mk_ak_startDebuggerMode = Notification.Name("mk_ak_startDebuggerMode")

    /// 退出 Debugger 模式
    static let mk_ak_stopDebuggerMode = Notification.Name("mk_ak_stopDebuggerMode")

    /// 需要关闭当前弹窗
    static let mk_ak_needDismissAlert = Notification.Name("mk_ak_needDismissAlert")

    /// DFU 升级开始
    static let mk_ak_startDfuProcessNotification =
        Notification.Name("mk_ak_startDfuProcessNotification")
}
