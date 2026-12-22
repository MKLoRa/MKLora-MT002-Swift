# MT002 iOS SDK & UI Guide (Swift)

* This package only supports devices based on MT002.
* It is the Swift version of the Objective-C module `MKLoRaWAN-AK`, and contains **both the SDK layer and the UI layer**.

## Contents

| Folder | Description |
| --- | --- |
| `Sources/MKLoRaWANAKSwift/SDK` | SDK layer: scanning, connection, data reading and device configuration |
| `Sources/MKLoRaWANAKSwift/Common` | Shared objects: bundle resource, connect model, cloud service injection point, notification names |
| `Sources/MKLoRaWANAKSwift/Pages` | UI layer: scan page, tab bar page, general/device/LoRa settings pages |
| `Sources/MKLoRaWANAKSwift/Assets` | Image resources (`ak_*`) |

## Design instructions

* We divide the communications between SDK and devices into two stages: Scanning stage, Connection stage.
* For ease of understanding, let's take a look at the related classes and the relationships between them.

`MKAAKSwiftCentralManager`: global manager, check system's bluetooth status, listen status changes, the most important is scan and connect to devices;

`MKAAKSwiftInterface`: when the device is successfully connected, the device data can be read through the interfaces in `MKAAKSwiftInterface+Read.swift`;

`MKAAKSwiftInterface` (Config): when the device is successfully connected, you can configure the device through the interfaces in `MKAAKSwiftInterface+Config.swift`;

## Scanning Stage

In this stage, `MKAAKSwiftCentralManager` will scan and analyze the advertisement data of MT002 devices.

Each scanned device is reported as a dictionary:

```swift
[
    "rssi": -55,                        // Int, RSSI
    "peripheral": CBPeripheral,         // the peripheral, use it to connect
    "deviceName": "MT002",           // String, local name
    "deviceType": "00",                 // String, "00": LR1110, "10": L76
    "txPower": -55,                     // Int (dBm), may be "" if not advertised
    "voltage": "3.333",                 // String, V
    "triggerMode": "1",                 // String
    "lowPower": false,                  // Bool, low power status
    "needPassword": true,               // Bool, whether a password is required to connect
    "macAddress": "AA:BB:CC:DD:EE:FF",  // String
    "connectable": true                 // Bool
]
```

## Connection Stage

The device broadcast information includes whether a password is required when connecting.

1. Enter the password to connect, then call the following method to connect:
   `connectPeripheral(_:password:sucBlock:failedBlock:)`
2. You do not need to enter a password to connect, call the following method to connect:
   `connectPeripheral(_:sucBlock:failedBlock:)`

# Get Started

### Development environment:

* Xcode 16 or higher;
* iOS 18.0 or higher (the package declares `platforms: [.iOS(.v18)]`).

### Import to Project

Swift Package Manager

`MKLoRaWANAKSwift` is available through Swift Package Manager. Add the following line to your `Package.swift` dependencies:

```swift
.package(url: "https://github.com/MKLoRa/MKLora-MT002-Swift.git", branch: "main")
```

Or add it via Xcode: File → Add Package Dependencies... and enter the repository URL.

Then import the module:

```swift
import MKLoRaWANAKSwift
```

Add the bluetooth usage description to your `Info.plist`:

```xml
<key>NSBluetoothAlwaysUsageDescription</key>
<string>Bluetooth is required to communicate with the device.</string>
```

## Dependencies

| Package | Purpose |
| --- | --- |
| `MKSwiftBleModule` | BLE base central manager |
| `MKBaseSwiftModule` | Macros / helpers (font, color, layout, validation) |
| `MKSwiftCustomUI` | Base view controller, base table view, cells, alert, picker, HUD |
| `MKLoRaSwiftCommonModule` | Shared LoRa pages (LoRa, LoRa settings, BLE settings, device info, debugger, OTA, about) |
| `SnapKit` | Auto layout |
| `IQKeyboardManagerSwift` | Keyboard avoiding (replaces `MLInputDodger`) |

## Start Developing (SDK)

### Get the shared instance of the manager

```swift
let manager = MKAAKSwiftCentralManager.shared
```

#### 1. Start scanning task to find devices around you

Set the scan delegate and implement the related delegate methods:

```swift
manager.delegate = self
```

```swift
extension ViewController: MKAAKSwiftCentralManagerScanDelegate {

    func mk_ak_receiveDevice(_ deviceModel: [String: Any]) {
        // deviceModel is described in "Scanning Stage"
    }

    func mk_ak_startScan() {}

    func mk_ak_stopScan() {}
}
```

Start / stop scanning:

```swift
manager.startScan()
manager.stopScan()
```

#### 2. Connect to device

```swift
/// Connect device function
/// - Parameters:
///   - peripheral: peripheral
///   - password: Device connection password, 8 characters long ascii code
public func connectPeripheral(_ peripheral: CBPeripheral?,
                              password: String,
                              sucBlock: @escaping (CBPeripheral) -> Void,
                              failedBlock: @escaping (Error) -> Void)

/// Connect device function (no password)
public func connectPeripheral(_ peripheral: CBPeripheral?,
                              sucBlock: @escaping (CBPeripheral) -> Void,
                              failedBlock: @escaping (Error) -> Void)
```

