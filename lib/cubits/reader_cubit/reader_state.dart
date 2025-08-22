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

class ReaderReadyState extends ReaderState {
  final DateTime now = DateTime.now();

  @override
  List<Object?> get props => [now];

  @override
  String toString() => 'ReaderReadyState()';
}

class ReaderLoadingState extends ReaderState {
  final String message;
  final DateTime now = DateTime.now();

  ReaderLoadingState({required this.message});

  @override
  List<Object?> get props => [message, now];

  @override
  String toString() => 'ReaderLoadingState(message: $message)';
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

class ReaderLoadedSettingsState extends ReaderState {
  final int power;
  final bool isMoreTag;
  final int frequencyRegion;
  final int epcTidUserMode;
  final int baudRate;
  final DateTime now = DateTime.now();

  ReaderLoadedSettingsState({
    required this.power,
    required this.isMoreTag,
    required this.frequencyRegion,
    required this.epcTidUserMode,
    required this.baudRate,
  });

  @override
  List<Object?> get props => [
    power,
    isMoreTag,
    frequencyRegion,
    epcTidUserMode,
    baudRate,
    now,
  ];

  @override
  String toString() =>
      'ReaderLoadedSettingsState(power: $power, isMoreTag: $isMoreTag, '
      'frequencyRegion: $frequencyRegion, epcTidUserMode: $epcTidUserMode, baudRate: $baudRate)';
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

class ReaderTemperatureState extends ReaderState {
  final int temperature;
  final DateTime now = DateTime.now();

  ReaderTemperatureState({required this.temperature});

  @override
  List<Object?> get props => [temperature, now];

  @override
  String toString() => 'ReaderTemperatureState(temperature: $temperature)';
}

class ReaderFrequencyRegionState extends ReaderState {
  final int region;
  final DateTime now = DateTime.now();

  ReaderFrequencyRegionState({required this.region});

  @override
  List<Object?> get props => [region, now];

  @override
  String toString() => 'ReaderFrequencyRegionState(region: $region)';
}

class ReaderTagReadSuccessState extends ReaderState {
  final String data;
  final DateTime now = DateTime.now();

  ReaderTagReadSuccessState({required this.data});

  @override
  List<Object?> get props => [data, now];

  @override
  String toString() => 'ReaderTagReadSuccessState(data: $data)';
}

class ReaderTagWriteSuccessState extends ReaderState {
  final DateTime now = DateTime.now();

  @override
  List<Object?> get props => [now];

  @override
  String toString() => 'ReaderTagWriteSuccessState()';
}

class ReaderTagLockSuccessState extends ReaderState {
  final DateTime now = DateTime.now();

  @override
  List<Object?> get props => [now];

  @override
  String toString() => 'ReaderTagLockSuccessState()';
}

class ReaderTagKillSuccessState extends ReaderState {
  final DateTime now = DateTime.now();

  @override
  List<Object?> get props => [now];

  @override
  String toString() => 'ReaderTagKillSuccessState()';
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

class ReaderSuccessState extends ReaderState {
  final String message;
  final DateTime now = DateTime.now();

  ReaderSuccessState({required this.message});

  @override
  List<Object?> get props => [message, now];

  @override
  String toString() => 'ReaderSuccessState(message: $message)';
}

class ReaderDisconnectedState extends ReaderState {
  final DateTime now = DateTime.now();

  @override
  List<Object?> get props => [now];

  @override
  String toString() => 'ReaderDisconnectedState()';
}

class ReaderInfoState extends ReaderState {
  final String model;
  final String serialNumber;
  final String firmwareVersion;
  final String protocol;
  final String frequencyRange;
  final String maxPower;
  final String currentPower;
  final String temperature;
  final String interface;
  final String apiVersion;
  final String appVersion;
  final bool connected;
  final DateTime now = DateTime.now();

  ReaderInfoState({
    required this.model,
    required this.serialNumber,
    required this.firmwareVersion,
    required this.protocol,
    required this.frequencyRange,
    required this.maxPower,
    required this.currentPower,
    required this.temperature,
    required this.interface,
    required this.apiVersion,
    required this.appVersion,
    required this.connected,
  });

  @override
  List<Object?> get props => [
    model,
    serialNumber,
    firmwareVersion,
    protocol,
    frequencyRange,
    maxPower,
    currentPower,
    temperature,
    interface,
    apiVersion,
    appVersion,
    connected,
    now,
  ];

  @override
  String toString() => 'ReaderInfoState(model: $model, connected: $connected)';
}

class ReaderWorkModeState extends ReaderState {
  final int mode;
  final DateTime now = DateTime.now();

  ReaderWorkModeState({required this.mode});

  @override
  List<Object?> get props => [mode, now];

  @override
  String toString() => 'ReaderWorkModeState(mode: $mode)';
}

class ReaderBaudRateState extends ReaderState {
  final int rate;
  final DateTime now = DateTime.now();

  ReaderBaudRateState({required this.rate});

  @override
  List<Object?> get props => [rate, now];

  @override
  String toString() => 'ReaderBaudRateState(rate: $rate)';
}

class ReaderEpcTidUserModeState extends ReaderState {
  final int mode;
  final DateTime now = DateTime.now();

  ReaderEpcTidUserModeState({required this.mode});

  @override
  List<Object?> get props => [mode, now];

  @override
  String toString() => 'ReaderEpcTidUserModeState(mode: $mode)';
}
