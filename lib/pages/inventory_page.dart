import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

import '../cubits/reader_cubit/reader_cubit.dart';
import '../models/models.dart';
import '../utils/utils.dart';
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
        title: const Text("EL-UHF-RH03 Reader"),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.7),
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        actions: [
          // Export button
          IconButton(
            icon: const Icon(Icons.file_download),
            tooltip: 'Export tags',
            onPressed: tags.isEmpty
                ? null
                : () {
                    _showExportDialog(context, tags);
                  },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Reader settings',
            onPressed: () {
              if (isScanning) {
                ToastService.showWarning(
                  context,
                  "Please stop scanning before accessing settings",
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
                      const TextSpan(text: 'Tags: '),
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
                          isScanning ? 'Scanning for tags...' : 'No tags found',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isScanning
                              ? 'Bring RFID tags closer to the reader'
                              : 'Press the scan button to begin',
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
                      return _buildTagCard(context, tags[index]);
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
                      label: Text(isScanning ? 'Stop Scan' : 'Start Scan'),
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
                    child: const Text('Clear'),
                  ),
                  const SizedBox(width: 8),
                  if (tags.isNotEmpty)
                    FilledButton.icon(
                      onPressed: () => _showActionsDialog(context, tags),
                      icon: const Icon(Icons.more_horiz),
                      label: const Text('Actions'),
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
            isScanning ? 'Scanning' : 'Idle',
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
                    'Tag Actions',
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
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isRead ? 'Read Tag Memory' : 'Write Tag Memory'),
          content: Text(
            'This function is not implemented yet. It would allow you to ${isRead ? 'read from' : 'write to'} the tag with EPC: ${tag.epc}',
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

  void _showLockDialog(BuildContext context, Tag tag) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Lock Tag'),
          content: Text(
            'This function is not implemented yet. It would allow you to lock the tag with EPC: ${tag.epc}',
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

  void _showKillDialog(BuildContext context, Tag tag) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Kill Tag'),
          content: Text(
            'This function is not implemented yet. It would permanently disable the tag with EPC: ${tag.epc}',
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

  // Show dialog for exporting tags
  void _showExportDialog(BuildContext context, List<Tag> tags) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Export Tags'),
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
                title: const Text('Export to CSV'),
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
                title: const Text('Export to Excel'),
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
            const SnackBar(content: Text('Failed to export tags')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error exporting tags: $e')));
      }
    }
  }

  // Show dialog with warehouse action options
  void _showActionsDialog(BuildContext context, List<Tag> tags) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Warehouse Actions'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Select an action for ${tags.length} tags:',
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
                      label: const Text('Warehouse IN'),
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
                      label: const Text('Warehouse OUT'),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.orange,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // New option: Check tag(s) - for single tag only
              if (tags.length == 1)
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context); // Close the dialog
                    _showScanTagDialog(context, tags.first);
                  },
                  icon: const Icon(Icons.search, color: Colors.blue),
                  label: const Text('Check Tag Status'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.blue,
                    minimumSize: const Size(double.infinity, 36),
                  ),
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
          title: Text('Warehouse $action Action'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Send ${tags.length} tags as $action to warehouse system?',
                ),
                const SizedBox(height: 12),
                const Text(
                  'No Action Endpoint Settings found. Please enter the API endpoint and key below:',
                  style: TextStyle(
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
                const Text(
                  'Tip: You can save these settings in the Settings page for future use.',
                  style: TextStyle(fontStyle: FontStyle.italic, fontSize: 12),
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
                          DropdownMenuItem(
                            value: 'in',
                            child: Text('Warehouse In'),
                          ),
                          DropdownMenuItem(
                            value: 'out',
                            child: Text('Warehouse Out'),
                          ),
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
