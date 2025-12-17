import 'rfid_tag.dart';

class ScanResult {
  final RfidTag tag;
  final DateTime timestamp;

  ScanResult({
    required this.tag,
    required this.timestamp,
  });

  factory ScanResult.fromTag(RfidTag tag) {
    return ScanResult(
      tag: tag,
      timestamp: DateTime.now(),
    );
  }
}
