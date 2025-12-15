class RfidTag {
  final String epc;
  final int rssi;
  final int count;
  final DateTime timestamp;
  final String? tid;
  final String? userData;

  RfidTag({
    required this.epc,
    required this.rssi,
    this.count = 1,
    DateTime? timestamp,
    this.tid,
    this.userData,
  }) : timestamp = timestamp ?? DateTime.now();

  factory RfidTag.fromMap(Map<String, dynamic> map) {
    return RfidTag(
      epc: map['epc'] as String,
      rssi: map['rssi'] as int,
      count: map['count'] as int? ?? 1,
      timestamp: map['timestamp'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int)
          : DateTime.now(),
      tid: map['tid'] as String?,
      userData: map['userData'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'epc': epc,
      'rssi': rssi,
      'count': count,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'tid': tid,
      'userData': userData,
    };
  }

  @override
  String toString() {
    return 'RfidTag(epc: $epc, rssi: $rssi, count: $count)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RfidTag && other.epc == epc;
  }

  @override
  int get hashCode => epc.hashCode;

  RfidTag copyWith({
    String? epc,
    int? rssi,
    int? count,
    DateTime? timestamp,
    String? tid,
    String? userData,
  }) {
    return RfidTag(
      epc: epc ?? this.epc,
      rssi: rssi ?? this.rssi,
      count: count ?? this.count,
      timestamp: timestamp ?? this.timestamp,
      tid: tid ?? this.tid,
      userData: userData ?? this.userData,
    );
  }
}