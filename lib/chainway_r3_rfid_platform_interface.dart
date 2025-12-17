import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'chainway_r3_rfid_method_channel.dart';
import 'models/rfid_tag.dart';

abstract class ChainwayR3RfidPlatform extends PlatformInterface {
  ChainwayR3RfidPlatform() : super(token: _token);

  static final Object _token = Object();

  static ChainwayR3RfidPlatform _instance =
  MethodChannelChainwayR3Rfid();

  static ChainwayR3RfidPlatform get instance => _instance;

  static set instance(ChainwayR3RfidPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<bool> startInventory() {
    throw UnimplementedError();
  }

  Future<bool> stopInventory() {
    throw UnimplementedError();
  }

  Stream<RfidTag> get tagStream {
    throw UnimplementedError();
  }

  Future<bool> setPower(int power) {
    throw UnimplementedError();
  }

  Future<int> getPower() {
    throw UnimplementedError();
  }

  Future<String> getReaderVersion() {
    throw UnimplementedError();
  }
}
