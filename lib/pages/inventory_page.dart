import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'dart:math';

import '../cubits/reader_cubit/reader_cubit.dart';
import '../models/models.dart';
import '../utils/utils.dart';
import '../utils/localization_helper.dart';
import '../services/tag_export_service.dart';
import '../services/settings_storage_service.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  @override
  Widget build(BuildContext context) {
    ReaderCubit readerCubit = context.watch<ReaderCubit>();
    List<Tag> tags = readerCubit.tags;
    bool isScanning = readerCubit.isScanning;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.translate('appTitle')),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.7),
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        actions: [
          // Export button
          IconButton(
            icon: const Icon(Icons.file_download),
            tooltip: context.translate('exportTags'),
            onPressed: tags.isEmpty
                ? null
                : () {
                    _showExportDialog(context, tags);
                  },
          ),
          // Bulk Write button
          IconButton(
            icon: const Icon(Icons.edit_note),
            tooltip: context.translate('bulkWriteEPCs'),
            onPressed: tags.isEmpty
                ? null
                : () {
                    if (isScanning) {
                      ToastService.showWarning(
                        context,
                        context.translate(
                          'stopScanningBeforeAccessing',
                          args: {'feature': context.translate('bulkWriteEPCs')},
                        ),
                      );
                    } else {
                      context.go('/write-epc');
                    }
                  },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: context.translate('readerSettings'),
            onPressed: () {
              if (isScanning) {
                ToastService.showWarning(
                  context,
                  context.translate(
                    'stopScanningBeforeAccessing',
                    args: {'feature': context.translate('settings')},
                  ),
                );
              } else {
                context.go('/settings');
              }
            },
          ),
        ],
      ),
      body: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Status bar with tag count and scan status
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            width: double.infinity,
            color: isScanning
                ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                : Theme.of(context).colorScheme.surface,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(
                  text: TextSpan(
                    style: Theme.of(context).textTheme.bodyMedium,
                    children: [
                      TextSpan(
                        text:
                            context
                                .translate(
                                  'tagCount',
                                  args: {'count': tags.length.toString()},
                                )
                                .split(': ')[0] +
                            ': ',
                      ),
                      TextSpan(
                        text: '${tags.length}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildScanStatusChip(isScanning),
              ],
            ),
          ),

          // Tag list
          Expanded(
            child: tags.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.nfc,
                          size: 64,
                          color: Theme.of(
                            context,
                          ).colorScheme.primary.withOpacity(0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isScanning
                              ? context.translate('scanningForTags')
                              : context.translate('noTagsFound'),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isScanning
                              ? context.translate('bringTagsCloser')
                              : context.translate('pressStartToBegin'),
                          style: Theme.of(context).textTheme.bodyMedium!
                              .copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurface.withOpacity(0.7),
                              ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(8),
                    itemCount: tags.length,
                    itemBuilder: (context, index) {
                      return _buildSwipeableTagCard(
                        context,
                        tags[index],
                        readerCubit,
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      icon: Icon(isScanning ? Icons.stop : Icons.play_arrow),
                      label: Text(
                        isScanning
                            ? context.translate('stopScan')
                            : context.translate('startScan'),
                      ),
                      onPressed: () {
                        readerCubit.startStopInventory();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: isScanning
                            ? Colors.red
                            : Theme.of(context).colorScheme.primary,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: isScanning ? null : () => readerCubit.clear(),
                    style: FilledButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.secondary,
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 12,
                      ),
                    ),
                    child: Text(context.translate('clear')),
                  ),
                  const SizedBox(width: 8),
                  if (tags.isNotEmpty)
                    FilledButton.icon(
                      onPressed: () => _showActionsDialog(context, tags),
                      icon: const Icon(Icons.more_horiz),
                      label: Text(context.translate('actions')),
                      style: FilledButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.tertiary,
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScanStatusChip(bool isScanning) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isScanning
            ? Colors.green.withOpacity(0.2)
            : Colors.grey.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isScanning ? Colors.green : Colors.grey,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isScanning)
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(right: 6),
              decoration: const BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
              ),
            ),
          Text(
            isScanning
                ? context.translate('scanning')
                : context.translate('idle'),
            style: TextStyle(
              color: isScanning ? Colors.green : Colors.grey,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwipeableTagCard(
    BuildContext context,
    Tag tag,
    ReaderCubit readerCubit,
  ) {
    return Dismissible(
      key: ValueKey(tag.epc),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16.0),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      direction: DismissDirection.endToStart, // Only swipe right to left
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (BuildContext dialogContext) {
            return AlertDialog(
              title: Text(context.translate('confirmDeletion')),
              content: Text(
                context.translate(
                  'removeTag',
                  args: {
                    'epc':
                        '${tag.epc.substring(0, min(tag.epc.length, 12))}...',
                  },
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: Text(context.translate('cancel')),
                ),
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: Text(
                    context.translate('delete'),
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            );
          },
        );
      },
      onDismissed: (direction) {
        // Call the ReaderCubit to remove the tag
        readerCubit.removeTag(tag.epc);

        // Show a snackbar to indicate deletion
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Tag ${tag.epc.substring(0, min(tag.epc.length, 12))}... removed',
            ),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () {
                // This is a placeholder for undo functionality
                // In a real app, you would restore the tag
                // For now, we just inform the user it's not implemented
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(context.translate('undoNotImplemented')),
                  ),
                );
              },
            ),
          ),
        );
      },
      child: _buildTagCard(context, tag),
    );
  }

  Widget _buildTagCard(BuildContext context, Tag tag) {
    final colorScheme = Theme.of(context).colorScheme;
    final signalStrength =
        (tag.rssi + 100) / 100; // Normalize RSSI to 0-1 range
    final signalColor = _getSignalColor(tag.rssi);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          _showTagActionsModal(context, tag);
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.nfc,
                              size: 18,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'EPC',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tag.epc,
                          style: Theme.of(context).textTheme.bodyMedium!
                              .copyWith(
                                fontFamily: 'monospace',
                                fontWeight: FontWeight.w500,
                              ),
                        ),

                        // Show TID if available and inventoryTid is enabled in settings
                        FutureBuilder<Map<String, dynamic>>(
                          future: SettingsStorageService.getInstance().then(
                            (service) => service.loadDeviceSettings(),
                          ),
                          builder: (context, snapshot) {
                            // Show TID if setting is enabled and tag has TID
                            final bool showTid =
                                snapshot.hasData &&
                                (snapshot.data?['inventoryTid'] == true) &&
                                tag.tid != null &&
                                tag.tid!.isNotEmpty;

                            if (showTid) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.fingerprint,
                                        size: 18,
                                        color: colorScheme.tertiary,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'TID',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: colorScheme.tertiary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    tag.tid!,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium!
                                        .copyWith(
                                          fontFamily: 'monospace',
                                          fontWeight: FontWeight.w500,
                                          fontSize: 13,
                                        ),
                                  ),
                                ],
                              );
                            }

                            return const SizedBox.shrink(); // Don't show TID section
                          },
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Count: ${tag.count}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            'RSSI: ${tag.rssi} dBm',
                            style: TextStyle(
                              fontSize: 12,
                              color: signalColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _buildSignalStrengthIndicator(
                            signalStrength,
                            signalColor,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSignalStrengthIndicator(double strength, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(4, (index) {
        final isActive = strength * 4 >= index + 1;
        return Container(
          width: 3,
          height: 6 + (index * 2),
          margin: const EdgeInsets.only(right: 2),
          decoration: BoxDecoration(
            color: isActive ? color : color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(1),
          ),
        );
      }),
    );
  }

  Color _getSignalColor(int rssi) {
    if (rssi > -60) return Colors.green;
    if (rssi > -70) return Colors.lime;
    if (rssi > -80) return Colors.orange;
    return Colors.red;
  }

  void _showTagActionsModal(BuildContext context, Tag tag) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(Icons.nfc),
                  const SizedBox(width: 16),
                  Text(
                    'Tag ${context.translate('actions')}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'EPC: ${tag.epc}',
                style: const TextStyle(fontFamily: 'monospace'),
              ),
              const SizedBox(height: 16),
              const Divider(),
              TagActionButton(
                icon: Icons.read_more,
                label: 'Read Tag Memory',
                onPressed: () {
                  // Navigate to read page
                  Navigator.pop(context);
                  _showReadWriteDialog(context, tag, true);
                },
              ),
              TagActionButton(
                icon: Icons.edit,
                label: 'Write Tag Memory',
                onPressed: () {
                  // Navigate to write page
                  Navigator.pop(context);
                  _showReadWriteDialog(context, tag, false);
                },
              ),
              TagActionButton(
                icon: Icons.lock,
                label: 'Lock Tag',
                onPressed: () {
                  // Navigate to lock page
                  Navigator.pop(context);
                  _showLockDialog(context, tag);
                },
              ),
              TagActionButton(
                icon: Icons.dangerous,
                label: 'Kill Tag',
                isDestructive: true,
                onPressed: () {
                  // Navigate to kill page
                  Navigator.pop(context);
                  _showKillDialog(context, tag);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showReadWriteDialog(BuildContext context, Tag tag, bool isRead) {
    final TextEditingController dataController = TextEditingController();
    final TextEditingController passwordController = TextEditingController(
      text: '00000000',
    );

    // Memory bank selection
    int selectedMemBank = 1; // Default to EPC (1)

    // Address and word count controllers
    final TextEditingController addressController = TextEditingController(
      text: '2',
    );
    final TextEditingController wordCountController = TextEditingController(
      text: '6',
    );

    // Password is required for reserved memory and for write operations
    bool needsPassword = !isRead || selectedMemBank == 0;

    // For write operations, initialize with current data if reading EPC
    if (!isRead && selectedMemBank == 1) {
      dataController.text = tag.epc;
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            // Update password visibility based on selected options
            needsPassword = !isRead || selectedMemBank == 0;

            return AlertDialog(
              title: Text(isRead ? 'Read Tag Memory' : 'Write Tag Memory'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tag EPC: ${tag.epc}',
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                    const SizedBox(height: 16),

                    // Memory bank selection
                    Text(context.translate('memoryBank')),
                    DropdownButtonFormField<int>(
                      value: selectedMemBank,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 0,
                          child: Text(context.translate('reserved')),
                        ),
                        DropdownMenuItem(
                          value: 1,
                          child: Text(context.translate('epc')),
                        ),
                        DropdownMenuItem(
                          value: 2,
                          child: Text(context.translate('tid')),
                        ),
                        DropdownMenuItem(
                          value: 3,
                          child: Text(context.translate('user')),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedMemBank = value!;
                          // Adjust word count based on memory bank
                          if (value == 1) {
                            // EPC
                            wordCountController.text = '6';
                            addressController.text = '2';
                          } else if (value == 2) {
                            // TID
                            wordCountController.text = '4';
                            addressController.text = '0';
                          } else {
                            wordCountController.text = '4';
                            addressController.text = '0';
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 12),

                    // Address and word count
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(context.translate('addressWord')),
                              TextField(
                                controller: addressController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(context.translate('wordCountAuto')),
                              TextField(
                                controller: wordCountController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  helperText: 'Calculated from data length',
                                  helperStyle: TextStyle(fontSize: 10),
                                ),
                                readOnly:
                                    true, // Make it read-only since it's auto-calculated
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Password field (visible for reserved memory or write operations)
                    if (needsPassword) ...[
                      Text(context.translate('passwordHex')),
                      TextField(
                        controller: passwordController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          hintText: '00000000',
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Data field (for write operations or to display read results)
                    Text(isRead ? 'Read Result:' : 'Data to Write (Hex):'),
                    TextField(
                      controller: dataController,
                      readOnly: isRead, // Read-only if this is a read operation
                      maxLines: isRead ? 3 : 1,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        hintText: isRead
                            ? 'Data will appear here after reading...'
                            : 'Enter data in hexadecimal format (e.g., 00010203)',
                        helperText: isRead
                            ? null
                            : 'Use even number of hex chars (0-9, A-F). Each 4 chars = 1 word.',
                        helperMaxLines: 3,
                        filled: isRead,
                        fillColor: isRead ? Colors.grey.withOpacity(0.1) : null,
                      ),
                      onChanged: isRead
                          ? null
                          : (value) {
                              // Auto-update word count when data changes
                              if (value.isNotEmpty) {
                                final dataWords = value.length ~/ 4;
                                if (dataWords > 0) {
                                  wordCountController.text = dataWords
                                      .toString();
                                }
                              }
                            },
                    ),

                    // Additional instructions for reliable writing
                    if (!isRead) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: Colors.blue.withOpacity(0.3),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Tips for reliable writing:',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 4),
                            Text(
                              '• Hold the tag steady and close to the reader',
                            ),
                            Text(
                              '• Ensure data is valid hexadecimal (0-9, A-F)',
                            ),
                            Text(
                              '• Word count must match data length (2 hex chars = 1 byte, 4 hex chars = 1 word)',
                            ),
                            Text(
                              '• For best results, use higher power settings',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    // Get the ReaderCubit instance
                    final readerCubit = context.read<ReaderCubit>();

                    // Convert input fields to appropriate types
                    final password = passwordController.text;
                    final address = int.tryParse(addressController.text) ?? 0;
                    int wordCount = int.tryParse(wordCountController.text) ?? 0;

                    if (isRead) {
                      // Perform tag read operation
                      readerCubit.readTag(
                        context,
                        tag.epc,
                        password,
                        selectedMemBank,
                        address,
                        wordCount,
                      );

                      // Listen for state changes to update the UI
                      readerCubit.stream.listen((state) {
                        if (state is ReaderTagReadSuccessState) {
                          dataController.text = state.data;
                        }
                      });
                    } else {
                      // Perform tag write operation
                      final data = dataController.text.trim();

                      // Validate data input
                      if (data.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              context.translate('dataCannotBeEmpty'),
                            ),
                          ),
                        );
                        return;
                      }

                      // Check if data is valid hex
                      final RegExp hexRegExp = RegExp(r'^[0-9A-Fa-f]+$');
                      if (!hexRegExp.hasMatch(data)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Data must contain only hexadecimal characters (0-9, A-F)',
                            ),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      // Check if data length is even (hex bytes must be pairs)
                      if (data.length % 2 != 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Data length must be even (each byte is 2 hex characters)',
                            ),
                            backgroundColor: Colors.orange,
                          ),
                        );
                        return;
                      }

                      // Verify word count matches data length
                      final int dataWords =
                          data.length ~/ 4; // 4 hex chars = 1 word (16 bits)

                      if (wordCount <= 0) {
                        // Automatically adjust wordCount to match data length
                        wordCountController.text = dataWords.toString();
                        wordCount = dataWords;
                      } else if (wordCount > dataWords) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Word count ($wordCount) exceeds data length ($dataWords words). '
                              'Adjusting to $dataWords.',
                            ),
                            backgroundColor: Colors.orange,
                          ),
                        );
                        wordCountController.text = dataWords.toString();
                        wordCount = dataWords;
                      }

                      // Show a confirmation dialog for destructive write operations
                      if (selectedMemBank == 0 || selectedMemBank == 1) {
                        final bool confirm =
                            await showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text(
                                  context.translate('confirmWriteOperation'),
                                ),
                                content: Text(
                                  'Writing to ${selectedMemBank == 0 ? 'Reserved' : 'EPC'} memory may '
                                  'permanently change tag identification. Are you sure you want to proceed?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: Text(context.translate('cancel')),
                                  ),
                                  FilledButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: Colors.red,
                                    ),
                                    child: Text(context.translate('proceed')),
                                  ),
                                ],
                              ),
                            ) ??
                            false;

                        if (!confirm) return;
                      }

                      // Call the write method
                      await readerCubit.writeTag(
                        tag.epc,
                        password,
                        selectedMemBank,
                        address,
                        data, // wordCount parameter removed as it's calculated from data length
                      );

                      // Close the dialog after write operation is complete
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                  ),
                  child: Text(isRead ? 'Read' : 'Write'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showLockDialog(BuildContext context, Tag tag) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(context.translate('lockTag')),
          content: Text(
            'This function is not implemented yet. It would allow you to lock the tag with EPC: ${tag.epc}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.translate('close')),
            ),
          ],
        );
      },
    );
  }

  void _showKillDialog(BuildContext context, Tag tag) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(context.translate('killTag')),
          content: Text(
            'This function is not implemented yet. It would permanently disable the tag with EPC: ${tag.epc}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.translate('close')),
            ),
          ],
        );
      },
    );
  }

  // Show dialog for exporting tags
  void _showExportDialog(BuildContext context, List<Tag> tags) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(context.translate('exportTags')),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 8,
            horizontal: 16,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                leading: const Icon(Icons.description, size: 20),
                title: Text(context.translate('exportToCsv')),
                onTap: () async {
                  Navigator.pop(context);
                  await _exportTags(context, tags, 'csv');
                },
              ),
              const Divider(height: 1),
              ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                leading: const Icon(Icons.table_chart, size: 20),
                title: Text(context.translate('exportToExcel')),
                onTap: () async {
                  Navigator.pop(context);
                  await _exportTags(context, tags, 'xlsx');
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  // Handle tag export
  Future<void> _exportTags(
    BuildContext context,
    List<Tag> tags,
    String format,
  ) async {
    try {
      final now = DateTime.now();
      final formatter =
          '${now.year}-${now.month}-${now.day}_${now.hour}-${now.minute}';
      final fileName =
          'rfid_tags_$formatter.${format == 'xlsx' ? 'xlsx' : 'csv'}';

      // Get the directory for storing files
      final directory = await getApplicationDocumentsDirectory();
      final path = '${directory.path}/$fileName';

      bool success = false;
      if (format == 'csv') {
        success = await TagExportService.exportToCSV(tags, path);
      } else {
        success = await TagExportService.exportToExcel(tags, path);
      }

      if (success) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Tags exported successfully to $path'),
              action: SnackBarAction(
                label: 'Open',
                onPressed: () {
                  // Open the file with a file viewer if available
                  OpenFile.open(path);
                },
              ),
            ),
          );
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.translate('failedToExportTags'))),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.translate(
                'errorExportingTags',
                args: {'error': e.toString()},
              ),
            ),
          ),
        );
      }
    }
  }

  // Show dialog with warehouse action options
  void _showActionsDialog(BuildContext context, List<Tag> tags) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('${context.translate('actions')}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.translate(
                  'selectActionFor',
                  args: {'count': tags.length.toString()},
                ),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context); // Close the dialog
                        _showWarehouseActionDialog(context, tags, 'in');
                      },
                      icon: const Icon(Icons.login, color: Colors.green),
                      label: const Text('IN'),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.green,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context); // Close the dialog
                        _showWarehouseActionDialog(context, tags, 'out');
                      },
                      icon: const Icon(Icons.logout, color: Colors.orange),
                      label: const Text('OUT'),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.orange,
                      ),
                    ),
                  ),
                ],
              ),
              // const SizedBox(height: 12),
              // // New option: Check tag(s) - for single tag only
              // if (tags.length == 1)
              //   ElevatedButton.icon(
              //     onPressed: () {
              //       Navigator.pop(context); // Close the dialog
              //       _showScanTagDialog(context, tags.first);
              //     },
              //     icon: const Icon(Icons.search, color: Colors.blue),
              //     label: const Text('Check Tag Status'),
              //     style: ElevatedButton.styleFrom(
              //       foregroundColor: Colors.blue,
              //       minimumSize: const Size(double.infinity, 36),
              //     ),
              //   ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  // Show dialog for warehouse actions (IN/OUT)
  void _showWarehouseActionDialog(
    BuildContext context,
    List<Tag> tags,
    String action,
  ) async {
    // Try to load saved endpoint settings
    final settingsService = await SettingsStorageService.getInstance();
    final settings = await settingsService.loadDeviceSettings();
    final savedEndpoint = settings['actionEndpoint'] as String?;
    final savedApiKey = settings['actionKey'] as String?;

    // If we have saved settings, use them directly
    if (savedEndpoint != null && savedEndpoint.isNotEmpty) {
      final success = await TagExportService.postActionToEndpoint(
        action,
        tags,
        savedEndpoint,
        savedApiKey ?? '',
      );

      // if (context.mounted) {
      if (success) {
        ToastService.showSuccess(
          context,
          'Successfully sent $action action to warehouse system',
        );
      } else {
        ToastService.showError(
          context,
          'Failed to send $action action to warehouse system',
        );
      }
      // }
      return;
    }

    // If no saved settings, show dialog to input them
    final TextEditingController endpointController = TextEditingController(
      text: 'https://api.example.com/warehouse-action',
    );
    final TextEditingController apiKeyController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('${context.translate('actions')}'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.translate(
                    'sendTagsAsAction',
                    args: {'count': tags.length.toString(), 'action': action},
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  context.translate('noEndpointSettings'),
                  style: const TextStyle(
                    fontStyle: FontStyle.italic,
                    fontSize: 12,
                    color: Colors.red,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: endpointController,
                  decoration: const InputDecoration(
                    labelText: 'API Endpoint',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: apiKeyController,
                  decoration: const InputDecoration(
                    labelText: 'API Key (optional)',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    isDense: true,
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 8),
                Text(
                  context.translate('saveSettingsTip'),
                  style: const TextStyle(
                    fontStyle: FontStyle.italic,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.pop(context);
                final success = await TagExportService.postActionToEndpoint(
                  action,
                  tags,
                  endpointController.text,
                  apiKeyController.text,
                );

                if (context.mounted) {
                  if (success) {
                    ToastService.showSuccess(
                      context,
                      'Successfully sent $action action to warehouse system',
                    );
                  } else {
                    ToastService.showError(
                      context,
                      'Failed to send $action action to warehouse system',
                    );
                  }
                }
              },
              child: const Text('Send'),
            ),
          ],
        );
      },
    );
  }

  // Show dialog for checking a single tag's status
  void _showScanTagDialog(BuildContext context, Tag tag) {
    final TextEditingController endpointController = TextEditingController(
      text: 'https://api.example.com',
    );
    final TextEditingController apiKeyController = TextEditingController();
    final TextEditingController itemIdController = TextEditingController();
    final TextEditingController quantityController = TextEditingController();

    String selectedAction = 'check';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            bool needsAdditionalFields = selectedAction != 'check';

            return AlertDialog(
              title: const Text('Tag Scan Options'),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: double.maxFinite,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'RFID Tag: ${tag.epc}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),

                      // Action selection
                      DropdownButtonFormField<String>(
                        value: selectedAction,
                        decoration: const InputDecoration(
                          labelText: 'Action',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'check',
                            child: Text('Check Tag'),
                          ),
                          DropdownMenuItem(value: 'in', child: Text('In')),
                          DropdownMenuItem(value: 'out', child: Text('Out')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            selectedAction = value!;
                          });
                        },
                      ),

                      const SizedBox(height: 12),
                      TextField(
                        controller: endpointController,
                        decoration: const InputDecoration(
                          labelText: 'API Endpoint',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: apiKeyController,
                        decoration: const InputDecoration(
                          labelText: 'API Key (optional)',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          isDense: true,
                        ),
                        obscureText: true,
                      ),

                      // Conditional fields for in/out actions
                      if (needsAdditionalFields) ...[
                        const SizedBox(height: 12),
                        TextField(
                          controller: itemIdController,
                          decoration: const InputDecoration(
                            labelText: 'Item ID (required for in/out)',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: quantityController,
                          decoration: const InputDecoration(
                            labelText: 'Quantity (required for in/out)',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            isDense: true,
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    Navigator.pop(context);

                    // Parse quantity if provided
                    int? quantity;
                    if (quantityController.text.isNotEmpty) {
                      quantity = int.tryParse(quantityController.text);
                    }

                    // Call the scan endpoint
                    final result = await TagExportService.scanSingleTag(
                      selectedAction,
                      tag,
                      endpointController.text,
                      apiKeyController.text,
                      itemId: itemIdController.text.isNotEmpty
                          ? itemIdController.text
                          : null,
                      quantity: quantity,
                    );

                    if (context.mounted) {
                      if (result != null && result['success'] == true) {
                        // Success case
                        ToastService.showSuccess(
                          context,
                          'Successfully processed tag: ${result['message'] ?? "Tag processed"}',
                        );

                        // Show details dialog if data is available for check action
                        if (selectedAction == 'check' &&
                            result['data'] != null) {
                          Future.delayed(const Duration(milliseconds: 500), () {
                            _showTagHistoryDialog(context, result['data']);
                          });
                        }
                      } else {
                        // Error case
                        ToastService.showError(
                          context,
                          'Failed to process tag: ${result?['message'] ?? "Unknown error"}',
                        );
                      }
                    }
                  },
                  child: const Text('Process Tag'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Show dialog with tag history details
  void _showTagHistoryDialog(BuildContext context, Map<String, dynamic> data) {
    showDialog(
      context: context,
      builder: (context) {
        final rfidTag = data['rfidTag'] ?? 'Unknown';
        final history = data['history'] as List<dynamic>? ?? [];

        return AlertDialog(
          title: Text('Tag History: $rfidTag'),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: history.isEmpty
                ? const Center(
                    child: Text('No history available for this tag.'),
                  )
                : ListView.builder(
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      final item = history[index];
                      final action = item['action'] ?? 'unknown';
                      final timestamp = item['timestamp'] != null
                          ? DateTime.parse(item['timestamp']).toString()
                          : 'unknown time';
                      final quantity = item['quantity']?.toString() ?? 'N/A';

                      return ListTile(
                        leading: Icon(
                          action == 'in' ? Icons.login : Icons.logout,
                          color: action == 'in' ? Colors.green : Colors.orange,
                        ),
                        title: Text('Action: ${action.toUpperCase()}'),
                        subtitle: Text(
                          'Timestamp: $timestamp\nQuantity: $quantity',
                        ),
                        dense: true,
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}

class TagActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool isDestructive;

  const TagActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: isDestructive ? Colors.red : null),
      title: Text(
        label,
        style: TextStyle(color: isDestructive ? Colors.red : null),
      ),
      onTap: onPressed,
    );
  }
}
