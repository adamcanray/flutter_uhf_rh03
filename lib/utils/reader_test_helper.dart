import 'dart:developer';
import 'package:flutter/material.dart';
import '../cubits/reader_cubit/reader_cubit.dart';
import '../utils/toast_service.dart';

/// Test helper to verify reader functionality
class ReaderTestHelper {
  /// Performs a connection test to verify reader functionality
  static Future<void> performReaderTest(
    BuildContext context,
    ReaderCubit readerCubit,
  ) async {
    log('ReaderTestHelper >> performReaderTest()');

    // Show a toast indicating test in progress
    ToastService.showInfo(context, 'Testing reader connection...');

    // Step 1: Check if the reader is connected
    if (!readerCubit.isConnected) {
      log('ReaderTestHelper >> Reader not connected, attempting to connect');
      bool connected = await readerCubit.ensureConnected();
      if (!connected) {
        ToastService.showError(context, 'Failed to connect to reader');
        return;
      }
    }

    // Step 2: Test getting reader temperature (a simple operation)
    try {
      log('ReaderTestHelper >> Getting reader temperature');
      int? temp = await readerCubit.getTemperature();
      if (temp != null) {
        ToastService.showSuccess(
          context,
          'Reader test successful! Temperature: $temp°C',
        );
      } else {
        ToastService.showWarning(
          context,
          'Reader connected but temperature reading failed',
        );
      }
    } catch (e) {
      log('ReaderTestHelper >> Error testing reader: $e');
      ToastService.showError(context, 'Reader test failed: $e');
    }
  }
}
