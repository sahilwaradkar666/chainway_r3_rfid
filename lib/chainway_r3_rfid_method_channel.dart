import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'chainway_r3_rfid_platform_interface.dart';
import 'models/rfid_tag.dart';

class MethodChannelChainwayR3Rfid extends ChainwayR3RfidPlatform {
  @visibleForTesting
  final MethodChannel methodChannel =
  const MethodChannel('chainway_r3_rfid/methods');

  @visibleForTesting
  final EventChannel eventChannel =
  const EventChannel('chainway_r3_rfid/tags');

  Stream<RfidTag>? _tagStream;

  @override
  Future<bool> startInventory() async {
    final result =
    await methodChannel.invokeMethod<bool>('startInventory');
    return result ?? false;
  }

  @override
  Future<bool> stopInventory() async {
    final result =
    await methodChannel.invokeMethod<bool>('stopInventory');
    return result ?? false;
  }

  @override
  Stream<RfidTag> get tagStream {
    _tagStream ??= eventChannel
        .receiveBroadcastStream()
        .map((event) => RfidTag.fromMap(
      Map<dynamic, dynamic>.from(event as Map),
    ));
    return _tagStream!;
  }

  @override
  Future<bool> setPower(int power) async {
    final result = await methodChannel.invokeMethod<bool>(
      'setPower',
      {'power': power},
    );
    return result ?? false;
  }

  @override
  Future<int> getPower() async {
    final result =
    await methodChannel.invokeMethod<int>('getPower');
    return result ?? 0;
  }

  @override
  Future<String> getReaderVersion() async {
    final result =
    await methodChannel.invokeMethod<String>('getVersion');
    return result ?? 'Unknown';
  }
}
