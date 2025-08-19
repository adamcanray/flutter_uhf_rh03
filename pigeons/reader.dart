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
  bool dispose();
}
