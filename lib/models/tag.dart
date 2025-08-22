import 'package:equatable/equatable.dart';

class Tag implements Equatable {
  final String epc;
  final int rssi;
  final int count;
  final DateTime firstSeen;
  final DateTime lastSeen;
  final String? tid;
  final String? userData;

  Tag(
    this.epc,
    this.rssi, {
    this.count = 1,
    DateTime? firstSeen,
    DateTime? lastSeen,
    this.tid,
    this.userData,
  }) : firstSeen = firstSeen ?? DateTime.now(),
       lastSeen = lastSeen ?? DateTime.now();

  @override
  List<Object?> get props => [
    epc,
    rssi,
    count,
    firstSeen,
    lastSeen,
    tid,
    userData,
  ];

  @override
  bool? get stringify => true;

  @override
  String toString() => 'Tag(epc: $epc, rssi: $rssi, count: $count)';

  Tag copyWith({
    String? epc,
    int? rssi,
    int? count,
    DateTime? firstSeen,
    DateTime? lastSeen,
    String? tid,
    String? userData,
  }) {
    return Tag(
      epc ?? this.epc,
      rssi ?? this.rssi,
      count: count ?? this.count,
      firstSeen: firstSeen ?? this.firstSeen,
      lastSeen: DateTime.now(),
      tid: tid ?? this.tid,
      userData: userData ?? this.userData,
    );
  }

  // Convert from the Pigeon-generated class to our model
  static Tag fromInventoryResult(dynamic inventoryResult) {
    if (inventoryResult is! Map) {
      throw ArgumentError('inventoryResult must be a Map');
    }
    final String epc = inventoryResult['epc'] ?? '';
    final int rssi = inventoryResult['rssi'] ?? 0;
    return Tag(epc, rssi);
  }
}
