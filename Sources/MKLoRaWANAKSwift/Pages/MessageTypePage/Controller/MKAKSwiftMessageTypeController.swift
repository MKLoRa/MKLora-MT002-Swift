//
//  MKAKSwiftMessageTypeController.swift
//  MKLoRaWANAKSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKAKSwiftMessageTypeController: MKSwiftBaseViewController {

    public var dataModel = MKAKSwiftMessageTypeModel()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextButtonCellModel] = []

    private var section1List: [MKSwiftTextButtonCellModel] = []

    private var section2List: [MKSwiftTextButtonCellModel] = []

    private var section3List: [MKSwiftTextButtonCellModel] = []

    private var section4List: [MKSwiftTextButtonCellModel] = []

    private var section5List: [MKSwiftTextButtonCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDatasFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    // MARK: - interface

    private func readDatasFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.loadSectionDatas()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func saveDataToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        dataModel.configData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()
        loadSection4Datas()
        loadSection5Datas()

        for _ in 0 ..< 6 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel1 = MKSwiftTextButtonCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Heartbeat Payload Type"
        cellModel1.dataList = ["Unconfirmed", "Confirmed"]
        cellModel1.dataListIndex = dataModel.heartbeatType
        section0List.append(cellModel1)

        let cellModel2 = MKSwiftTextButtonCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Max Retransmission Times"
        cellModel2.dataList = ["0", "1", "2", "3"]
        cellModel2.dataListIndex = dataModel.heartbeatMaxTimes
        section0List.append(cellModel2)
    }

    private func loadSection1Datas() {
        let cellModel1 = MKSwiftTextButtonCellModel()
        cellModel1.index = 2
        cellModel1.msg = "Low-Power Payload Type"
        cellModel1.dataList = ["Unconfirmed", "Confirmed"]
        cellModel1.dataListIndex = dataModel.lowPowerType
        section1List.append(cellModel1)

        let cellModel2 = MKSwiftTextButtonCellModel()
        cellModel2.index = 3
        cellModel2.msg = "Max Retransmission Times"
        cellModel2.dataList = ["0", "1", "2", "3"]
        cellModel2.dataListIndex = dataModel.lowPowerMaxTimes
        section1List.append(cellModel2)
    }

    private func loadSection2Datas() {
        let cellModel1 = MKSwiftTextButtonCellModel()
        cellModel1.index = 4
        cellModel1.msg = "Event Payload Type"
        cellModel1.dataList = ["Unconfirmed", "Confirmed"]
        cellModel1.dataListIndex = dataModel.eventType
        section2List.append(cellModel1)

        let cellModel2 = MKSwiftTextButtonCellModel()
        cellModel2.index = 5
        cellModel2.msg = "Max Retransmission Times"
        cellModel2.dataList = ["0", "1", "2", "3"]
        cellModel2.dataListIndex = dataModel.eventMaxTimes
        section2List.append(cellModel2)
    }

    private func loadSection3Datas() {
        let cellModel1 = MKSwiftTextButtonCellModel()
        cellModel1.index = 6
        cellModel1.msg = "Positioning Payload Type"
        cellModel1.dataList = ["Unconfirmed", "Confirmed"]
        cellModel1.dataListIndex = dataModel.positionType
        section3List.append(cellModel1)

        let cellModel2 = MKSwiftTextButtonCellModel()
        cellModel2.index = 7
        cellModel2.msg = "Max Retransmission Times"
        cellModel2.dataList = ["0", "1", "2", "3"]
        cellModel2.dataListIndex = dataModel.positionMaxTimes
        section3List.append(cellModel2)
    }

    private func loadSection4Datas() {
        let cellModel1 = MKSwiftTextButtonCellModel()
        cellModel1.index = 8
        cellModel1.msg = "Shock Payload Type"
        cellModel1.dataList = ["Unconfirmed", "Confirmed"]
        cellModel1.dataListIndex = dataModel.shockType
        section4List.append(cellModel1)

        let cellModel2 = MKSwiftTextButtonCellModel()
        cellModel2.index = 9
        cellModel2.msg = "Max Retransmission Times"
        cellModel2.dataList = ["0", "1", "2", "3"]
        cellModel2.dataListIndex = dataModel.shockMaxTimes
        section4List.append(cellModel2)
    }

    private func loadSection5Datas() {
        let cellModel1 = MKSwiftTextButtonCellModel()
        cellModel1.index = 10
        cellModel1.msg = "Man Down Detection Payload Type"
        cellModel1.dataList = ["Unconfirmed", "Confirmed"]
        cellModel1.dataListIndex = dataModel.manDownType
        section5List.append(cellModel1)

        let cellModel2 = MKSwiftTextButtonCellModel()
        cellModel2.index = 11
        cellModel2.msg = "Max Retransmission Times"
        cellModel2.dataList = ["0", "1", "2", "3"]
        cellModel2.dataListIndex = dataModel.manDownTMaxTimes
        section5List.append(cellModel2)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Message Type Settings"
        rightButton.setImage(MKAKSwiftResource.icon(name: "ak_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKAKSwiftMessageTypeController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        cellModel(indexPath)?.cellHeightWithContentWidth(MKScreen.width) ?? 0
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        10
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let header = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        header.headerModel = headerList[section]
        return header
    }
}

// MARK: - UITableViewDataSource
extension MKAKSwiftMessageTypeController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case 0:
            return (dataModel.heartbeatType == 1) ? section0List.count : 1
        case 1:
            return (dataModel.lowPowerType == 1) ? section1List.count : 1
        case 2:
            return (dataModel.eventType == 1) ? section2List.count : 1
        case 3:
            return (dataModel.positionType == 1) ? section3List.count : 1
        case 4:
            return (dataModel.shockType == 1) ? section4List.count : 1
        case 5:
            return (dataModel.manDownType == 1) ? section5List.count : 1
        default:
            return 0
        }
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
        cell.dataModel = cellModel(indexPath)
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
extension MKAKSwiftMessageTypeController: MKSwiftTextButtonCellDelegate {

