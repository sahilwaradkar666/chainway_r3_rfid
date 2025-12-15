import 'package:flutter_test/flutter_test.dart';
import 'package:chainway_r3_rfid/chainway_r3_rfid.dart';
import 'package:chainway_r3_rfid/chainway_r3_rfid_platform_interface.dart';
import 'package:chainway_r3_rfid/chainway_r3_rfid_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockChainwayR3RfidPlatform
    with MockPlatformInterfaceMixin
    implements ChainwayR3RfidPlatform {

  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final ChainwayR3RfidPlatform initialPlatform = ChainwayR3RfidPlatform.instance;

  test('$MethodChannelChainwayR3Rfid is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelChainwayR3Rfid>());
  });

  test('getPlatformVersion', () async {
    ChainwayR3Rfid chainwayR3RfidPlugin = ChainwayR3Rfid();
    MockChainwayR3RfidPlatform fakePlatform = MockChainwayR3RfidPlatform();
    ChainwayR3RfidPlatform.instance = fakePlatform;

    expect(await chainwayR3RfidPlugin.getPlatformVersion(), '42');
  });
}
