class RfidTag {
  final String epc;
  final String rssi;

  RfidTag({
    required this.epc,
    required this.rssi,
  });

  factory RfidTag.fromMap(Map<dynamic, dynamic> map) {
    return RfidTag(
      epc: map['epc'] as String,
      rssi: map['rssi'] as String,
    );
  }
}