```swift
let peripheral = deviceModel["peripheral"] as? CBPeripheral
MKAAKSwiftCentralManager.shared.connectPeripheral(peripheral,
                                                 password: "12345678",
                                                 sucBlock: { peripheral in
    // connected
}, failedBlock: { error in
    // (error as NSError).userInfo["errorInfo"]
})
```

Disconnect the device:

```swift
MKAAKSwiftCentralManager.shared.disconnect()
```

#### 3. Get state

```swift
// .enable / .unable
let status = MKAAKSwiftCentralManager.shared.centralStatus()

// .unknow / .connecting / .connected / .connectedFailed / .disconnect
let connectStatus = MKAAKSwiftCentralManager.shared.connectStatus
```

Notifications:

* `mk_ak_centralManagerStateChangedNotification` — the bluetooth status of the phone changes.
* `mk_ak_peripheralConnectStateChangedNotification` — the device connection status changes.
* `mk_ak_deviceDisconnectTypeNotification` — the disconnect reason, read `userInfo["type"]`:

```swift
@objc private func disconnectTypeNotification(_ note: Notification) {
    let type = note.userInfo?["type"] as? String
    /*
     After connecting the device, if no password is entered within one minute, it returns 0x01.
     The device has no data communication for three consecutive minutes, it returns 0x02,
     and the shutdown protocol is sent to make the device shut down and return 0x03.
     Reset the device, return 0x04. After successful password change, it returns 0x05.
     */
}
```

#### 4. Monitor the log of device operation

```swift
let success = MKAAKSwiftCentralManager.shared.notifyLogData(true)
MKAAKSwiftCentralManager.shared.logDelegate = self
```

```swift
extension ViewController: MKAAKSwiftCentralManagerLogDelegate {

    func mk_ak_receiveLog(_ deviceLog: String) {
        // deviceLog is an ASCII string.
    }
}
```

#### 5. Read data from the device

All read interfaces are declared in `MKAAKSwiftInterface+Read.swift`. Every interface uses the same callback style:

```swift
MKAAKSwiftInterface.ak_readDeviceModel(sucBlock: { returnData in
    if let result = returnData as? [String: Any],
       let data = result["result"] as? [String: Any] {
        print(data)
    }
}, failedBlock: { error in
    // handle error
})
```

```swift
// Read the mac address: {"macAddress": "AA:BB:CC:DD:EE:FF"}
MKAAKSwiftInterface.ak_readMacAddress(sucBlock: { returnData in
}, failedBlock: { error in
})

// Read the alarm reporting data logic by alarm type
MKAAKSwiftInterface.ak_readAlarmReportingDataLogic(.type1, sucBlock: { returnData in
}, failedBlock: { error in
})
```

Read interfaces are grouped as follows (the full list and the returned dictionary of each interface are documented in the source file):

| Group | Count | Examples |
| --- | --- | --- |
| Device Service Information | 5 | `ak_readDeviceModel`, `ak_readFirmware`, `ak_readHardware`, `ak_readSoftware`, `ak_readManufacturer` |
| System | 11 | `ak_readMacAddress`, `ak_readTimeZone`, `ak_readHeartbeatInterval`, `ak_readIndicatorSettings`, `ak_readMagnetTurnOnMethod` |
| Battery | 12 | `ak_readBatteryVoltage`, `ak_readLowPowerPayloadStatus`, `ak_readLowPowerAlarmVoltageThreshold` |
| Bluetooth | 7 | `ak_readAdvInterval`, `ak_readTxPower`, `ak_readDeviceName`, `ak_readConnectationNeedPassword` |
| LoRaWAN | 21 | `ak_readLorawanRegion`, `ak_readLorawanModem`, `ak_readLorawanDEVEUI`, `ak_readLorawanAPPEUI`, `ak_readLorawanAPPKEY`, `ak_readLorawanCH`, `ak_readLorawanDR` |
| Alarm | 9 | `ak_readAlarmFunctionSwitch`, `ak_readAlarmReportInterval`, `ak_readAlarmReportingDataLogic`, `ak_readAlarmExitLongPressTime` |

#### 6. Configure the device

All configuration interfaces are declared in `MKAAKSwiftInterface+Config.swift`:

```swift
MKAAKSwiftInterface.ak_configDeviceName("MT002", sucBlock: {
    // success
}, failedBlock: { error in
    // failure
})

MKAAKSwiftInterface.ak_configLorawanRegion(.eu868, sucBlock: {
}, failedBlock: { error in
})
```

## Start Developing (UI)

### Entry point

`MKAAKSwiftModuleRouter` replaces the Objective-C `CTMediator` target:

```swift
// Scan page (the root page of the module)
let scanController = MKAAKSwiftModuleRouter.scanController()

// About page
let aboutController = MKAAKSwiftModuleRouter.aboutController()
```

