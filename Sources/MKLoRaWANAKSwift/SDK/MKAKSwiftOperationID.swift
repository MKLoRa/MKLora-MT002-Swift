//
//  MKAKSwiftOperationID.swift
//  MKLoRaWANAKSwiftSDK
//
//  Created by aa on 2026/12/21.
//

import Foundation

/// 通信任务 ID（对应 OC `mk_ak_taskOperationID`）
public enum MKAKSwiftTaskOperationID: Int, CaseIterable, Sendable {
    case `default` = 0
    /// 读取产品型号
    case readDeviceModel = 1
    /// 读取固件版本
    case readFirmware = 2
    /// 读取硬件类型
    case readHardware = 3
    /// 读取软件版本
    case readSoftware = 4
    /// 读取厂商信息
    case readManufacturer = 5
    /// 读取产品类型
    case readDeviceType = 6
    /// 读取mac地址
    case readMacAddress = 7
    /// 读取时区
    case readTimeZone = 8
    /// 读取设备心跳间隔
    case readHeartbeatInterval = 9
    /// 读取指示灯开关状态
    case readIndicatorSettings = 10
    /// 读取磁铁开机方式选择
    case readMagnetTurnOnMethod = 11
    /// 读取霍尔关机功能
    case readHallPowerOffStatus = 12
    /// 读取关机信息上报状态
    case readShutdownPayloadStatus = 13
    /// 读取三轴唤醒条件
    case readThreeAxisWakeupConditions = 14
    /// 读取运动检测判断条件
    case readThreeAxisMotionParameters = 15
    /// 读取三轴传感器总开关
    case readThreeAxisSensorStatus = 16
    /// 读取电池电量
    case readBatteryVoltage = 17
    /// 读取产测状态
    case readPCBAStatus = 18
    /// 读取自检故障原因
    case readSelftestStatus = 19
    /// 读取电池电量消耗
    case readBatteryInformation = 20
    /// 读取上一周期电池电量消耗
    case readLastCycleBatteryInformation = 21
    /// 读取所有周期电池电量消耗
    case readAllCycleBatteryInformation = 22
    /// 读取低电触发心跳开关状态
    case readLowPowerPayloadStatus = 23
    /// 读取低电状态下低电信息包上报间隔
    case readLowPowerPayloadInterval = 24
    /// 读取LORA低电判定条件-电压值
    case readLowPowerLoRaVoltageThreshold = 25
    /// 读取LORA低电判定条件-最小采样间隔
    case readLowPowerLoRaMinSampleInterval = 26
    /// 读取LORA低电判定条件-连续采样次数
    case readLowPowerLoRaSampleTimes = 27
    /// 读取连接是否需要密码
    case readConnectationNeedPassword = 28
    /// 读取连接密码
    case readPassword = 29
    /// 读取蓝牙广播超时时间
    case readBroadcastTimeout = 30
    /// 读取Beacon模式开关
    case readBeaconStatus = 31
    /// 读取广播间隔
    case readAdvInterval = 32
    /// 读取蓝牙TX Power
    case readTxPower = 33
    /// 读取广播名称
    case readDeviceName = 34
    /// 读取工作模式
    case readWorkMode = 35
    /// 读取待机模式定位策略
    case readStandbyModePositioningStrategy = 36
    /// 读取定期模式定位策略
    case readPeriodicModePositioningStrategy = 37
    /// 读取定期模式上报间隔
    case readPeriodicModeReportInterval = 38
    /// 读取定时模式定位策略
    case readTimingModePositioningStrategy = 39
    /// 读取定时模式时间点
    case readTimingModeReportingTimePoint = 40
    /// 读取运动模式-运动开始事件信息开关
    case readMotionModeEventsNotifyEventOnStart = 41
    /// 读取运动模式-运动开始定位开关
    case readMotionModeEventsFixOnStart = 42
    /// 读取运动开始定位策略
    case readMotionModePosStrategyOnStart = 43
    /// 读取运动开始定位上报次数
    case readMotionModeNumberOfFixOnStart = 44
    /// 读取运动模式-运动中事件信息开关
    case readMotionModeEventsNotifyEventInTrip = 45
    /// 读取运动模式-运动中定位开关
    case readMotionModeEventsFixInTrip = 46
    /// 读取运动中定位策略
    case readMotionModePosStrategyInTrip = 47
    /// 读取运动中定位间隔
    case readMotionModeReportIntervalInTrip = 48
    /// 读取运动模式-运动结束事件信息开关
    case readMotionModeEventsNotifyEventOnEnd = 49
    /// 读取运动模式-运动结束定位开关
    case readMotionModeEventsFixOnEnd = 50
    /// 读取运动结束定位策略
    case readMotionModePosStrategyOnEnd = 51
    /// 读取运动结束定位间隔
    case readMotionModeReportIntervalOnEnd = 52
    /// 读取运动结束定位次数
    case readMotionModeNumberOfFixOnEnd = 53
    /// 读取运动结束判断时间
    case readMotionModeTripEndTimeout = 54
    /// 读取运动模式-静止定位开关
    case readMotionModeEventsFixOnStationaryState = 55
    /// 读取运动静止状态定位策略
    case readPosStrategyOnStationary = 56
    /// 读取运动禁止状态上报间隔
    case readReportIntervalOnStationary = 57
    /// 读取定时+定期模式-定位策略
    case readTimeSegmentedModeStrategy = 58
    /// 读取定时+定期模式-定时时间段
    case readTimeSegmentedModeTimePeriodSetting = 59
    /// 读取扫描PHY过滤
    case readScanningPHYType = 60
    /// 读取RSSI过滤规则
    case readRssiFilterValue = 61
    /// 读取广播内容过滤逻辑
    case readFilterRelationship = 62
    /// 读取过滤设备类型开关
    case readFilterTypeStatus = 63
    /// 读取精准过滤MAC开关
    case readFilterByMacPreciseMatch = 64
    /// 读取反向过滤MAC开关
    case readFilterByMacReverseFilter = 65
    /// 读取MAC过滤列表
    case readFilterMACAddressList = 66
    /// 读取精准过滤ADV Name开关
    case readFilterByAdvNamePreciseMatch = 67
    /// 读取反向过滤ADV Name开关
    case readFilterByAdvNameReverseFilter = 68
    /// 读取ADV Name过滤列表
    case readFilterAdvNameList = 69
    /// 读取iBeacon类型过滤开关
    case readFilterByBeaconStatus = 70
    /// 读取iBeacon类型Major范围
    case readFilterByBeaconMajorRange = 71
    /// 读取iBeacon类型Minor范围
    case readFilterByBeaconMinorRange = 72
    /// 读取iBeacon类型UUID
    case readFilterByBeaconUUID = 73
    /// 读取UID类型过滤开关
    case readFilterByUIDStatus = 74
    /// 读取UID类型过滤的Namespace ID
    case readFilterByUIDNamespaceID = 75
    /// 读取UID类型过滤的Instance ID
    case readFilterByUIDInstanceID = 76
    /// 读取URL类型过滤开关
    case readFilterByURLStatus = 77
    /// 读取URL过滤的内容
    case readFilterByURLContent = 78
    /// 读取TLM过滤开关
    case readFilterByTLMStatus = 79
    /// 读取TLM过滤类型
    case readFilterByTLMVersion = 80
    /// 读取BXP-iBeacon类型过滤开关
    case readFilterByBXPBeaconStatus = 81
    /// 读取BXP-iBeacon类型Major范围
    case readFilterByBXPBeaconMajorRange = 82
    /// 读取BXP-iBeacon类型Minor范围
    case readFilterByBXPBeaconMinorRange = 83
    /// 读取BXP-iBeacon类型UUID
    case readFilterByBXPBeaconUUID = 84
    /// 读取BeaconX Pro-ACC设备过滤开关
    case readBXPAccFilterStatus = 85
    /// 读取BeaconX Pro-T&H设备过滤开关
    case readBXPTHFilterStatus = 86
    /// 读取BXP-DeviceInfo过滤条件开关
    case readBXPDeviceInfoFilterStatus = 87
    /// 读取BXP-Button过滤条件开关
    case readBXPButtonFilterStatus = 88
    /// 读取BXP-Button报警过滤开关
    case readBXPButtonAlarmFilterStatus = 89
    /// 读取BXP-T&S TagID类型开关
    case readFilterByBXPTagIDStatus = 90
    /// 读取BXP-T&S TagID类型精准过滤tagID开关
    case readPreciseMatchTagIDStatus = 91
    /// 读取读取BXP-T&S TagID类型反向过滤tagID开关
    case readReverseFilterTagIDStatus = 92
    /// 读取BXP-T&S TagID过滤规则
    case readFilterBXPTagIDList = 93
    /// 读取BXP-TOF设备过滤开关
    case readFilterBXPTofStatus = 94
    /// 读取BXP-TOF设备过滤MFG code
    case readFilterBXPTofMfgCodeList = 95
    /// 读取PIR过滤开关
    case readFilterByPirStatus = 96
    /// 读取PIR设备过滤sensor_detection_status
    case readFilterByPirDetectionStatus = 97
    /// 读取PIR设备过滤sensor_sensitivity
    case readFilterByPirSensorSensitivity = 98
    /// 读取PIR设备过滤door_status
    case readFilterByPirDoorStatus = 99
    /// 读取PIR设备过滤delay_response_status
    case readFilterByPirDelayResponseStatus = 100
    /// 读取PIR设备Major过滤范围
    case readFilterByPirMajorRange = 101
    /// 读取PIR设备Minor过滤范围
    case readFilterByPirMinorRange = 102
    /// 读取NanoBeaconInfo类型过滤开关
    case readFilterByNanoBeaconStatus = 103
    /// 读取NanoBeaconInfo类型过滤ADV TYPE
    case readFilterByNanoBeaconAdvType = 104
    /// 读取NanoBeaconInfo类型过滤Trigger Status
    case readFilterByNanoBeaconTriggerStatus = 105
    /// 读取Other过滤条件开关
    case readFilterByOtherStatus = 106
    /// 读取iBeacon上报内容
    case readBeaconContent = 107
    /// 读取UID上报内容
    case readUIDContent = 108
    /// 读取URL上报内容
    case readURLContent = 109
    /// 读取TLM上报内容
    case readTLMContent = 110
    /// 读取BXP-ACC上报内容
    case readBXPACCContent = 111
    /// 读取BXP-T&H上报内容
    case readBXPTHContent = 112
    /// 读取BXP-DeviceInfo上报内容
    case readBXPDeviceInfoContent = 113
    /// 读取BXP-Tag上报内容
    case readBXPTagContent = 114
    /// 读取BXP-Tof上报内容
    case readBXPTofContent = 115
    /// 读取BXP-Pir上报内容
    case readBXPPirContent = 116
    /// 读取BXP-iBeacon上报内容
    case readBXPBeaconContent = 117
    /// 读取BXP-Button上报内容
    case readBXPButtonContent = 118
    /// 读取NanoBeacon上报内容
    case readNanoBeaconContent = 119
    /// 读取Ohter Type Block Options
    case readOtherBlockOptions = 120
    /// 读取Other过滤条件的逻辑关系
    case readFilterByOtherRelationship = 121
    /// 读取Other的过滤条件列表
    case readFilterByOtherConditions = 122
    /// 读取蓝牙定位机制
    case readBluetoothFixMechanism = 123
    /// 读取蓝牙定位超时时间
    case readBlePositioningTimeout = 124
    /// 读取蓝牙定位成功MAC数量
    case readBlePositioningNumberOfMac = 125
    /// 读取蓝牙beacon电压上报开关
    case readBeaconVoltageReportInBleFix = 126
    /// 关机
    case powerOff = 127
    /// 配置设备重新入网
    case restartDevice = 128
    /// 设备恢复出厂设置
    case factoryReset = 129
    /// 配置时间戳
    case configDeviceTime = 130
    /// 配置时区
    case configTimeZone = 131
    /// 配置设备心跳间隔
    case configHeartbeatInterval = 132
    /// 配置指示灯开关状态
    case configIndicatorSettings = 133
    /// 配置配置磁铁开机方式选择
    case configMagnetTurnOnMethod = 134
    /// 配置霍尔关机功能
    case configHallPowerOffStatus = 135
    /// 配置关机信息上报状态
    case configShutdownPayloadStatus = 136
    /// 配置三轴唤醒条件
    case configThreeAxisWakeupConditions = 137
    /// 配置运动检测判断
    case configThreeAxisMotionParameters = 138
    /// 配置三轴传感器总开关
    case configThreeAxisSensorStatus = 139
    /// 清除电池电量数据
    case batteryReset = 140
    /// 配置低电触发心跳开关状态
    case configLowPowerPayloadStatus = 141
    /// 配置低电状态下低电信息包上报间隔
    case configLowPowerPayloadInterval = 142
    /// 配置LoRa低电判断条件:低电电压值
    case configLowPowerLoRaVoltageThreshold = 143
    /// 配置LoRa低电判断条件:最小采样间隔
    case configLowPowerLoRaMinSampleInterval = 144
    /// 配置LoRa低电判断条件:连续采样次数
    case configLowPowerLoRaSampleTimes = 145
    /// 配置是否需要连接密码
    case configNeedPassword = 146
    /// 配置连接密码
    case configPassword = 147
    /// 配置蓝牙广播超时时间
    case configBroadcastTimeout = 148
    /// 配置Beacon模式开关
    case configBeaconStatus = 149
    /// 配置广播间隔
    case configAdvInterval = 150
    /// 配置蓝牙TX Power
    case configTxPower = 151
    /// 配置蓝牙广播名称
    case configDeviceName = 152
    /// 配置工作模式
    case configWorkMode = 153
    /// 配置待机模式定位策略
    case configStandbyModePositioningStrategy = 154
    /// 配置定期模式定位策略
    case configPeriodicModePositioningStrategy = 155
    /// 配置定期模式上报间隔
    case configPeriodicModeReportInterval = 156
    /// 配置定时模式定位策略
    case configTimingModePositioningStrategy = 157
    /// 配置定时模式时间点
    case configTimingModeReportingTimePoint = 158
    /// 配置运动模式-运动开始事件信息开关
    case configMotionModeEventsNotifyEventOnStart = 159
    /// 配置运动模式-运动开始定位开关
    case configMotionModeEventsFixOnStart = 160
    /// 配置运动开始定位策略
    case configMotionModePosStrategyOnStart = 161
    /// 配置运动开始定位上报次数
    case configMotionModeNumberOfFixOnStart = 162
    /// 配置运动模式-运动中事件信息开关
    case configMotionModeEventsNotifyEventInTrip = 163
    /// 配置运动模式-运动中定位开关
    case configMotionModeEventsFixInTrip = 164
    /// 配置运动中定位策略
    case configMotionModePosStrategyInTrip = 165
    /// 配置运动中定位间隔
    case configMotionModeReportIntervalInTrip = 166
    /// 配置运动模式-运动结束事件信息开关
    case configMotionModeEventsNotifyEventOnEnd = 167
    /// 配置运动模式-运动结束定位开关
    case configMotionModeEventsFixOnEnd = 168
    /// 配置运动结束定位策略
    case configMotionModePosStrategyOnEnd = 169
    /// 配置运动结束定位间隔
    case configMotionModeReportIntervalOnEnd = 170
    /// 配置运动结束定位次数
    case configMotionModeNumberOfFixOnEnd = 171
    /// 配置运动结束判断时间
    case configMotionModeTripEndTimeout = 172
    /// 配置运动模式-静止定位开关
    case configMotionModeEventsFixOnStationaryState = 173
    /// 配置运动静止状态定位策略
    case configPosStrategyOnStationary = 174
    /// 配置运动禁止状态上报间隔
    case configReportIntervalOnStationary = 175
    /// 配置定时+定期模式-定位策略
    case configTimeSegmentedModeStrategy = 176
    /// 配置定时+定期模式-定时时间段
    case configTimeSegmentedModeTimePeriodSetting = 177
    /// 配置扫描PHY过滤
    case configScanningPHYType = 178
    /// 配置rssi过滤规则
    case configRssiFilterValue = 179
    /// 配置广播内容过滤逻辑
    case configFilterRelationship = 180
    /// 配置精准过滤MAC开关
    case configFilterByMacPreciseMatch = 181
    /// 配置反向过滤MAC开关
    case configFilterByMacReverseFilter = 182
    /// 配置MAC过滤规则
    case configFilterMACAddressList = 183
    /// 配置精准过滤Adv Name开关
    case configFilterByAdvNamePreciseMatch = 184
    /// 配置反向过滤Adv Name开关
    case configFilterByAdvNameReverseFilter = 185
    /// 配置Adv Name过滤规则
    case configFilterAdvNameList = 186
    /// 配置iBeacon类型过滤开关
    case configFilterByBeaconStatus = 187
    /// 配置iBeacon类型过滤的Major范围
    case configFilterByBeaconMajor = 188
    /// 配置iBeacon类型过滤的Minor范围
    case configFilterByBeaconMinor = 189
    /// 配置iBeacon类型过滤的UUID
    case configFilterByBeaconUUID = 190
    /// 配置UID类型过滤的开关状态
    case configFilterByUIDStatus = 191
    /// 配置UID类型过滤的Namespace ID
    case configFilterByUIDNamespaceID = 192
    /// 配置UID类型过滤的Instance ID
    case configFilterByUIDInstanceID = 193
    /// 配置URL类型过滤的开关状态
    case configFilterByURLStatus = 194
    /// 配置URL类型过滤的内容
    case configFilterByURLContent = 195
    /// 配置TLM过滤开关
    case configFilterByTLMStatus = 196
    /// 配置TLM过滤数据类型
    case configFilterByTLMVersion = 197
    /// 配置BXP-iBeacon类型过滤开关
    case configFilterByBXPBeaconStatus = 198
    /// 配置BXP-iBeacon类型过滤的Major范围
    case configFilterByBXPBeaconMajor = 199
    /// 配置BXP-iBeacon类型过滤的Minor范围
    case configFilterByBXPBeaconMinor = 200
    /// 配置BXP-iBeacon类型过滤的UUID
    case configFilterByBXPBeaconUUID = 201
    /// 配置BeaconX Pro-ACC设备过滤开关
    case configBXPAccFilterStatus = 202
    /// 配置BeaconX Pro-TH设备过滤开关
    case configBXPTHFilterStatus = 203
    /// 配置BXP-DeviceInfo过滤开关
    case configFilterByBXPDeviceInfoStatus = 204
    /// 配置BXP-Button过滤开关
    case configFilterByBXPButtonStatus = 205
    /// 配置BXP-Button类型过滤内容
    case configFilterByBXPButtonAlarmStatus = 206
    /// 配置BXP-T&S TagID类型过滤开关
    case configFilterByBXPTagIDStatus = 207
    /// 配置BXP-T&S TagID类型精准过滤Tag-ID开关
    case configPreciseMatchTagIDStatus = 208
    /// 配置BXP-T&S TagID类型反向过滤Tag-ID开关
    case configReverseFilterTagIDStatus = 209
    /// 配置BXP-T&S TagID过滤规则
    case configFilterBXPTagIDList = 210
    /// 配置BXP-TOF设备过滤开关
    case configFilterByTofStatus = 211
    /// 配置BXP-TOF设备过滤开关
    case configFilterBXPTofList = 212
    /// 配置PIR设备过滤开关
    case configFilterByPirStatus = 213
    /// 配置PIR设备过滤sensor_detection_status
    case configFilterByPirDetectionStatus = 214
    /// 配置PIR设备过滤sensor_sensitivity
    case configFilterByPirSensorSensitivity = 215
    /// 配置PIR设备过滤door_status
    case configFilterByPirDoorStatus = 216
    /// 配置PIR设备过滤delay_response_status
    case configFilterByPirDelayResponseStatus = 217
    /// 配置PIR设备Major过滤范围
    case configFilterByPirMajor = 218
    /// 配置PIR设备Minor过滤范围
    case configFilterByPirMinor = 219
    /// 配置NanoBeaconInfo类型过滤开关
    case configFilterByNanoBeaconStatus = 220
    /// 配置NanoBeaconInfo类型过滤ADV TYPE
    case configFilterByNanoBeaconAdvType = 221
    /// 配置NanoBeaconInfo类型过滤Trigger Status
    case configFilterByNanoBeaconTriggerStatus = 222
    /// 配置iBeacon上报内容
    case configBeaconContent = 223
    /// 配置UID上报内容
    case configUIDContent = 224
    /// 配置URL上报内容
    case configURLContent = 225
    /// 配置TLM上报内容
    case configTLMContent = 226
    /// 配置BXP-ACC
    case configBXPACCContent = 227
    /// 配置BXP-TH
    case configBXPTHContent = 228
    /// 配置BXP-Device Info
    case configBXPDeviceInfoContent = 229
    /// 配置BXP-Tag
    case configBXPTagContent = 230
    /// 配置BXP-Tof
    case configBXPTofContent = 231
    /// 配置BXP-Pir
    case configBXPPirContent = 232
    /// 配置BXP-iBeacon
    case configBXPBeaconContent = 233
    /// 配置BXP-Button
    case configBXPButtonContent = 234
    /// 配置NanoBeacon
    case configNanoBeaconContent = 235
    /// 配置Other Block Data
    case configOtherBlockOptions = 236
    /// 配置Other过滤关系开关
    case configFilterByOtherStatus = 237
    /// 配置Other过滤条件逻辑关系
    case configFilterByOtherRelationship = 238
    /// 配置Other过滤条件列表
    case configFilterByOtherConditions = 239
    /// 连接设备时候发送密码
    case connectPassword = 240
    /// 读取LoRaWAN网络状态
    case readLorawanNetworkStatus = 241
    /// 读取LoRaWAN频段
    case readLorawanRegion = 242
    /// 读取LoRaWAN入网类型
    case readLorawanModem = 243
    /// 读取LoRaWAN DEVEUI
    case readLorawanDEVEUI = 244
    /// 读取LoRaWAN APPEUI
    case readLorawanAPPEUI = 245
    /// 读取LoRaWAN APPKEY
    case readLorawanAPPKEY = 246
    /// 读取LoRaWAN DEVADDR
    case readLorawanDEVADDR = 247
    /// 读取LoRaWAN APPSKEY
    case readLorawanAPPSKEY = 248
    /// 读取LoRaWAN NWKSKEY
    case readLorawanNWKSKEY = 249
    /// 读取ADR_ACK_LIMIT
    case readLorawanADRACKLimit = 250
    /// 读取ADR_ACK_DELAY
    case readLorawanADRACKDelay = 251
    /// 读取LoRaWAN CH
    case readLorawanCH = 252
    /// 读取LoRaWAN DR
    case readLorawanDR = 253
    /// 读取LoRaWAN数据发送策略
    case readLorawanUplinkStrategy = 254
    /// 读取dutycyle
    case readLorawanDutyCycleStatus = 255
    /// 读取同步时间同步间隔
    case readLorawanDevTimeSyncInterval = 256
    /// 读取网络确认间隔
    case readLorawanNetworkCheckInterval = 257
    /// 读取心跳包上行配置
    case readHeartbeatPayloadData = 258
    /// 读取低电信息包上行配置
    case readLowPowerPayloadData = 259
    /// 读取事件信息包上行配置
    case readEventPayloadData = 260
    /// 读取定位包上行配置
    case readPositioningPayloadData = 261
    /// 读取震动检测包上行配置
    case readShockPayloadData = 262
    /// 读取闲置检测包上行配置
    case readManDownDetectionPayloadData = 263
    /// 读取下行请求定位策略
    case readDownlinkPositioningStrategy = 264
    /// 读取震动检测状态
    case readShockDetectionStatus = 265
    /// 读取震动检测阈值
    case readShockThresholds = 266
    /// 读取震动上法间隔
    case readShockDetectionReportInterval = 267
    /// 读取震动次数判断间隔
    case readShockTimeout = 268
    /// 读取闲置功能使能
    case readManDownDetection = 269
    /// 读取闲置超时时间
    case readIdleDetectionTimeout = 270
    /// 配置LoRaWAN的region
    case configRegion = 271
    /// 配置LoRaWAN的入网类型
    case configModem = 272
    /// 配置LoRaWAN的devEUI
    case configDEVEUI = 273
    /// 配置LoRaWAN的appEUI
    case configAPPEUI = 274
    /// 配置LoRaWAN的appKey
    case configAPPKEY = 275
    /// 配置LoRaWAN的DevAddr
    case configDEVADDR = 276
    /// 配置LoRaWAN的APPSKEY
    case configAPPSKEY = 277
    /// 配置LoRaWAN的NwkSKey
    case configNWKSKEY = 278
    /// 配置ADR_ACK_LIMIT
    case configLorawanADRACKLimit = 279
    /// 配置ADR_ACK_DELAY
    case configLorawanADRACKDelay = 280
    /// 配置LoRaWAN的CH值
    case configCHValue = 281
    /// 配置LoRaWAN的DR值
    case configDRValue = 282
    /// 配置LoRaWAN数据发送策略
    case configUplinkStrategy = 283
    /// 配置LoRaWAN的duty cycle
    case configDutyCycleStatus = 284
    /// 配置LoRaWAN的同步指令间隔
    case configTimeSyncInterval = 285
    /// 配置LoRaWAN的LinkCheckReq间隔
    case configNetworkCheckInterval = 286
    /// 配置心跳包上行配置
    case configHeartbeatPayload = 287
    /// 配置低电信息包上行配置
    case configLowPowerPayload = 288
    /// 配置事件信息包上行配置
    case configEventPayloadWithMessageType = 289
    /// 配置定位包上行配置
    case configPositioningPayload = 290
    /// 配置震动检测包上行配置
    case configShockPayload = 291
    /// 配置闲置检测包上行配置
    case configManDownDetectionPayload = 292
    /// 配置下行请求定位策略
    case configDownlinkPositioningStrategyy = 293
    /// 配置震动检测使能
    case configShockDetectionStatus = 294
    /// 配置震动检测阈值
    case configShockThresholds = 295
    /// 配置震动上发间隔
    case configShockDetectionReportInterval = 296
    /// 配置震动次数判断间隔
    case configShockTimeout = 297
    /// 配置闲置功能使能
    case configManDownDetectionStatus = 298
    /// 配置闲置超时时间
    case configIdleDetectionTimeout = 299
    /// 闲置状态清除
    case configIdleStutasReset = 300
    /// 配置蓝牙定位机制
    case configBluetoothFixMechanism = 301
    /// 配置蓝牙定位超时时间
    case configBlePositioningTimeout = 302
    /// 配置蓝牙定位mac数量
    case configBlePositioningNumberOfMac = 303
    /// 配置蓝牙beacon电压上报开关
    case configBeaconVoltageReportInBleFixStatus = 304
}
