import 'package:equatable/equatable.dart';

import '../services/services.dart';

class Tag implements Equatable {
  final String epc;
  final int rssi;
  final int count;
  Tag(this.epc, this.rssi, {this.count = 1});

  @override
  List<Object?> get props => [epc, rssi, count];

  @override
  bool? get stringify => true;

  @override
  String toString() => 'Tag(epc: $epc, rssi: $rssi, count: $count)';

  Tag copyWith({
    String? epc,
    int? rssi,
    int? count,
  }) {
    return Tag(epc ?? this.epc, rssi ?? this.rssi, count: count ?? this.count);
  }

  static Tag fromPigeon(InventoryResult inventoryResult) {
    return Tag(inventoryResult.epc!, inventoryResult.rssi!);
  }
}
