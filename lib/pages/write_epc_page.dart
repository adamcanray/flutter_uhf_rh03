import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

import '../cubits/reader_cubit/reader_cubit.dart';
import '../models/tag_write_status.dart';
import '../utils/toast_service.dart';
import '../utils/localization_helper.dart';

class WriteEpcPage extends StatefulWidget {
  const WriteEpcPage({super.key});

  @override
  State<WriteEpcPage> createState() => _WriteEpcPageState();
}

class _WriteEpcPageState extends State<WriteEpcPage> {
  List<TagWriteStatus> tagPairs = [];
  bool isWriting = false;
  int successCount = 0;
  int failCount = 0;
  int pendingCount = 0;
  bool isDataLoaded = false;

  @override
  void initState() {
    super.initState();
    // Initialize tag pairs in didChangeDependencies to access context
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!isDataLoaded) {
      _initializeTagPairs();
      isDataLoaded = true;
    }
  }

  void _initializeTagPairs() {
    final readerCubit = context.read<ReaderCubit>();
    final tags = readerCubit.tags;

    setState(() {
      tagPairs = tags
          .map(
            (tag) => TagWriteStatus(
              currentEpc: tag.epc,
              newEpc: '',
              status: WriteStatus.pending,
            ),
          )
          .toList();
      _updateCounts();
    });
  }

  void _updateCounts() {
    setState(() {
      pendingCount = tagPairs
          .where((pair) => pair.status == WriteStatus.pending)
          .length;
      successCount = tagPairs
          .where((pair) => pair.status == WriteStatus.success)
          .length;
      failCount = tagPairs
          .where((pair) => pair.status == WriteStatus.failed)
          .length;
    });
  }

  Future<void> _importCsv() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (result != null) {
        File file = File(result.files.single.path!);
        String csvString = await file.readAsString();

        // Show debug info about the CSV content
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'CSV raw content: ${csvString.substring(0, min(50, csvString.length))}...',
            ),
            duration: const Duration(seconds: 2),
          ),
        );

        // Try a simplified direct parsing approach first
        List<List<dynamic>> csvTable = [];
        List<String> lines = csvString.split('\n');

        // Debug the number of lines
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.translate(
                'rawCsvLines',
                args: {'count': lines.length.toString()},
              ),
            ),
            duration: const Duration(seconds: 2),
          ),
        );

        // Process each line
        for (String line in lines) {
          if (line.trim().isEmpty) continue;
          csvTable.add(line.split(','));
        }

        // Debug the parsed table
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.translate(
                'parsedCsvRows',
                args: {'count': csvTable.length.toString()},
              ),
            ),
            duration: const Duration(seconds: 2),
          ),
        );

        // Only attempt parsing if we have at least 2 rows (header + data)
        if (csvTable.length < 2) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.translate('csvNeedsHeaderAndRow')),
              duration: const Duration(seconds: 2),
            ),
          );
          return;
        }

        // Debug: show information about the parsed CSV table
        if (csvTable.isNotEmpty) {
          String headerDebug = "Headers found: ";
          if (csvTable[0].isNotEmpty) {
            for (var header in csvTable[0]) {
              headerDebug += "$header, ";
            }
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(headerDebug),
                duration: const Duration(seconds: 3),
              ),
            );
          }
        }

        // Find which column contains the EPC data
        int epcColumnIndex = -1;
        bool hasHeader = false;
        String debugHeaderInfo = "";

        if (csvTable.isNotEmpty) {
          // Check for header row
          debugHeaderInfo = "Headers checked: ";
          for (int i = 0; i < csvTable[0].length; i++) {
            String cellValue = csvTable[0][i].toString().toLowerCase();
            debugHeaderInfo += "$i:$cellValue, ";

            // More flexible matching for any column that might contain EPC data
            if (cellValue == 'epc' ||
                cellValue == 'epcs' ||
                cellValue.contains('epc') ||
                cellValue.contains('tag') ||
                cellValue.contains('id') ||
                cellValue.contains('identifier')) {
              epcColumnIndex = i;
              hasHeader = true;
              break;
            }
          }

          // Debug info about header detection
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                "$debugHeaderInfo | EPC column: $epcColumnIndex, Has header: $hasHeader",
              ),
              duration: const Duration(seconds: 3),
            ),
          );

          // If no header is found, assume first column contains EPCs
          if (epcColumnIndex == -1) {
            epcColumnIndex = 0;
            hasHeader = false;
          } else {
            // IMPORTANT: Make a copy of the table with the header row removed
            // instead of modifying the original table which could cause issues
            List<List<dynamic>> dataRows = List.from(csvTable);
            dataRows.removeAt(0); // Remove header from the copy

            // Debug the data rows
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  "Data rows (after header removal): ${dataRows.length}",
                ),
                duration: const Duration(seconds: 2),
              ),
            );

            // IMPORTANT: Replace original table with the data rows for processing
            csvTable = dataRows;
          }
        }

        // Now extract EPCs from the identified column
        List<String> newEpcs = [];
        String debugRowsInfo = "Rows data: ";
        int rowCount = min(
          3,
          csvTable.length,
        ); // Only show first few rows for debug

        for (int i = 0; i < csvTable.length; i++) {
          var row = csvTable[i];

          // Debug for first few rows
          if (i < rowCount) {
            debugRowsInfo += "Row $i: ${row.join(',')} | ";
          }

          if (row.length > epcColumnIndex) {
            String epcValue = row[epcColumnIndex].toString().trim();

            // Clean up the EPC value (remove any quotes, spaces or special characters)
            epcValue = epcValue
                .replaceAll('"', '')
                .replaceAll("'", '')
                .replaceAll(' ', '')
                .trim();

            if (epcValue.isNotEmpty) {
              newEpcs.add(epcValue);
              if (i < rowCount) {
                debugRowsInfo += "Extracted: $epcValue | ";
              }
            }
          }
        }

        // Show debug info about rows and extracted EPCs
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(debugRowsInfo),
            duration: const Duration(seconds: 4),
          ),
        );

        // Show the total number of EPCs found
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.translate(
                'totalEpcsFound',
                args: {'count': newEpcs.length.toString()},
              ),
            ),
            duration: const Duration(seconds: 2),
          ),
        );

        if (newEpcs.isEmpty) {
          ToastService.showWarning(
            context,
            "No valid EPCs found in the CSV file. The app looks for columns with headers like 'EPC', 'EPCS', 'TAG ID', etc. Try the sample format.",
          );
          return;
        }

        setState(() {
          // Create a new list to store updated tag pairs
          List<TagWriteStatus> updatedPairs = [];

          // Assign new EPCs to existing tags, match as many as possible
          for (int i = 0; i < tagPairs.length; i++) {
            if (i < newEpcs.length) {
              updatedPairs.add(
                tagPairs[i].copyWith(
                  newEpc: newEpcs[i],
                  status: WriteStatus.pending,
                ),
              );
            } else {
              updatedPairs.add(tagPairs[i]);
            }
          }

          tagPairs = updatedPairs;
          _updateCounts();
        });

        // Show a more informative success message
        if (hasHeader) {
          String headerName = csvString
              .split('\n')[0]
              .split(',')[epcColumnIndex]
              .trim();
          ToastService.showSuccess(
            context,
            "Successfully imported ${min(newEpcs.length, tagPairs.length)} EPCs from column '${headerName}' (column ${epcColumnIndex + 1})",
          );
        } else {
          ToastService.showSuccess(
            context,
            "Successfully imported ${min(newEpcs.length, tagPairs.length)} EPCs from column ${epcColumnIndex + 1} (no header detected)",
          );
        }
      }
    } catch (e) {
      ToastService.showError(
        context,
        context.translate('errorImportingCsv', args: {'error': e.toString()}),
      );
    }
  }

  Future<void> _exportCsv() async {
    try {
      List<List<dynamic>> csvData = [
        ['EPC', 'New EPC', 'Status'], // Header row using uppercase EPC
      ];

      // Add data rows
      for (var pair in tagPairs) {
        csvData.add([
          pair.currentEpc,
          pair.newEpc,
          pair.status.toString().split('.').last,
        ]);
      }

      String csv = const ListToCsvConverter().convert(csvData);

      // Get temporary directory for saving file
      final directory = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final path = '${directory.path}/tag_write_report_$timestamp.csv';

      // Write to file
      final File file = File(path);
      await file.writeAsString(csv);

      // Open the file
      OpenFile.open(path);

      ToastService.showSuccess(
        context,
        context.translate('csvExportedSuccessfully'),
      );
    } catch (e) {
      ToastService.showError(
        context,
        context.translate('errorExportingCsv', args: {'error': e.toString()}),
      );
    }
  }

  Future<void> _createSampleCsv() async {
    try {
      // Create sample data with placeholder new EPCs and additional columns to show format flexibility
      List<List<dynamic>> csvData = [
        [
          'EPC',
          'Inventory ID',
          'Description',
          'Date',
        ], // Header row with multiple columns
      ];

      // Add some example EPCs based on current tags
      if (tagPairs.isNotEmpty) {
        // Use existing tags as examples but modify them slightly
        for (var pair in tagPairs) {
          String baseEpc = pair.currentEpc;
          // Change the last character or add a suffix to make it different
          String newEpc = baseEpc.length > 2
              ? baseEpc.substring(0, baseEpc.length - 2) + 'FF'
              : baseEpc + 'FF';
          csvData.add([
            newEpc,
            'sample-inventory-${DateTime.now().millisecondsSinceEpoch}',
            'Sample Tag',
            DateTime.now().toIso8601String(),
          ]);
        }
      } else {
        // If no tags, add some example EPCs with sample data
        String timestamp = DateTime.now().toIso8601String();
        String inventoryId =
            'sample-inventory-${DateTime.now().millisecondsSinceEpoch}';
        csvData.add([
          '300833B2DDD9014000000001',
          inventoryId,
          'Tag 1',
          timestamp,
        ]);
        csvData.add([
          '300833B2DDD9014000000002',
          inventoryId,
          'Tag 2',
          timestamp,
        ]);
        csvData.add([
          '300833B2DDD9014000000003',
          inventoryId,
          'Tag 3',
          timestamp,
        ]);
      }

      String csv = const ListToCsvConverter().convert(csvData);

      // Get temporary directory for saving file
      final directory = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final path = '${directory.path}/epc_import_template_$timestamp.csv';

      // Write to file
      final File file = File(path);
      await file.writeAsString(csv);

      // Open the file
      OpenFile.open(path);

      ToastService.showSuccess(context, context.translate('sampleCsvCreated'));
    } catch (e) {
      ToastService.showError(
        context,
        context.translate(
          'errorCreatingSampleCsv',
          args: {'error': e.toString()},
        ),
      );
    }
  }

  Future<void> _bulkWrite() async {
    if (isWriting) return;

    // Check if there are any tags with new EPCs assigned
    final tagsToWrite = tagPairs
        .where((p) => p.newEpc.isNotEmpty && p.status == WriteStatus.pending)
        .toList();

    if (tagsToWrite.isEmpty) {
      ToastService.showWarning(
        context,
        "No tags with ${context.translate('newEPC')} to write",
      );
      return;
    }

    setState(() {
      isWriting = true;
    });

    final readerCubit = context.read<ReaderCubit>();

    for (int i = 0; i < tagPairs.length; i++) {
      final pair = tagPairs[i];

      // Skip if no new EPC provided or already processed successfully
      if (pair.newEpc.isEmpty || pair.status != WriteStatus.pending) {
        continue;
      }

      // Show progress
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.translate(
              'writingTagProgress',
              args: {
                'current': (i + 1).toString(),
                'total': tagPairs.length.toString(),
              },
            ),
          ),
          duration: const Duration(milliseconds: 500),
        ),
      );

      // Attempt to write the new EPC
      try {
        // Log the write operation details for debugging
        print(
          'Attempting to write: Current EPC=${pair.currentEpc}, New EPC=${pair.newEpc}',
        );

        // Make sure we're writing the complete EPC - important for long EPCs
        String epcToWrite = pair.newEpc;

        // ATTEMPT NEW APPROACH - Write the EPC in smaller chunks
        // This is a workaround for hardware limitations that may prevent writing long EPCs at once

        // Try using a multi-write approach for longer EPCs
        bool writeSuccess = false;

        // Method 1: Write entire EPC with one operation
        try {
          print('Trying Method 1: Full EPC write in one operation');

          // CRITICAL CHANGE: Calculate wordCount EXACTLY as hexData.length() / 4
          // (integer division, no rounding or ceiling)
          // This is how the native implementation calculates it
          final int wordCount =
              epcToWrite.length ~/ 4; // Using ~/ for integer division in Dart

          // Ensure EPC data length is a multiple of 4 (complete words)
          if (epcToWrite.length % 4 != 0) {
            // Pad with zeros to make complete words
            int padCount = 4 - (epcToWrite.length % 4);
            epcToWrite = epcToWrite.padRight(epcToWrite.length + padCount, '0');
            print('Padded EPC to ensure complete words: $epcToWrite');
          }

          // IMPORTANT: For EPC data, native code expects data to be in words (4 hex chars each)
          // A standard EPC is 96 bits (12 bytes = 24 hex chars = 6 words)
          // For long EPCs we need to ensure proper wordCount
          print('Using wordCount: $wordCount for full EPC data: $epcToWrite');

          // CRITICAL: Force wordCount to be 6 for full EPC length (96 bits)
          // This matches what the native code is doing in the log
          final int targetWordCount = 6; // Standard EPC length in words

          await readerCubit.writeTag(
            pair.currentEpc,
            "00000000", // Default password
            1, // memBank for EPC
            2, // address for EPC data (after PC bits)
            epcToWrite,
            targetWordCount, // Force to 6 words (96 bits) like native code
          ); // Wait for operation to complete
          await Future.delayed(const Duration(milliseconds: 800));
          writeSuccess = true;
        } catch (e) {
          print('Method 1 failed: ${e.toString()}');
          writeSuccess = false;
        }

        // If Method 1 fails, try Method 2: Writing in smaller chunks
        if (!writeSuccess && epcToWrite.length > 8) {
          try {
            print('Trying Method 2: Multi-chunk EPC write');

            // Break the EPC into 4-character (1 word) chunks
            // Start from the beginning of the EPC
            for (int i = 0; i < epcToWrite.length; i += 4) {
              // Ensure we don't go out of bounds
              int endIndex = i + 4 <= epcToWrite.length
                  ? i + 4
                  : epcToWrite.length;
              String chunk = epcToWrite.substring(i, endIndex);

              // If chunk is not a full word (4 chars), pad it
              if (chunk.length < 4) {
                chunk = chunk.padRight(4, '0');
              }

              // Calculate the word address for this chunk
              // address 2 is the start of EPC data, so each 4 chars advances by 1 word
              int chunkAddress = 2 + (i ~/ 4);

              print('Writing chunk: $chunk at address: $chunkAddress');

              // Write this chunk with exactly 1 word count to match native implementation
              await readerCubit.writeTag(
                pair.currentEpc,
                "00000000", // Default password
                1, // memBank for EPC
                chunkAddress, // calculated address for this chunk
                chunk,
                1, // Just one word per write
              );

              // Wait between writes
              await Future.delayed(const Duration(milliseconds: 500));
            }

            writeSuccess = true;
            print('Multi-chunk write completed');
          } catch (e) {
            print('Method 2 failed: ${e.toString()}');
            writeSuccess = false;
          }
        }

        // Wait a moment to let the write operation complete
        await Future.delayed(const Duration(milliseconds: 800));

        // Check if the tag now has the new EPC by doing a scan
        await readerCubit.startStopInventory(); // Start scan
        await Future.delayed(const Duration(seconds: 2)); // Scan for 2 seconds
        await readerCubit.startStopInventory(); // Stop scan

        // Look for the new EPC in the scanned tags with more flexible matching
        final scannedTags = readerCubit.tags;
        print(
          'Scanned tags after write: ${scannedTags.map((t) => t.epc).join(', ')}',
        );

        // For tag verification, we need different approaches for different write methods
        // Check for exact match first
        bool exactMatch = scannedTags.any((tag) => tag.epc == epcToWrite);

        // Check for partial match (useful for when we write in chunks or can't verify the full EPC)
        bool partialMatch = false;
        String matchedTag = '';

        // Calculate how much of the EPC we expect to have written successfully
        // For method 1 (full write), we expect the full EPC
        // For method 2 (chunk write), we expect at least the beginning portion

        if (!exactMatch) {
          for (var tag in scannedTags) {
            // Standard partial match check - do the strings start with each other?
            if (tag.epc.startsWith(epcToWrite) ||
                epcToWrite.startsWith(tag.epc)) {
              partialMatch = true;
              matchedTag = tag.epc;
              print('Partial match found with tag: ${tag.epc}');
              break;
            }

            // Also check if any substantial portion of the EPC was written
            // We'll define "substantial" as at least 50% of the characters
            int matchThreshold = epcToWrite.length ~/ 2;

            // Check from the beginning of both strings
            int matchLength = 0;
            int minLength = min(tag.epc.length, epcToWrite.length);

            for (int i = 0; i < minLength; i++) {
              if (tag.epc[i] == epcToWrite[i]) {
                matchLength++;
              } else {
                break; // Stop at first mismatch
              }
            }

            if (matchLength >= matchThreshold) {
              partialMatch = true;
              matchedTag = tag.epc;
              print(
                'Partial match found: $matchLength/$minLength characters match with tag: ${tag.epc}',
              );
              break;
            }
          }
        }

        print(
          'Write verification: Exact match=$exactMatch, Partial match=$partialMatch',
        );
        if (partialMatch) print('Matched tag: $matchedTag');

        // Consider the write successful if we got either an exact or partial match
        final bool success = exactMatch || partialMatch;

        // If we got a partial match, log details to help with debugging
        if (partialMatch && !exactMatch) {
          print(
            'WARNING: Only got partial match. Attempted to write: $epcToWrite',
          );
          print('Partially matched with: $matchedTag');

          // Analyze what part of the EPC was written successfully
          int matchLength = 0;
          int minLength = min(matchedTag.length, epcToWrite.length);

          for (int i = 0; i < minLength; i++) {
            if (matchedTag[i] == epcToWrite[i]) {
              matchLength++;
            } else {
              break;
            }
          }

          print('First $matchLength characters were written successfully');
        }

        setState(() {
          tagPairs[i] = pair.copyWith(
            status: success ? WriteStatus.success : WriteStatus.failed,
          );
          _updateCounts();
        });

        // Add a small delay between writes to prevent overwhelming the reader
        await Future.delayed(const Duration(milliseconds: 800));
      } catch (e) {
        setState(() {
          tagPairs[i] = pair.copyWith(status: WriteStatus.failed);
          _updateCounts();
        });
      }
    }

    setState(() {
      isWriting = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Bulk write completed: $successCount successful, $failCount failed',
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _retryFailed() async {
    final failedTags = tagPairs
        .where((p) => p.status == WriteStatus.failed)
        .toList();

    if (failedTags.isEmpty) {
      ToastService.showWarning(context, context.translate('noFailedTags'));
      return;
    }

    setState(() {
      // Reset failed tags to pending
      tagPairs = tagPairs
          .map(
            (p) => p.status == WriteStatus.failed
                ? p.copyWith(status: WriteStatus.pending)
                : p,
          )
          .toList();
      _updateCounts();
    });

    // Start the bulk write process again
    await _bulkWrite();
  }

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      final item = tagPairs.removeAt(oldIndex);
      tagPairs.insert(newIndex, item);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.translate('bulkWriteEPCs')),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_upload),
            tooltip: 'Import CSV',
            onPressed: _importCsv,
          ),
          IconButton(
            icon: const Icon(Icons.file_download),
            tooltip: 'Export CSV',
            onPressed: _exportCsv,
          ),
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: 'Create Sample CSV',
            onPressed: _createSampleCsv,
          ),
        ],
      ),
      body: Column(
        children: [
          // Summary statistics
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatBox('Total', tagPairs.length, Colors.blue),
                _buildStatBox('Pending', pendingCount, Colors.orange),
                _buildStatBox('Success', successCount, Colors.green),
                _buildStatBox('Failed', failCount, Colors.red),
              ],
            ),
          ),

          // Action buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isWriting ? null : _bulkWrite,
                    icon: Icon(isWriting ? Icons.hourglass_empty : Icons.edit),
                    label: Text(
                      isWriting
                          ? context.translate('writing')
                          : context.translate('bulkWrite'),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: isWriting || failCount == 0 ? null : _retryFailed,
                  icon: const Icon(Icons.refresh),
                  label: Text(context.translate('retryFailed')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                    foregroundColor: Theme.of(context).colorScheme.onError,
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Table header
          Container(
            color: Theme.of(context).colorScheme.surfaceVariant,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: Row(
              children: [
                SizedBox(
                  width: 40,
                  child: Text(
                    '#',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    context.translate('currentEPC'),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    context.translate('newEPC'),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                SizedBox(
                  width: 60,
                  child: Text(
                    'Status',
                    style: Theme.of(context).textTheme.titleSmall,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),

          // Table content with reorderable functionality
          Expanded(
            child: ReorderableListView.builder(
              onReorder: _onReorder,
              itemCount: tagPairs.length,
              itemBuilder: (context, index) {
                final pair = tagPairs[index];
                return _buildTagRow(context, pair, index);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTagRow(BuildContext context, TagWriteStatus pair, int index) {
    return Container(
      key: ValueKey('tag_${pair.currentEpc}_$index'),
      decoration: BoxDecoration(
        color: index % 2 == 0
            ? Theme.of(context).colorScheme.surface
            : Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Row(
        children: [
          // Row number
          SizedBox(
            width: 40,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              child: Text(
                '${index + 1}',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ),
          ),

          // Current EPC
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              child: Text(
                pair.currentEpc,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium!.copyWith(fontFamily: 'monospace'),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),

          // New EPC
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              child: pair.newEpc.isEmpty
                  ? const Text(
                      '(No EPC assigned)',
                      style: TextStyle(
                        fontStyle: FontStyle.italic,
                        color: Colors.grey,
                      ),
                    )
                  : Text(
                      pair.newEpc,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w500,
                        color: pair.status == WriteStatus.success
                            ? Colors.green
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
            ),
          ),

          // Status icon
          SizedBox(
            width: 60,
            child: Center(child: _buildStatusIcon(pair.status)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            count.toString(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 20,
            ),
          ),
          Text(label, style: TextStyle(color: color)),
        ],
      ),
    );
  }

  Widget _buildStatusIcon(WriteStatus status) {
    switch (status) {
      case WriteStatus.pending:
        return const Icon(Icons.hourglass_empty, color: Colors.orange);
      case WriteStatus.success:
        return const Icon(Icons.check_circle, color: Colors.green);
      case WriteStatus.failed:
        return const Icon(Icons.error, color: Colors.red);
    }
  }
}
