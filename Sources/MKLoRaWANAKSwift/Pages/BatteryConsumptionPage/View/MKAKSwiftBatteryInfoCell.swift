//
//  MKAKSwiftBatteryInfoCell.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Model

public class MKAKSwiftBatteryInfoCellModel {

    public var msg: String = ""

    /// 设备工作时间 (Unit: s)
    public var workTimes: String = ""

    /// 蓝牙广播次数
    public var advCount: String = ""

    /// 三轴传感器睡眠时间 (Unit: s)
    public var axisSleepTime: String = ""

    /// 三轴传感器唤醒时间 (Unit: s)
    public var axisWakeupTimes: String = ""

    /// 蓝牙定位时间 (Unit: s)
    public var blePositionTimes: String = ""

    /// 指示灯工作时间 (Unit: s)
    public var indicatorTime: String = ""

    /// 运动静态上传报告次数
    public var motionStaticUploadReportTime: String = ""

    /// 运动移动上传报告次数
    public var motionMoveUploadReportTime: String = ""

    /// LoRaWAN发送次数
    public var loraSendCount: String = ""

    /// LoRaWAN发送接收功耗 (Unit: mAS)
    public var loraPowerConsumption: String = ""

    /// 电池总消耗 (Unit: 0.001mAH)
    public var batteryPower: String = ""

    public init() {}

    /// 对齐 OC `mk_modelSetWithJSON:`
    public func setValuesWithJSON(_ json: [String: Any]) {
        workTimes = MKValid.safeString(json["workTimes"])
        advCount = MKValid.safeString(json["advCount"])
        axisSleepTime = MKValid.safeString(json["axisSleepTime"])
        axisWakeupTimes = MKValid.safeString(json["axisWakeupTimes"])
        blePositionTimes = MKValid.safeString(json["blePositionTimes"])
        indicatorTime = MKValid.safeString(json["indicatorTime"])
        motionStaticUploadReportTime = MKValid.safeString(json["motionStaticUploadReportTime"])
        motionMoveUploadReportTime = MKValid.safeString(json["motionMoveUploadReportTime"])
        loraSendCount = MKValid.safeString(json["loraSendCount"])
        loraPowerConsumption = MKValid.safeString(json["loraPowerConsumption"])
        batteryPower = MKValid.safeString(json["batteryPower"])
    }
}

// MARK: - Cell

public class MKAKSwiftBatteryInfoCell: MKSwiftBaseCell {

    public var dataModel: MKAKSwiftBatteryInfoCellModel? {
        didSet {
            updateContent()
        }
    }

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> MKAKSwiftBatteryInfoCell {
        let identifier = "MKAKSwiftBatteryInfoCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKAKSwiftBatteryInfoCell {

            return cell

        }

        return MKAKSwiftBatteryInfoCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Initialization

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(workTimeLabel)
        contentView.addSubview(advCountLabel)
        contentView.addSubview(axisSleepTimeLabel)
        contentView.addSubview(axisWakeupTimesLabel)
        contentView.addSubview(blePositionTimesLabel)
        contentView.addSubview(indicatorTimeLabel)
        contentView.addSubview(motionStaticUploadReportTimeLabel)
        contentView.addSubview(motionMoveUploadReportTimeLabel)
        contentView.addSubview(loraSendCountLabel)
        contentView.addSubview(loraPowerConsumptionLabel)
        contentView.addSubview(batteryPowerLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Layout

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalToSuperview().offset(10)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }

        workTimeLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.msgLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        advCountLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.workTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        axisSleepTimeLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.advCountLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        axisWakeupTimesLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.axisSleepTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        blePositionTimesLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.axisWakeupTimesLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        indicatorTimeLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.blePositionTimesLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        motionStaticUploadReportTimeLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.indicatorTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        motionMoveUploadReportTimeLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.motionStaticUploadReportTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        loraSendCountLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.motionMoveUploadReportTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        loraPowerConsumptionLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.loraSendCountLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        batteryPowerLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.loraPowerConsumptionLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
    }

    // MARK: - Private method

    private func updateContent() {
        guard let dataModel = dataModel else { return }

        msgLabel.text = MKValid.safeString(dataModel.msg)
        workTimeLabel.text = MKValid.safeString(dataModel.workTimes) + " s"
        advCountLabel.text = MKValid.safeString(dataModel.advCount) + " times"
        axisSleepTimeLabel.text = MKValid.safeString(dataModel.axisSleepTime) + " s"
        axisWakeupTimesLabel.text = MKValid.safeString(dataModel.axisWakeupTimes) + " s"
        blePositionTimesLabel.text = MKValid.safeString(dataModel.blePositionTimes) + " s"
        indicatorTimeLabel.text = MKValid.safeString(dataModel.indicatorTime) + " s"
        motionStaticUploadReportTimeLabel.text = MKValid.safeString(dataModel.motionStaticUploadReportTime) + " peices of payload 1"
        motionMoveUploadReportTimeLabel.text = MKValid.safeString(dataModel.motionMoveUploadReportTime) + " peices of payload 2"
        loraSendCountLabel.text = MKValid.safeString(dataModel.loraSendCount) + " times"
        loraPowerConsumptionLabel.text = MKValid.safeString(dataModel.loraPowerConsumption) + " mAS"
        batteryPowerLabel.text = String(format: "%.3f %@",
                                        Double(Int(dataModel.batteryPower) ?? 0) * 0.001,
                                        "mAH")

        setNeedsLayout()
    }

    // MARK: - UI Components

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(15)
        return label
    }()

    private lazy var workTimeLabel = fetchValueLabel()

    private lazy var advCountLabel = fetchValueLabel()

    private lazy var axisSleepTimeLabel = fetchValueLabel()

    private lazy var axisWakeupTimesLabel = fetchValueLabel()

    private lazy var blePositionTimesLabel = fetchValueLabel()

    private lazy var indicatorTimeLabel = fetchValueLabel()

    private lazy var motionStaticUploadReportTimeLabel = fetchValueLabel()

    private lazy var motionMoveUploadReportTimeLabel = fetchValueLabel()

    private lazy var loraSendCountLabel = fetchValueLabel()

    private lazy var loraPowerConsumptionLabel = fetchValueLabel()

    private lazy var batteryPowerLabel = fetchValueLabel()

    private func fetchValueLabel() -> UILabel {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(13)
        return label
    }
}
