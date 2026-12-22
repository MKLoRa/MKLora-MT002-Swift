//
//  MKAKSwiftPayloadContentModel.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKLoRaSwiftCommonModule

/// 负载内容选择页数据模型（对应 OC `MKAKPayloadContentModel`）
public class MKAKSwiftPayloadContentModel: NSObject, MKLoRaSwiftPayloadContentPageProtocol {

    public func beaconContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftBeaconContentController()
        vc.pageProtocol = MKAKSwiftBeaconContentModel()
        return vc
    }

    public func uidContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftUIDContentController()
        vc.pageProtocol = MKAKSwiftUIDContentModel()
        return vc
    }

    public func urlContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftURLContentController()
        vc.pageProtocol = MKAKSwiftURLContentModel()
        return vc
    }

    public func tlmContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftTLMContentController()
        vc.pageProtocol = MKAKSwiftTLMContentModel()
        return vc
    }

    public func bxpBeaconContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftBXPBeaconContentController()
        vc.pageProtocol = MKAKSwiftBXPBeaconContentModel()
        return vc
    }

    public func bxpInfoContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftBXPInfoContentController()
        vc.pageProtocol = MKAKSwiftBXPInfoContentModel()
        return vc
    }

    public func bxpAccContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftBXPAccContentController()
        vc.pageProtocol = MKAKSwiftBXPAccContentModel()
        return vc
    }

    public func bxpTHContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftBXPTHContentController()
        vc.pageProtocol = MKAKSwiftBXPTHContentModel()
        return vc
    }

    public func bxpButtonContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftBXPButtonContentController()
        vc.pageProtocol = MKAKSwiftBXPButtonContentModel()
        return vc
    }

    public func bxpTagContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftBXPTagContentController()
        vc.pageProtocol = MKAKSwiftBXPTagContentModel()
        return vc
    }

    public func otherContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftOtherTypeContentController()
        vc.pageProtocol = MKAKSwiftOtherTypeContentModel()
        return vc
    }

    public func tofContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftTofContentController()
        vc.pageProtocol = MKAKSwiftTofContentModel()
        return vc
    }

    public func pirContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftPirContentController()
        vc.pageProtocol = MKAKSwiftPirContentModel()
        return vc
    }

    public func nanoBeaconContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftNanoBeaconContentController()
        vc.pageProtocol = MKAKSwiftNanoBeaconContentModel()
        return vc
    }
}