    /// 右侧按钮点击触发的回调事件
    /// - Parameters:
    ///   - index: 当前cell所在的index
    ///   - dataListIndex: 点击按钮选中的dataList里面的index
    ///   - value: dataList[dataListIndex]
    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        switch index {
        case 0:
            // Heartbeat Payload Type
            let cellModel = section0List[0]
            cellModel.dataListIndex = dataListIndex
            dataModel.heartbeatType = dataListIndex
            tableView.reloadSections(IndexSet(integer: 0), with: .none)
        case 1:
            // Max Retransmission Times
            let cellModel = section0List[1]
            cellModel.dataListIndex = dataListIndex
            dataModel.heartbeatMaxTimes = dataListIndex
        case 2:
            // Low-Power Payload Type
            let cellModel = section1List[0]
            cellModel.dataListIndex = dataListIndex
            dataModel.lowPowerType = dataListIndex
            tableView.reloadSections(IndexSet(integer: 1), with: .none)
        case 3:
            // Max Retransmission Times
            let cellModel = section1List[1]
            cellModel.dataListIndex = dataListIndex
            dataModel.lowPowerMaxTimes = dataListIndex
        case 4:
            // Event Payload Type
            let cellModel = section2List[0]
            cellModel.dataListIndex = dataListIndex
            dataModel.eventType = dataListIndex
            tableView.reloadSections(IndexSet(integer: 2), with: .none)
        case 5:
            // Max Retransmission Times
            let cellModel = section2List[1]
            cellModel.dataListIndex = dataListIndex
            dataModel.eventMaxTimes = dataListIndex
        case 6:
            // Positioning Payload Type
            let cellModel = section3List[0]
            cellModel.dataListIndex = dataListIndex
            dataModel.positionType = dataListIndex
            tableView.reloadSections(IndexSet(integer: 3), with: .none)
        case 7:
            // Max Retransmission Times
            let cellModel = section3List[1]
            cellModel.dataListIndex = dataListIndex
            dataModel.positionMaxTimes = dataListIndex
        case 8:
            // Shock Payload Type
            let cellModel = section4List[0]
            cellModel.dataListIndex = dataListIndex
            dataModel.shockType = dataListIndex
            tableView.reloadSections(IndexSet(integer: 4), with: .none)
        case 9:
            // Max Retransmission Times
            let cellModel = section4List[1]
            cellModel.dataListIndex = dataListIndex
            dataModel.shockMaxTimes = dataListIndex
        case 10:
            // Man Down Detection Payload Type
            let cellModel = section5List[0]
            cellModel.dataListIndex = dataListIndex
            dataModel.manDownType = dataListIndex
            tableView.reloadSections(IndexSet(integer: 5), with: .none)
        case 11:
            // Max Retransmission Times
            let cellModel = section5List[1]
            cellModel.dataListIndex = dataListIndex
            dataModel.manDownTMaxTimes = dataListIndex
        default:
            break
        }
    }
}

// MARK: - Private method
extension MKAKSwiftMessageTypeController {

    private func cellModel(_ indexPath: IndexPath) -> MKSwiftTextButtonCellModel? {
        switch indexPath.section {
        case 0:
            return section0List[indexPath.row]
        case 1:
            return section1List[indexPath.row]
        case 2:
            return section2List[indexPath.row]
        case 3:
            return section3List[indexPath.row]
        case 4:
            return section4List[indexPath.row]
        case 5:
            return section5List[indexPath.row]
        default:
            return nil
        }
    }
}
