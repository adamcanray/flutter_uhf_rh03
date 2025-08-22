import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/services/reader.g.dart',
    dartOptions: DartOptions(),
    javaOut: 'android/app/src/main/java/io/flutter/plugins/Reader.java',
    javaOptions: JavaOptions(
      package: 'io.flutter.plugins',
      className: 'Reader',
    ),
    dartPackageName: 'flutter_uhf_rh03',
  ),
)
class InventoryResult {
  String? epc;
  int? rssi;
}

class TagMemoryResult {
  String? data;
  bool? success;
  String? errorMessage;
}

enum MemBank { reserved, epc, tid, user }

enum LockAction { unlock, lock, permanentLock, permanentUnlock }

@HostApi()
abstract class ReaderRH03 {
  @async
  bool init();

  @async
  int? getPower();

  @async
  bool setPower(int power);

  @async
  bool? startInventory();

  @async
  bool? stopInventory();

  @async
  TagMemoryResult read(
    String password,
    int memBank,
    int address,
    int wordCount,
    String? targetEpc,
  );

  @async
  bool write(
    String password,
    int memBank,
    int address,
    int wordCount,
    String data,
    String? targetEpc,
  );

  @async
  bool lock(String password, int memBank, int lockAction, String? targetEpc);

  @async
  bool kill(String password, String? targetEpc);

  @async
  int? getTemperature();

  @async
  int? getFrequencyRegion();

  @async
  bool setFrequencyRegion(int region);

  @async
  bool connect();

  @async
  bool disconnect();

  @async
  bool dispose();

  // Add new method for optimizing for large tag counts (Usage Note #4)
  @async
  bool setIsMoreTag(bool isMoreTag);
}
