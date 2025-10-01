import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/services/reader.g.dart',
    dartOptions: DartOptions(),
    javaOut: 'android/app/src/main/java/io/flutter/plugins/Reader.java',
    javaOptions: JavaOptions(
      package: 'io.flutter.plugins',
      className: 'Reader',
      copyrightHeader: [
        '// Copyright 2023 The Flutter Authors. All rights reserved.',
      ],
      useGeneratedAnnotation: false,
    ),
    dartPackageName: 'gudangin',
  ),
)
// Inventory result class - returned for each tag found during inventory
class InventoryResult {
  String? epc;
  int? rssi;
  String? tid; // Added TID field
  int? antennaId; // Added antenna ID field
  String? timestamp; // Added timestamp field
}

// Result class for memory operations
class TagMemoryResult {
  String? data;
  bool? success;
  String? errorMessage;
}

// Reader version information
class VersionInfo {
  String? firmwareVersion;
  String? hardwareVersion;
  String? softwareVersion;
  String? manufacturer;
}

// Memory banks matching native SDK
enum MemBank {
  reserved, // 00 - Reserved
  epc, // 01 - EPC
  tid, // 02 - TID
  user, // 03 - User
}

// Lock actions matching native SDK
enum LockAction {
  unlock, // 00 - Unlock
  lock, // 01 - Lock
  permanentLock, // 02 - Permanent lock
  permanentUnlock, // 03 - Permanent unlock
}

// Session values matching native SDK
enum Session {
  s0, // 00 - Session 0
  s1, // 01 - Session 1
  s2, // 02 - Session 2
  s3, // 03 - Session 3
}

// Target values for inventory
enum Target {
  a, // 00 - Target A
  b, // 01 - Target B
}

// Inventory mode for power management
enum InventoryMode {
  powerSaving, // 00 - Power saving mode
  fast, // 01 - Fast mode
}

@HostApi()
abstract class ReaderRH03 {
  // Core connection methods
  @async
  bool init(); // Maps to connect() in UHFReader

  @async
  bool dispose(); // Maps to disConnect() in UHFReader

  // Inventory operations
  @async
  bool? startInventory(); // Start inventory without specific target

  @async
  bool? stopInventory(); // Stop current inventory operation

  @async
  InventoryResult? singleTagInventory(); // Single tag inventory operation

  @async
  bool setInventoryTid(bool flag); // Set whether to include TID in inventory

  @async
  bool getInventoryTidModel(); // Get current TID inventory setting

  // Reader configuration
  @async
  int? getPower(); // Get current power setting (5-33)

  @async
  bool setPower(int power); // Set power level (5-33)

  @async
  bool setIsMoreTag(bool moreTag); // Set more tag optimization flag

  @async
  VersionInfo? getVersions(); // Get reader version information

  @async
  bool setSession(int session); // Set session (0-3)

  @async
  int? getSession(); // Get current session

  @async
  bool setDynamicTarget(int value); // Set dynamic target (0: A->B, 1: B->A)

  @async
  bool setStaticTarget(int value); // Set static target (0: A, 1: B)

  @async
  List<int>? getTarget(); // Get target settings [0]: 0=dynamic/1=static, [1]: value

  @async
  bool setInventoryMode(int mode); // Set inventory mode for power (0: power saving, 1: fast)

  @async
  int? getFrequencyRegion(); // Get frequency region

  @async
  bool setFrequencyRegion(int region); // Set frequency region (1: NA, 6: China1, 8: EU, 10: China2, 255: Full)

  @async
  int? getTemperature(); // Get module temperature

  // Tag operations
  @async
  TagMemoryResult read(
    // Maps to read in UHFReader.java
    String password,
    int memBank,
    int address,
    int wordCount,
    String? targetEpc,
  );

  @async
  bool write(
    // Maps to write in UHFReader.java
    String password,
    int memBank,
    int address,
    int wordCount,
    String data,
    String? targetEpc,
  );

  @async
  bool lock(String password, int memBank, int lockAction, String? targetEpc); // Maps to lock in UHFReader.java

  @async
  bool kill(String password, String? targetEpc); // Maps to kill in UHFReader.java

  // Additional configuration
  @async
  bool setBaudRate(int baudRate); // Set baud rate for serial communication

  @async
  bool setFrequencyPoint(int point); // Set specific frequency point

  @async
  bool setRFLink(int mode); // Set RF link mode

  @async
  String? getModuleType(); // Get current module type

  @async
  bool setModuleType(String moduleType); // Set module type

  @async
  bool setGB(bool enable); // Enable/disable GB protocol
}
