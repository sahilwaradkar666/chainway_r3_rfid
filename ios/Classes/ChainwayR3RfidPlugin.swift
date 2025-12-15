import Flutter
import UIKit

public class ChainwayR3RfidPlugin: NSObject, FlutterPlugin, FlutterStreamHandler {
    // MARK: - Properties
    private var bleManager: BleManager?
    private var tagEventSink: FlutterEventSink?
    private var bleDeviceEventSink: FlutterEventSink?

    // MARK: - Plugin Registration
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "chainway_r3_rfid", binaryMessenger: registrar.messenger())
        let tagEventChannel = FlutterEventChannel(name: "chainway_r3_rfid/tags", binaryMessenger: registrar.messenger())
        let bleEventChannel = FlutterEventChannel(name: "chainway_r3_rfid/ble_devices", binaryMessenger: registrar.messenger())

        let instance = ChainwayR3RfidPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)

        tagEventChannel.setStreamHandler(instance)
        bleEventChannel.setStreamHandler(instance)
    }

    // MARK: - Method Call Handler
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "connectBle":
            guard let args = call.arguments as? [String: Any],
                  let deviceAddress = args["deviceAddress"] as? String else {
                result(FlutterError(code: "INVALID_ARGUMENT", message: "Device address is required", details: nil))
                return
            }
            connectBle(deviceAddress: deviceAddress, result: result)

        case "disconnect":
            disconnect(result: result)

        case "getConnectionState":
            getConnectionState(result: result)

        case "startBleScan":
            startBleScan(result: result)

        case "stopBleScan":
            stopBleScan(result: result)

        case "startInventory":
            startInventory(result: result)

        case "stopInventory":
            stopInventory(result: result)

        case "setPower":
            guard let args = call.arguments as? [String: Any],
                  let power = args["power"] as? Int else {
                result(FlutterError(code: "INVALID_ARGUMENT", message: "Power value is required", details: nil))
                return
            }
            setPower(power: power, result: result)

        case "getPower":
            getPower(result: result)

        case "setFrequency":
            guard let args = call.arguments as? [String: Any],
                  let frequency = args["frequency"] as? Double else {
                result(FlutterError(code: "INVALID_ARGUMENT", message: "Frequency value is required", details: nil))
                return
            }
            setFrequency(frequency: frequency, result: result)

        case "getReaderVersion":
            getReaderVersion(result: result)

        case "readTag":
            guard let args = call.arguments as? [String: Any],
                  let epc = args["epc"] as? String,
                  let memoryBank = args["memoryBank"] as? Int,
                  let address = args["address"] as? Int,
                  let length = args["length"] as? Int else {
                result(FlutterError(code: "INVALID_ARGUMENT", message: "Missing required arguments", details: nil))
                return
            }
            readTag(epc: epc, memoryBank: memoryBank, address: address, length: length, result: result)

        case "writeTag":
            guard let args = call.arguments as? [String: Any],
                  let epc = args["epc"] as? String,
                  let memoryBank = args["memoryBank"] as? Int,
                  let address = args["address"] as? Int,
                  let data = args["data"] as? String else {
                result(FlutterError(code: "INVALID_ARGUMENT", message: "Missing required arguments", details: nil))
                return
            }
            writeTag(epc: epc, memoryBank: memoryBank, address: address, data: data, result: result)

        case "lockTag":
            guard let args = call.arguments as? [String: Any],
                  let epc = args["epc"] as? String,
                  let lockType = args["lockType"] as? Int else {
                result(FlutterError(code: "INVALID_ARGUMENT", message: "Missing required arguments", details: nil))
                return
            }
            lockTag(epc: epc, lockType: lockType, result: result)

        default:
            result(FlutterMethodNotImplemented)
        }
    }

    // MARK: - Connection Methods
    private func connectBle(deviceAddress: String, result: @escaping FlutterResult) {
        if bleManager == nil {
            bleManager = BleManager(tagCallback: { [weak self] tagData in
                self?.tagEventSink?(tagData)
            })
        }

        bleManager?.connect(to: deviceAddress) { success in
            result(success)
        }
    }

    private func disconnect(result: @escaping FlutterResult) {
        bleManager?.disconnect()
        result(true)
    }

    private func getConnectionState(result: @escaping FlutterResult) {
        let state = bleManager?.isDeviceConnected() == true ? "connected" : "disconnected"
        result(state)
    }

    // MARK: - BLE Scanning Methods
    private func startBleScan(result: @escaping FlutterResult) {
        if bleManager == nil {
            bleManager = BleManager(tagCallback: { [weak self] tagData in
                self?.tagEventSink?(tagData)
            })
        }

        bleManager?.startScan { [weak self] devices in
            self?.bleDeviceEventSink?(devices)
        }
        result(nil)
    }

    private func stopBleScan(result: @escaping FlutterResult) {
        bleManager?.stopScan()
        result(nil)
    }

    // MARK: - RFID Operation Methods
    private func startInventory(result: @escaping FlutterResult) {
        guard bleManager?.isDeviceConnected() == true else {
            result(FlutterError(code: "NOT_CONNECTED", message: "Device not connected", details: nil))
            return
        }

        bleManager?.startInventory { success in
            result(success)
        }
    }

    private func stopInventory(result: @escaping FlutterResult) {
        bleManager?.stopInventory { success in
            result(success)
        }
    }

    // MARK: - Configuration Methods
    private func setPower(power: Int, result: @escaping FlutterResult) {
        guard bleManager?.isDeviceConnected() == true else {
            result(FlutterError(code: "NOT_CONNECTED", message: "Device not connected", details: nil))
            return
        }

        bleManager?.setPower(power) { success in
            result(success)
        }
    }

    private func getPower(result: @escaping FlutterResult) {
        guard bleManager?.isDeviceConnected() == true else {
            result(FlutterError(code: "NOT_CONNECTED", message: "Device not connected", details: nil))
            return
        }

        bleManager?.getPower { power in
            result(power)
        }
    }

    private func setFrequency(frequency: Double, result: @escaping FlutterResult) {
        guard bleManager?.isDeviceConnected() == true else {
            result(FlutterError(code: "NOT_CONNECTED", message: "Device not connected", details: nil))
            return
        }

        bleManager?.setFrequency(frequency) { success in
            result(success)
        }
    }

    private func getReaderVersion(result: @escaping FlutterResult) {
        guard bleManager?.isDeviceConnected() == true else {
            result(FlutterError(code: "NOT_CONNECTED", message: "Device not connected", details: nil))
            return
        }

        bleManager?.getReaderVersion { version in
            result(version)
        }
    }

    // MARK: - Tag Operation Methods
    private func readTag(epc: String, memoryBank: Int, address: Int, length: Int, result: @escaping FlutterResult) {
        guard bleManager?.isDeviceConnected() == true else {
            result(FlutterError(code: "NOT_CONNECTED", message: "Device not connected", details: nil))
            return
        }

        bleManager?.readTag(epc: epc, memoryBank: memoryBank, address: address, length: length) { data in
            result(data)
        }
    }

    private func writeTag(epc: String, memoryBank: Int, address: Int, data: String, result: @escaping FlutterResult) {
        guard bleManager?.isDeviceConnected() == true else {
            result(FlutterError(code: "NOT_CONNECTED", message: "Device not connected", details: nil))
            return
        }

        bleManager?.writeTag(epc: epc, memoryBank: memoryBank, address: address, data: data) { success in
            result(success)
        }
    }

    private func lockTag(epc: String, lockType: Int, result: @escaping FlutterResult) {
        guard bleManager?.isDeviceConnected() == true else {
            result(FlutterError(code: "NOT_CONNECTED", message: "Device not connected", details: nil))
            return
        }

        bleManager?.lockTag(epc: epc, lockType: lockType) { success in
            result(success)
        }
    }

    // MARK: - FlutterStreamHandler
    public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        // Determine which stream based on the channel
        if let args = arguments as? String {
            if args == "tags" {
                tagEventSink = events
            } else if args == "ble_devices" {
                bleDeviceEventSink = events
            }
        } else {
            // Default to tag stream if no arguments
            tagEventSink = events
        }
        return nil
    }

    public func onCancel(withArguments arguments: Any?) -> FlutterError? {
        if let args = arguments as? String {
            if args == "tags" {
                tagEventSink = nil
            } else if args == "ble_devices" {
                bleDeviceEventSink = nil
            }
        } else {
            tagEventSink = nil
        }
        return nil
    }

    // MARK: - Dealloc
    deinit {
        bleManager?.cleanup()
    }
}