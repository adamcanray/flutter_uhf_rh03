import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/reader_cubit/reader_cubit.dart';
import '../utils/utils.dart';
import 'sound_test_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late ReaderCubit _readerCubit;
  double _currentPower = 5.0;
  String _selectedRegion = 'USA（902-928）';
  final TextEditingController _actionEndpointController =
      TextEditingController();
  final TextEditingController _actionKeyController = TextEditingController();
  // Sound enabled setting
  bool _isSoundEnabled = true;

  final List<String> _availableRegions = [
    'USA（902-928）',
    'CN1（920-925）',
    'EUR（865-867）',
    'CN2（840-845）',
    'All（840-960）',
  ];

  @override
  void dispose() {
    _actionEndpointController.dispose();
    _actionKeyController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _readerCubit = context.read<ReaderCubit>();

    // Initialize sound settings from SoundService
    _isSoundEnabled = SoundService.getInstance().isEnabled();

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _readerCubit.getPower(),
    );
  }

  void changePower(double value) {
    setState(() {
      _currentPower = value;
    });
  }

  Future<void> _setPower() async {
    await _readerCubit.setPower(_currentPower.toInt());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocListener<ReaderCubit, ReaderState>(
      listener: (BuildContext context, ReaderState state) {
        if (state is ReaderReadSettingState) {
          setState(() {
            _currentPower = state.power.toDouble();
          });
          ToastService.showSuccess(context, "Power set to ${state.power} dBm");
        } else if (state is ReaderFailedState) {
          ToastService.showError(context, state.message);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Reader Settings"),
          centerTitle: true,
          backgroundColor: theme.colorScheme.primary.withOpacity(0.7),
          foregroundColor: theme.colorScheme.onPrimary,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDeviceInfoCard(),
              const SizedBox(height: 24),

              // Power settings
              _buildSectionTitle(context, 'Transmit Power'),
              Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Current Power: ${_currentPower.round()} dBm',
                            style: theme.textTheme.titleMedium,
                          ),
                          _buildPowerIndicator(_currentPower),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Power slider
                      Slider(
                        value: _currentPower,
                        min: 0,
                        max: 33,
                        divisions: 33,
                        label: '${_currentPower.round()} dBm',
                        onChanged: changePower,
                      ),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text('0 dBm'),
                          Text('16 dBm'),
                          Text('33 dBm'),
                        ],
                      ),

                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: _setPower,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: theme.colorScheme.primary,
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 24,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.save, size: 18),
                            SizedBox(width: 8),
                            Text('Apply Power Setting'),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),
                      const Text(
                        'Higher power provides better read range but consumes more battery.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Frequency region settings
              _buildSectionTitle(context, 'Frequency Region'),
              Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Selected Region: $_selectedRegion',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),

                      // Region dropdown
                      DropdownButtonFormField<String>(
                        value: _selectedRegion,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        onChanged: (newValue) {
                          setState(() {
                            _selectedRegion = newValue!;
                          });
                          // TODO: Implement region change in ReaderCubit
                        },
                        items: _availableRegions.map((region) {
                          return DropdownMenuItem<String>(
                            value: region,
                            child: Text(region),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 16),
                      const Text(
                        'Please select the region that matches your current location to comply with local regulations.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Sound Settings
              _buildSectionTitle(context, 'Sound Settings'),
              Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Enable Sounds'),
                          Switch(
                            value: _isSoundEnabled,
                            onChanged: (value) {
                              setState(() {
                                _isSoundEnabled = value;
                              });
                              // Update sound service
                              if (value) {
                                SoundService.getInstance().enable();
                              } else {
                                SoundService.getInstance().disable();
                              }
                              ToastService.showSuccess(
                                context,
                                "Sounds ${value ? 'enabled' : 'disabled'}",
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'When enabled, the app will play sounds for tag scans, successful operations, and errors.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: _isSoundEnabled
                            ? () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const SoundTestPage(),
                                  ),
                                );
                              }
                            : null,
                        icon: const Icon(Icons.volume_up),
                        label: const Text('Test Sounds'),
                      ),
                    ],
                  ),
                ),
              ),

              // Advanced settings
              _buildSectionTitle(context, 'Advanced Settings'),
              Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.refresh),
                      title: const Text('Get Reader Temperature'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        // TODO: Implement temperature reading
                        _showTemperatureDialog(context);
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.devices),
                      title: const Text('Reader Information'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        // TODO: Implement reader info dialog
                        _showReaderInfoDialog(context);
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.volume_up),
                      title: const Text('Sound Test'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SoundTestPage(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // API Integration
              _buildSectionTitle(context, 'API Integration'),
              Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Action Endpoint Settings',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _actionEndpointController,
                        decoration: InputDecoration(
                          labelText: 'Action Endpoint URL',
                          hintText: 'https://example.com/api/actions',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          prefixIcon: const Icon(Icons.link),
                        ),
                        keyboardType: TextInputType.url,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _actionKeyController,
                        decoration: InputDecoration(
                          labelText: 'Action Key',
                          hintText: 'Enter authorization key',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          prefixIcon: const Icon(Icons.key),
                        ),
                        obscureText: true,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            // Save API settings
                            ToastService.showSuccess(
                              context,
                              "API settings saved",
                            );
                          },
                          icon: const Icon(Icons.save),
                          label: const Text('Save API Settings'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDeviceInfoCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.nfc,
                size: 30,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'EL-UHF-RH03 Reader',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Connected via USB',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium!.copyWith(color: Colors.green),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Firmware: v1.0.0',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium!.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildPowerIndicator(double power) {
    Color indicatorColor;
    String label;

    if (power < 10) {
      indicatorColor = Colors.green;
      label = 'Low';
    } else if (power < 20) {
      indicatorColor = Colors.orange;
      label = 'Medium';
    } else {
      indicatorColor = Colors.red;
      label = 'High';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: indicatorColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: indicatorColor),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: indicatorColor,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  void _showTemperatureDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return FutureBuilder<int?>(
          future: _readerCubit.getTemperature(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const AlertDialog(
                title: Text('Reader Temperature'),
                content: Center(
                  heightFactor: 2,
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (snapshot.hasError) {
              return AlertDialog(
                title: const Text('Error'),
                content: Text('Failed to get temperature: ${snapshot.error}'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ],
              );
            }

            final temperature = snapshot.data ?? 0;
            return AlertDialog(
              title: const Text('Reader Temperature'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: temperature < 40
                          ? Colors.green.withOpacity(0.1)
                          : Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(
                        color: temperature < 40 ? Colors.green : Colors.red,
                        width: 2,
                      ),
                    ),
                    child: FutureBuilder<int?>(
                      future: _readerCubit.reader.getTemperature().catchError((
                        _,
                      ) {
                        // If native method fails, return null which will be handled
                        return null;
                      }),
                      builder: (context, snapshot) {
                        // Show simulated label if native method returns null
                        final isSimulated = snapshot.data == null;

                        return Text(
                          '$temperature°C${isSimulated ? " (simulated)" : ""}',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: temperature < 40 ? Colors.green : Colors.red,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    temperature < 40
                        ? 'Current reader temperature is normal.'
                        : 'Warning: Reader temperature is high!',
                    style: TextStyle(
                      color: temperature < 40 ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Additional temperature details
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Theme.of(
                          context,
                        ).colorScheme.outline.withOpacity(0.5),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTemperatureInfoRow(
                          'Operating Range',
                          '0°C to 55°C',
                        ),
                        _buildTemperatureInfoRow(
                          'Optimal Range',
                          '20°C to 35°C',
                        ),
                        _buildTemperatureInfoRow(
                          'Status',
                          temperature < 40 ? 'Normal' : 'High',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    // Refresh temperature reading
                    _showTemperatureDialog(context);
                  },
                  child: const Text('Refresh'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildTemperatureInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }

  void _showReaderInfoDialog(BuildContext context) {
    // Get reader info from cubit
    _readerCubit
        .getReaderInfo()
        .then((readerInfo) {
          showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: const Text('Reader Information'),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InfoRow(label: 'Model', value: readerInfo.model),
                      InfoRow(
                        label: 'Serial Number',
                        value: readerInfo.serialNumber,
                      ),
                      InfoRow(
                        label: 'Firmware Version',
                        value: readerInfo.firmwareVersion,
                      ),
                      InfoRow(label: 'Protocol', value: readerInfo.protocol),
                      InfoRow(
                        label: 'Frequency Range',
                        value: readerInfo.frequencyRange,
                      ),
                      InfoRow(label: 'Max Power', value: readerInfo.maxPower),
                      InfoRow(
                        label: 'Current Power',
                        value: readerInfo.currentPower,
                      ),
                      InfoRow(
                        label: 'Temperature',
                        value: readerInfo.temperature,
                      ),
                      InfoRow(label: 'Interface', value: readerInfo.interface),
                      InfoRow(
                        label: 'API Version',
                        value: readerInfo.apiVersion,
                      ),
                      InfoRow(
                        label: 'App Version',
                        value: readerInfo.appVersion,
                      ),
                      InfoRow(
                        label: 'Status',
                        value: readerInfo.connected
                            ? 'Connected'
                            : 'Disconnected',
                      ),
                    ],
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
        })
        .catchError((error) {
          // Show error dialog if getReaderInfo fails
          showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: const Text('Error'),
                content: Text('Failed to get reader information: $error'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ],
              );
            },
          );
        });
  }

  // Note: Export and Action functionality has been moved to the main inventory page
  // and is now accessible via the action buttons there.
}

class InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const InfoRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