Or create it directly:

```swift
let controller = MKAAKSwiftScanController()
let navController = MKSwiftBaseNavigationController(rootViewController: controller)
window?.rootViewController = navController
```

### Page flow

```
MKAAKSwiftScanController
        │  (password verification + connect)
        ▼
MKAAKSwiftTabBarController
        ├── LORA    : MKLoRaSwiftController      + MKAAKSwiftLoRaPageModel
        ├── GENERAL : MKAAKSwiftGeneralController  → Alarm Report Settings / Bluetooth Settings
        └── DEVICE  : MKAAKSwiftDeviceSettingController
                       ├── Battery Consumption Information
                       ├── Indicator Settings
                       ├── On/Off Settings
                       ├── Debugger Mode
                       ├── Firmware Update (DFU)
                       └── Selftest (triple tap on the device information area)
```

Pages implemented in this package:

| Page | Controller |
| --- | --- |
| Scan | `MKAAKSwiftScanController` |
| Tab bar | `MKAAKSwiftTabBarController` |
| General settings | `MKAAKSwiftGeneralController` |
| Device settings | `MKAAKSwiftDeviceSettingController` |
| Alarm report settings | `MKAAKSwiftAlarmReportSettingsController` |
| Alarm type settings (V1.0.7+) | `MKAAKSwiftAlarmTypeSettingsV107Controller` |
| Alarm type settings | `MKAAKSwiftAlarmTypeSettingsController` |
| Battery consumption | `MKAAKSwiftBatteryConsumptionController` |
| Indicator settings | `MKAAKSwiftIndicatorSettingsController` |
| On/Off settings | `MKAAKSwiftOnOffSettingsController` |
| Message type | `MKAAKSwiftMessageTypeController` |
| Selftest | `MKAAKSwiftSelftestController` |

Pages shared with other LoRa products come from `MKLoRaSwiftCommonModule`, for example
`MKLoRaSwiftController`, `MKLoRaSwiftFullSettingController`, `MKLoRaSwiftApplicationController`,
`MKLoRaSwiftBleSettingsController`, `MKLoRaSwiftDeviceInfoController`, `MKLoRaSwiftDebuggerController`
and `MKLoRaSwiftUpdateController`. Each of them accepts a `pageProtocol` object that is implemented by
this package (`MKAAKSwiftLoRaPageModel`, `MKAAKSwiftLoRaSettingModel`, `MKAAKSwiftLoRaAppSettingModel`,
`MKAAKSwiftBleSettingsModel`, `MKAAKSwiftDeviceInfoModel`, `MKAAKSwiftDebuggerModel`, `MKAAKSwiftUpdateModel`).

### Cloud service (MOKO IoT DM)

The Objective-C module depends on `MKIoTDM_iOS` for login and for creating devices on the cloud.
The Swift package does not bundle that module; instead the capability is injected:

```swift
MKAAKSwiftCloudService.shared.service = MyCloudService()
```

`MKAAKSwiftCloudServiceProtocol` requires `account`, `isLoggedIn`, `showLogin(from:completion:)`,
`showLogout(from:completion:)` and `addLoRaDevice(params:sucBlock:failedBlock:)`.
When no implementation is injected, the LoRa settings page works in "not logged in" mode and
`Server Platform` related operations report an error.

### Keyboard handling

`MLInputDodger` is replaced by `IQKeyboardManagerSwift`. Pages that contain text fields call
`MKLoRaSwiftKeyboardManager.registerDodgeView(view)` in `viewDidLoad`, the same way as
`MKLoRaSwiftCommonModule`.

## Migration notes (Objective-C → Swift)

| Objective-C | Swift |
| --- | --- |
| `MKADCentralManager` | `MKAAKSwiftCentralManager` |
| `MKADInterface` / `MKADInterface+MKADConfig` | `MKAAKSwiftInterface` / `MKAAKSwiftInterface+Config` |
| `MKADXxxController` / `Model` / `Cell` | `MKAAKSwiftXxxController` / `Model` / `Cell` |
| `protocol` property of a controller | `pageProtocol` |
| `LOADICON(@"MKLoRaWAN-AK", ..., @"ak_xxxIcon.png")` | `MKAAKSwiftResource.icon(name: "ak_xxxIcon")` |
| `CTMediator` target `Target_LoRaWANAD_Module` | `MKAAKSwiftModuleRouter` |
| `MKADTabBarController.delegate` | `MKAAKSwiftTabBarController.adDelegate` |
| `MKIoTDM_iOS` | `MKAAKSwiftCloudService` injection point |
| `MLInputDodger` | `IQKeyboardManagerSwift` |
| Masonry | SnapKit |

## Changelog

### 1.0.0

* First Swift release, converted from the Objective-C module `MKLoRaWAN-AK`.
* SDK layer: 121 interfaces, 78 read operations and 74 configuration branches.
* UI layer: scan page, tab bar page and all MT002 specific settings pages.
