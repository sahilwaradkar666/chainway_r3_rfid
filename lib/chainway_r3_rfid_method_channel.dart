import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'chainway_r3_rfid_platform_interface.dart';
import 'models/rfid_tag.dart';
import 'models/connection_state.dart';

class MethodChannelChainwayR3Rfid extends ChainwayR3RfidPlatform {
  @visibleForTesting
  final methodChannel = const MethodChannel('chainway_r3_rfid');

  @visibleForTesting
  final eventChannel = const EventChannel('chainway_r3_rfid/tags');

  @visibleForTesting
  final bleEventChannel = const EventChannel('chainway_r3_rfid/ble_devices');

  Stream<RfidTag>? _tagStream;
  Stream<List<String>>? _bleDevicesStream;

  @override
  Future<bool> connectBle(String deviceAddress) async {
    try {
      final result = await methodChannel.invokeMethod<bool>(
        'connectBle',
        {'deviceAddress': deviceAddress},
      );
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Error connecting BLE: ${e.message}');
      return false;
    }
  }

  @override
  Future<bool> connectUsb() async {
    try {
      final result = await methodChannel.invokeMethod<bool>('connectUsb');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Error connecting USB: ${e.message}');
      return false;
    }
  }

  @override
  Future<bool> disconnect() async {
    try {
      final result = await methodChannel.invokeMethod<bool>('disconnect');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Error disconnecting: ${e.message}');
      return false;
    }
  }

  @override
  Future<ConnectionState> getConnectionState() async {
    try {
      final result = await methodChannel.invokeMethod<String>('getConnectionState');
      return ConnectionStateExtension.fromString(result ?? 'disconnected');
    } on PlatformException catch (e) {
      debugPrint('Error getting connection state: ${e.message}');
      return ConnectionState.disconnected;
    }
  }

  @override
  Future<void> startBleScan() async {
    try {
      await methodChannel.invokeMethod('startBleScan');
    } on PlatformException catch (e) {
      debugPrint('Error starting BLE scan: ${e.message}');
    }
  }

  @override
  Future<void> stopBleScan() async {
    try {
      await methodChannel.invokeMethod('stopBleScan');
    } on PlatformException catch (e) {
      debugPrint('Error stopping BLE scan: ${e.message}');
    }
  }

  @override
  Stream<List<String>> get bleDevicesStream {
    _bleDevicesStream ??= bleEventChannel
        .receiveBroadcastStream()
        .map((event) => (event as List<dynamic>).cast<String>());
    return _bleDevicesStream!;
  }

  @override
  Future<bool> startInventory() async {
    try {
      final result = await methodChannel.invokeMethod<bool>('startInventory');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Error starting inventory: ${e.message}');
      return false;
    }
  }

  @override
  Future<bool> stopInventory() async {
    try {
      final result = await methodChannel.invokeMethod<bool>('stopInventory');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Error stopping inventory: ${e.message}');
      return false;
    }
  }

  @override
  Stream<RfidTag> get tagStream {
    _tagStream ??= eventChannel.receiveBroadcastStream().map((event) {
      final map = Map<String, dynamic>.from(event as Map);
      return RfidTag.fromMap(map);
    });
    return _tagStream!;
  }

  @override
  Future<bool> setPower(int power) async {
    try {
      final result = await methodChannel.invokeMethod<bool>(
        'setPower',
        {'power': power},
      );
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Error setting power: ${e.message}');
      return false;
    }
  }

  @override
  Future<int> getPower() async {
    try {
      final result = await methodChannel.invokeMethod<int>('getPower');
      return result ?? 0;
    } on PlatformException catch (e) {
      debugPrint('Error getting power: ${e.message}');
      return 0;
    }
  }

  @override
  Future<bool> setFrequency(double frequency) async {
    try {
      final result = await methodChannel.invokeMethod<bool>(
        'setFrequency',
        {'frequency': frequency},
      );
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Error setting frequency: ${e.message}');
      return false;
    }
  }

  @override
  Future<String> getReaderVersion() async {
    try {
      final result = await methodChannel.invokeMethod<String>('getReaderVersion');
      return result ?? 'Unknown';
    } on PlatformException catch (e) {
      debugPrint('Error getting reader version: ${e.message}');
      return 'Unknown';
    }
  }

  @override
  Future<String?> readTag(String epc, int memoryBank, int address, int length) async {
    try {
      final result = await methodChannel.invokeMethod<String>(
        'readTag',
        {
          'epc': epc,
          'memoryBank': memoryBank,
          'address': address,
          'length': length,
        },
      );
      return result;
    } on PlatformException catch (e) {
      debugPrint('Error reading tag: ${e.message}');
      return null;
    }
  }

  @override
  Future<bool> writeTag(String epc, int memoryBank, int address, String data) async {
    try {
      final result = await methodChannel.invokeMethod<bool>(
        'writeTag',
        {
          'epc': epc,
          'memoryBank': memoryBank,
          'address': address,
          'data': data,
        },
      );
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Error writing tag: ${e.message}');
      return false;
    }
  }

  @override
  Future<bool> lockTag(String epc, int lockType) async {
    try {
      final result = await methodChannel.invokeMethod<bool>(
        'lockTag',
        {
          'epc': epc,
          'lockType': lockType,
        },
      );
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Error locking tag: ${e.message}');
      return false;
    }
  }
}