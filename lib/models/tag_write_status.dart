import 'package:equatable/equatable.dart';

enum WriteStatus { pending, success, failed }

class TagWriteStatus extends Equatable {
  final String currentEpc;
  final String newEpc;
  final WriteStatus status;

  const TagWriteStatus({
    required this.currentEpc,
    required this.newEpc,
    required this.status,
  });

  TagWriteStatus copyWith({String? newEpc, WriteStatus? status}) {
    return TagWriteStatus(
      currentEpc: currentEpc,
      newEpc: newEpc ?? this.newEpc,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'currentEpc': currentEpc,
      'newEpc': newEpc,
      'status': status.toString().split('.').last,
    };
  }

  @override
  List<Object?> get props => [currentEpc, newEpc, status];
}
