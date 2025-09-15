import 'dart:developer';
import 'package:flutter/services.dart';
import 'reader.g.dart'
    as pigeon; // Import the Pigeon-generated code with namespace

export 'reader.g.dart'
    show VersionInfo; // Export VersionInfo class for use in ReaderCubit

/// ReaderRH03 is a wrapper class that maps the method names
/// used in the app (connect, disconnect) to the Pigeon-generated method names
/// (init, dispose).
class ReaderRH03 {
  final pigeon.ReaderRH03 _api = pigeon.ReaderRH03();

  /// Connect to the reader
  Future<bool> connect() async {
    try {
      log('ReaderRH03: Attempting to connect to reader');
      final result = await _api.init();
      log('ReaderRH03: Connect result: $result');
      return result;
    } catch (e) {
      log('ReaderRH03: connect error: $e');
      return false;
    }
  }

  /// Disconnect from the reader
  Future<bool> disconnect() async {
    try {
      final result = await _api.dispose();
      return result;
    } catch (e) {
      log('ReaderRH03: disconnect error: $e');
      return false;
    }
  }

  /// Delegate all other methods directly to the Pigeon-generated API

  Future<bool> startInventory() async {
    try {
      final result = await _api.startInventory();
      return result ?? false;
    } catch (e) {
      log('ReaderRH03: startInventory error: $e');
      return false;
    }
  }

  Future<bool> stopInventory() async {
    try {
      // First attempt
      log('ReaderRH03: attempting to stop inventory');
      final result = await _api.stopInventory();

      if (result == true) {
        log('ReaderRH03: inventory stopped successfully on first attempt');
        return true;
      } else {
        // If the first attempt failed, wait a short time and try again
        log('ReaderRH03: first stop attempt failed, retrying after delay');
        await Future.delayed(Duration(milliseconds: 300));

        // Second attempt
        final retryResult = await _api.stopInventory();
        log('ReaderRH03: retry stop result: $retryResult');
        return retryResult ?? false;
      }
    } catch (e) {
      log('ReaderRH03: stopInventory error: $e');
      // Try one more time even after exception
      try {
        await Future.delayed(Duration(milliseconds: 300));
        final recoveryResult = await _api.stopInventory();
        log('ReaderRH03: recovery stop result: $recoveryResult');
        return recoveryResult ?? false;
      } catch (e2) {
        log('ReaderRH03: recovery stopInventory failed: $e2');
        return false;
      }
    }
  }

  Future<int> getPower() async {
    try {
      final result = await _api.getPower();
      return result ?? 0;
    } catch (e) {
      log('ReaderRH03: getPower error: $e');
      return 0;
    }
  }

  Future<bool> setPower(int power) async {
    try {
      return await _api.setPower(power);
    } catch (e) {
      log('ReaderRH03: setPower error: $e');
      return false;
    }
  }

  Future<bool> setIsMoreTag(bool moreTag) async {
    try {
      return await _api.setIsMoreTag(moreTag);
    } catch (e) {
      log('ReaderRH03: setIsMoreTag error: $e');
      return false;
    }
  }

  Future<int?> getTemperature() async {
    try {
      return await _api.getTemperature();
    } catch (e) {
      log('ReaderRH03: getTemperature error: $e');
      return null;
    }
  }

  Future<int?> getFrequencyRegion() async {
    try {
      return await _api.getFrequencyRegion();
    } catch (e) {
      log('ReaderRH03: getFrequencyRegion error: $e');
      return null;
    }
  }

  Future<bool> setFrequencyRegion(int region) async {
    try {
      return await _api.setFrequencyRegion(region);
    } catch (e) {
      log('ReaderRH03: setFrequencyRegion error: $e');
      return false;
    }
  }

  // Convert the named parameters to positional parameters
  // Read tag memory, write tag memory, lock tag, and kill tag methods
  // are implemented in the current version of the Pigeon API.

  // Tag read/write operations
  Future<pigeon.TagMemoryResult?> read(
    String password,
    int memBank,
    int address,
    int wordCount,
    String? targetEpc,
  ) async {
    try {
      return await _api.read(password, memBank, address, wordCount, targetEpc);
    } catch (e) {
      log('ReaderRH03: read error: $e');
      return null;
    }
  }

