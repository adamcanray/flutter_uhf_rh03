part of 'reader_cubit.dart';

abstract class ReaderState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ReaderInitState extends ReaderState {
  @override
  String toString() => 'ReaderInitState()';
}

class ReaderLoadingInitState extends ReaderState {
  @override
  String toString() => 'ReaderLoadingInitState()';
}

class ReaderDoneInitState extends ReaderState {
  @override
  String toString() => 'ReaderDoneInitState()';
}

class ReaderSetIsScanningState extends ReaderState {
  final bool isScanning;
  final DateTime now = DateTime.now();
  ReaderSetIsScanningState({required this.isScanning});

  @override
  List<Object?> get props => [isScanning, now];

  @override
  String toString() => 'ReaderSetIsScanningState(isScanning: $isScanning)';
}

class ReaderResponseInventoryState extends ReaderState {
  final List<Tag> tags;
  final DateTime now = DateTime.now();
  ReaderResponseInventoryState({required this.tags});

  @override
  List<Object?> get props => [tags, now];

  @override
  String toString() => 'ReaderResponseInventoryState(tags: $tags)';
}

class ReaderReadSettingState extends ReaderState {
  final int power;
  final DateTime now = DateTime.now();
  ReaderReadSettingState({required this.power});

  @override
  List<Object?> get props => [power, now];

  @override
  String toString() => 'ReaderReadSettingState(power: $power)';
}

class ReaderFailedState extends ReaderState {
  final String message;
  final DateTime now = DateTime.now();
  ReaderFailedState({required this.message});

  @override
  List<Object?> get props => [message, now];

  @override
  String toString() => 'ReaderFailedState(message: $message)';
}
