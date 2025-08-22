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
  bool setIsMoreTag(bool moreTag);

  @async
  TagMemoryResult readTag(
    String password,
    int memBank,
    int address,
    int wordCount,
    String? targetEpc,
  );

  @async
  bool writeTag(
    String password,
    int memBank,
    int address,
    int wordCount,
    String data,
    String? targetEpc,
  );

  @async
  bool lockTag(String password, int memBank, int lockAction, String? targetEpc);

  @async
  bool killTag(String password, String? targetEpc);

  @async
  int? getTemperature();

  @async
  int? getFrequencyRegion();

  @async
  bool setFrequencyRegion(int region);

  @async
  bool dispose();
}