  Future<bool> write(
    String password,
    int memBank,
    int address,
    int wordCount,
    String data,
    String? targetEpc,
  ) async {
    try {
      return await _api.write(
        password,
        memBank,
        address,
        wordCount,
        data,
        targetEpc,
      );
    } catch (e) {
      log('ReaderRH03: write error: $e');
      return false;
    }
  }

  Future<bool> lock(
    String password,
    int memBank,
    int lockAction,
    String? targetEpc,
  ) async {
    try {
      return await _api.lock(password, memBank, lockAction, targetEpc);
    } catch (e) {
      log('ReaderRH03: lock error: $e');
      return false;
    }
  }

  Future<bool> kill(String password, String? targetEpc) async {
    try {
      return await _api.kill(password, targetEpc);
    } catch (e) {
      log('ReaderRH03: kill error: $e');
      return false;
    }
  }

  // Protocol-related methods

  // Get versions
  Future<pigeon.VersionInfo?> getVersions() async {
    try {
      return await _api.getVersions();
    } catch (e) {
      log('ReaderRH03: getVersions error: $e');
      return null;
    }
  }

  // Get module type
  Future<String?> getModuleType() async {
    try {
      return await _api.getModuleType();
    } catch (e) {
      log('ReaderRH03: getModuleType error: $e');
      return null;
    }
  }

  // Set session
  Future<bool> setSession(int session) async {
    try {
      return await _api.setSession(session);
    } catch (e) {
      log('ReaderRH03: setSession error: $e');
      return false;
    }
  }

  // Get session
  Future<int?> getSession() async {
    try {
      return await _api.getSession();
    } catch (e) {
      log('ReaderRH03: getSession error: $e');
      return null;
    }
  }

  // Set dynamic target
  Future<bool> setDynamicTarget(int value) async {
    try {
      return await _api.setDynamicTarget(value);
    } catch (e) {
      log('ReaderRH03: setDynamicTarget error: $e');
      return false;
    }
  }

  // Set static target
  Future<bool> setStaticTarget(int value) async {
    try {
      return await _api.setStaticTarget(value);
    } catch (e) {
      log('ReaderRH03: setStaticTarget error: $e');
      return false;
    }
  }

  // Get target
  Future<List<int>?> getTarget() async {
    try {
      return await _api.getTarget();
    } catch (e) {
      log('ReaderRH03: getTarget error: $e');
      return null;
    }
  }

  // Set inventory mode
  Future<bool> setInventoryMode(int mode) async {
    try {
      return await _api.setInventoryMode(mode);
    } catch (e) {
      log('ReaderRH03: setInventoryMode error: $e');
      return false;
    }
  }

  // Set inventory TID
  Future<bool> setInventoryTid(bool enabled) async {
    try {
      return await _api.setInventoryTid(enabled);
    } catch (e) {
      log('ReaderRH03: setInventoryTid error: $e');
      return false;
    }
  }

  // Get inventory TID mode
  Future<bool?> getInventoryTidModel() async {
    try {
      return await _api.getInventoryTidModel();
    } catch (e) {
      log('ReaderRH03: getInventoryTidModel error: $e');
      return false;
    }
  }

  // Set RF Link mode
  Future<bool> setRFLink(int mode) async {
    try {
      return await _api.setRFLink(mode);
    } catch (e) {
      log('ReaderRH03: setRFLink error: $e');
      return false;
    }
  }

  // Set frequency point
  Future<bool> setFrequencyPoint(int point) async {
    try {
      return await _api.setFrequencyPoint(point);
    } catch (e) {
      log('ReaderRH03: setFrequencyPoint error: $e');
      return false;
    }
  }

  // Set baud rate
  Future<bool> setBaudRate(int baudRate) async {
    try {
      return await _api.setBaudRate(baudRate);
    } catch (e) {
      log('ReaderRH03: setBaudRate error: $e');
      return false;
    }
  }
}
