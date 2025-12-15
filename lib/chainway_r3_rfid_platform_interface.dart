import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'chainway_r3_rfid_method_channel.dart';
import 'models/rfid_tag.dart';
import 'models/connection_state.dart';

abstract class ChainwayR3RfidPlatform extends PlatformInterface {
  ChainwayR3RfidPlatform() : super(token: _token);

  static final Object _token = Object();
  static ChainwayR3RfidPlatform _instance = MethodChannelChainwayR3Rfid();

  static ChainwayR3RfidPlatform get instance => _instance;

  static set instance(ChainwayR3RfidPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  // Connection Management
  Future<bool> connectBle(String deviceAddress) {
    throw UnimplementedError('connectBle() has not been implemented.');
  }

  Future<bool> connectUsb() {
    throw UnimplementedError('connectUsb() has not been implemented.');
  }

  Future<bool> disconnect() {
    throw UnimplementedError('disconnect() has not been implemented.');
  }

  Future<ConnectionState> getConnectionState() {
    throw UnimplementedError('getConnectionState() has not been implemented.');
  }

  // BLE Scanning
  Future<void> startBleScan() {
    throw UnimplementedError('startBleScan() has not been implemented.');
  }

  Future<void> stopBleScan() {
    throw UnimplementedError('stopBleScan() has not been implemented.');
  }

  Stream<List<String>> get bleDevicesStream {
    throw UnimplementedError('bleDevicesStream has not been implemented.');
  }

  // RFID Operations
  Future<bool> startInventory() {
    throw UnimplementedError('startInventory() has not been implemented.');
  }

  Future<bool> stopInventory() {
    throw UnimplementedError('stopInventory() has not been implemented.');
  }

  Stream<RfidTag> get tagStream {
    throw UnimplementedError('tagStream has not been implemented.');
  }

  // Reader Configuration
  Future<bool> setPower(int power) {
    throw UnimplementedError('setPower() has not been implemented.');
  }

  Future<int> getPower() {
    throw UnimplementedError('getPower() has not been implemented.');
  }

  Future<bool> setFrequency(double frequency) {
    throw UnimplementedError('setFrequency() has not been implemented.');
  }

  Future<String> getReaderVersion() {
    throw UnimplementedError('getReaderVersion() has not been implemented.');
  }

  // Tag Operations
  Future<String?> readTag(String epc, int memoryBank, int address, int length) {
    throw UnimplementedError('readTag() has not been implemented.');
  }

  Future<bool> writeTag(String epc, int memoryBank, int address, String data) {
    throw UnimplementedError('writeTag() has not been implemented.');
  }

  Future<bool> lockTag(String epc, int lockType) {
    throw UnimplementedError('lockTag() has not been implemented.');
  }
}