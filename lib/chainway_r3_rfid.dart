library chainway_r3_rfid;

import 'chainway_r3_rfid_platform_interface.dart';
import 'models/rfid_tag.dart';

export 'models/rfid_tag.dart';

class ChainwayR3Rfid {
  /// Start RFID inventory
  Future<bool> startInventory() {
    return ChainwayR3RfidPlatform.instance.startInventory();
  }

  /// Stop RFID inventory
  Future<bool> stopInventory() {
    return ChainwayR3RfidPlatform.instance.stopInventory();
  }

  /// Stream of scanned RFID tags
  Stream<RfidTag> get tagStream {
    return ChainwayR3RfidPlatform.instance.tagStream;
  }

  /// Set reader power (e.g. 5–30)
  Future<bool> setPower(int power) {
    return ChainwayR3RfidPlatform.instance.setPower(power);
  }

  /// Get current reader power
  Future<int> getPower() {
    return ChainwayR3RfidPlatform.instance.getPower();
  }

  /// Get reader firmware version
  Future<String> getReaderVersion() {
    return ChainwayR3RfidPlatform.instance.getReaderVersion();
  }
}
