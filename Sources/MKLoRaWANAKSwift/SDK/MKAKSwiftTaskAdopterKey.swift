//
//  MKAKSwiftTaskAdopterKey.swift
//  MKLoRaWANAKSwiftSDK
//
//  Created by aa on 2026/12/18.
//

import Foundation

/// 任务解析字典的 key（对应 OC `mk_ak_totalNumKey` / `mk_ak_totalIndexKey` / `mk_ak_contentKey`）
public enum MKAKSwiftTaskAdopterKey {
    /// 分帧数据总条数
    public static let totalNum = "mk_ak_totalNumKey"
    /// 分帧数据当前序号
    public static let totalIndex = "mk_ak_totalIndexKey"
    /// 分帧数据内容
    public static let content = "mk_ak_contentKey"
}
