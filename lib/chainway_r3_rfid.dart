library chainway_r3_rfid;

export 'chainway_r3_rfid_platform_interface.dart';
export 'models/rfid_tag.dart';
export 'models/connection_state.dart';

import 'chainway_r3_rfid_platform_interface.dart';
import 'models/rfid_tag.dart';
import 'models/connection_state.dart';

class ChainwayR3Rfid {
  // Connection Management
  Future<bool> connectBle(String deviceAddress) {
    return ChainwayR3RfidPlatform.instance.connectBle(deviceAddress);
  }

  Future<bool> connectUsb() {
    return ChainwayR3RfidPlatform.instance.connectUsb();
  }

  Future<bool> disconnect() {
    return ChainwayR3RfidPlatform.instance.disconnect();
  }

  Future<ConnectionState> getConnectionState() {
    return ChainwayR3RfidPlatform.instance.getConnectionState();
  }

  // BLE Scanning
  Future<void> startBleScan() {
    return ChainwayR3RfidPlatform.instance.startBleScan();
  }

  Future<void> stopBleScan() {
    return ChainwayR3RfidPlatform.instance.stopBleScan();
  }

  Stream<List<String>> get bleDevicesStream {
    return ChainwayR3RfidPlatform.instance.bleDevicesStream;
  }

  // RFID Operations
  Future<bool> startInventory() {
    return ChainwayR3RfidPlatform.instance.startInventory();
  }

  Future<bool> stopInventory() {
    return ChainwayR3RfidPlatform.instance.stopInventory();
  }

  Stream<RfidTag> get tagStream {
    return ChainwayR3RfidPlatform.instance.tagStream;
  }

  // Reader Configuration
  Future<bool> setPower(int power) {
    return ChainwayR3RfidPlatform.instance.setPower(power);
  }

  Future<int> getPower() {
    return ChainwayR3RfidPlatform.instance.getPower();
  }

  Future<bool> setFrequency(double frequency) {
    return ChainwayR3RfidPlatform.instance.setFrequency(frequency);
  }

  Future<String> getReaderVersion() {
    return ChainwayR3RfidPlatform.instance.getReaderVersion();
  }

  // Tag Operations
  Future<String?> readTag(String epc, int memoryBank, int address, int length) {
    return ChainwayR3RfidPlatform.instance.readTag(epc, memoryBank, address, length);
  }

  Future<bool> writeTag(String epc, int memoryBank, int address, String data) {
    return ChainwayR3RfidPlatform.instance.writeTag(epc, memoryBank, address, data);
  }

  Future<bool> lockTag(String epc, int lockType) {
    return ChainwayR3RfidPlatform.instance.lockTag(epc, lockType);
  }
}