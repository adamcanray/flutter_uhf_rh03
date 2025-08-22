import 'dart:developer';
import 'package:flutter/services.dart';
import 'reader.g.dart'
    as pigeon; // Import the Pigeon-generated code with namespace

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
  Future<Map<String, dynamic>?> readTag({
    required String password,
    required int memBank,
    required int address,
    required int wordCount,
    String? targetEpc,
  }) async {
    try {
      final result = await _api.readTag(
        password,
        memBank,
        address,
        wordCount,
        targetEpc,
      );

      if (result.success == true) {
        return {
          'data': result.data,
          'success': result.success,
          'errorMessage': result.errorMessage,
        };
      }
      return null;
    } catch (e) {
      log('ReaderRH03: readTag error: $e');
      return null;
    }
  }

  // Convert the named parameters to positional parameters
  Future<bool> writeTag({
    required String password,
    required int memBank,
    required int address,
    required int wordCount,
    required String data,
    String? targetEpc,
  }) async {
    try {
      return await _api.writeTag(
        password,
        memBank,
        address,
        wordCount,
        data,
        targetEpc,
      );
    } catch (e) {
      log('ReaderRH03: writeTag error: $e');
      return false;
    }
  }

  // Convert the named parameters to positional parameters
  Future<bool> lockTag({
    required String password,
    required int memBank,
    required int lockAction,
    String? targetEpc,
  }) async {
    try {
      return await _api.lockTag(password, memBank, lockAction, targetEpc);
    } catch (e) {
      log('ReaderRH03: lockTag error: $e');
      return false;
    }
  }

  // Convert the named parameters to positional parameters
  Future<bool> killTag({required String password, String? targetEpc}) async {
    try {
      return await _api.killTag(password, targetEpc);
    } catch (e) {
      log('ReaderRH03: killTag error: $e');
      return false;
    }
  }
}
