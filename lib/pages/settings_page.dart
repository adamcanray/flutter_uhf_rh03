import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/reader_cubit/reader_cubit.dart';
import '../services/settings_storage_service.dart';
import '../utils/utils.dart';
import '../utils/toast_service.dart';
import 'sound_test_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late ReaderCubit _readerCubit;
  double _currentPower = 5.0;
  String _selectedRegion = 'USA (902-928 MHz)';
  final TextEditingController _actionEndpointController =
      TextEditingController();
  final TextEditingController _actionKeyController = TextEditingController();
  // Sound enabled setting
  bool _isSoundEnabled = true;
  // Additional reader configuration fields
  int _selectedFreqRegion = 1; // Default to USA
  bool _isMoreTagsEnabled = false;
  bool _isReaderConnected = false;

  // New configuration state variables
  int _currentBaudRate = 115200; // Default baud rate
  int _currentEpcTidUserMode = 0; // Default EPC/TID/User mode (0 = EPC only)

  // Update to match exactly with strings.xml
  final Map<int, String> _frequencyRegionMap = {
    0: 'USA (902-928 MHz)',
    1: 'CN1 (920-925 MHz)',
    2: 'EUR (865-867 MHz)',
    3: 'CN2 (840-845 MHz)',
    4: 'All (840-960 MHz)',
  };

  @override
  void initState() {
    super.initState();
    _readerCubit = context.read<ReaderCubit>();

    // Initialize with saved values
    _loadSettings();
    _loadApiSettings();
  }

  @override
  void dispose() {
    _actionEndpointController.dispose();
    _actionKeyController.dispose();
    super.dispose();
  }

  void _loadSettings() async {
    // First get saved settings
    try {
      final storageService = await SettingsStorageService.getInstance();
      final deviceSettings = await storageService.loadDeviceSettings();

      // Load UI settings to get sound enabled
      final uiSettings = await storageService.loadUiSettings();

      setState(() {
        _currentPower = deviceSettings['power'].toDouble();
        _selectedFreqRegion = deviceSettings['frequencyRegion'];
        _isMoreTagsEnabled = deviceSettings['isMoreTagsEnabled'];
        _currentEpcTidUserMode = deviceSettings['epcTidUserMode'];
        _currentBaudRate = deviceSettings['baudRate'];
        _isSoundEnabled = uiSettings['isSoundEnabled'] ?? true;

        // Update UI for frequency region
        if (_frequencyRegionMap.containsKey(_selectedFreqRegion)) {
          _selectedRegion = _frequencyRegionMap[_selectedFreqRegion]!;
        }
      });
    } catch (e) {
      debugPrint('Error loading settings: $e');
    }
  }

  // Set the frequency region
  Future<void> _setFrequencyRegion(int region) async {
    final result = await _readerCubit.setFrequencyRegion(region);

    if (result) {
      setState(() {
        _selectedFreqRegion = region;

        // Update UI with region name
        if (_frequencyRegionMap.containsKey(region)) {
          _selectedRegion = _frequencyRegionMap[region]!;
        }
      });
    }
  }

  // Set the baud rate
  Future<void> _setBaudRate(int rate) async {
    final result = await _readerCubit.setBaudRate(rate);

    if (result) {
      setState(() {
        _currentBaudRate = rate;
      });
    }
  }

  // Set the EPC/TID/User mode
  Future<void> _setEpcTidUserMode(int mode) async {
    final result = await _readerCubit.setEpcTidUserMode(mode);

    if (result) {
      setState(() {
        _currentEpcTidUserMode = mode;
      });
    }
  }

  // Set the more tags flag
  void _setMoreTags(bool isMoreTag) {
    _readerCubit.setIsMoreTag(isMoreTag);
    setState(() {
      _isMoreTagsEnabled = isMoreTag;
    });
  }

  // Update the power slider value
  void _updatePowerSlider(double value) {
    setState(() {
      _currentPower = value;
    });
  }

  // Apply the power setting to the device
  Future<void> _applyPower() async {
    await _readerCubit.setPower(_currentPower.toInt());
  }

  // Load API settings from storage
  Future<void> _loadApiSettings() async {
    try {
      final storageService = await SettingsStorageService.getInstance();
      final apiSettings = await storageService.loadApiSettings();

      setState(() {
        _actionEndpointController.text = apiSettings['actionEndpoint'] ?? '';
        _actionKeyController.text = apiSettings['actionKey'] ?? '';
      });
    } catch (e) {
      debugPrint('Error loading API settings: $e');
    }
  }

  // Save API settings to storage
  Future<void> _saveApiSettings() async {
    try {
      final storageService = await SettingsStorageService.getInstance();

      // Validate inputs
      if (_actionEndpointController.text.isEmpty ||
          _actionKeyController.text.isEmpty) {
        ToastService.showError(
          context,
          'Please fill in all API settings fields',
        );
        return;
      }

      final success = await storageService.saveApiSettings(
        actionEndpoint: _actionEndpointController.text,
        actionKey: _actionKeyController.text,
      );

      if (success) {
        ToastService.showSuccess(context, 'API settings saved');
      } else {
        ToastService.showError(context, 'Failed to save API settings');
      }
    } catch (e) {
      debugPrint('Error saving API settings: $e');
      ToastService.showError(context, 'Failed to save API settings');
    }
  }

  // Toggle sound setting
  Future<void> _toggleSound(bool value) async {
    try {
      final storageService = await SettingsStorageService.getInstance();
      // Get current settings first
      final uiSettings = await storageService.loadUiSettings();

      // Update sound setting while preserving other settings
      await storageService.saveUiSettings(
        isSoundEnabled: value,
        isVibrationEnabled: uiSettings['isVibrationEnabled'] ?? true,
        isDarkMode: uiSettings['isDarkMode'] ?? false,
      );

      setState(() {
        _isSoundEnabled = value;
      });

      ToastService.showSuccess(
        context,
        value ? 'Sound enabled' : 'Sound disabled',
      );
    } catch (e) {
      debugPrint('Error toggling sound: $e');
      ToastService.showError(context, 'Failed to update sound setting');
    }
  }

  // UI helper - build a power indicator widget
  Widget _buildPowerIndicator(double power) {
    String powerLevel;
    Color color;

    if (power < 10) {
      powerLevel = "Low";
      color = Colors.green;
    } else if (power < 20) {
      powerLevel = "Medium";
      color = Colors.orange;
    } else {
      powerLevel = "High";
      color = Colors.red;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color),
      ),
      child: Text(
        powerLevel,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocListener<ReaderCubit, ReaderState>(
        listener: (context, state) {
          if (state is ReaderReadyState) {
            setState(() {
              _isReaderConnected = true;
            });
          } else if (state is ReaderDisconnectedState) {
            setState(() {
              _isReaderConnected = false;
            });
          } else if (state is ReaderLoadedSettingsState) {
            setState(() {
              _currentPower = state.power.toDouble();
              _selectedFreqRegion = state.frequencyRegion;
              _currentEpcTidUserMode = state.epcTidUserMode;
              _isMoreTagsEnabled = state.isMoreTag;
              _currentBaudRate = state.baudRate;

              // Update UI for frequency region
              if (_frequencyRegionMap.containsKey(_selectedFreqRegion)) {
                _selectedRegion = _frequencyRegionMap[_selectedFreqRegion]!;
              }
            });
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Power settings section
              const Text(
                'RF Power',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Current Power: ${_currentPower.round()} dBm',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          _buildPowerIndicator(_currentPower),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Slider(
                        min: 5,
                        max: 30,
                        divisions: 25,
                        value: _currentPower,
                        onChanged: _updatePowerSlider,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [const Text('5 dBm'), const Text('30 dBm')],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isReaderConnected ? _applyPower : null,
                          child: const Text('Apply Power Setting'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Frequency region settings
              const Text(
                'Frequency Region',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownButtonFormField<int>(
                        decoration: const InputDecoration(
                          labelText: 'Select Region',
                          border: OutlineInputBorder(),
                        ),
                        value: _selectedFreqRegion,
                        items: _frequencyRegionMap.entries.map((entry) {
                          return DropdownMenuItem<int>(
                            value: entry.key,
                            child: Text(entry.value),
                          );
                        }).toList(),
                        onChanged: _isReaderConnected
                            ? (value) {
                                if (value != null) {
                                  _setFrequencyRegion(value);
                                }
                              }
                            : null,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Current: $_selectedRegion',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // EPC/TID/User Mode settings
              const Text(
                'EPC/TID/User Mode',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownButtonFormField<int>(
                        decoration: const InputDecoration(
                          labelText: 'Select Mode',
                          border: OutlineInputBorder(),
                        ),
                        value: _currentEpcTidUserMode,
                        items: const [
                          DropdownMenuItem<int>(
                            value: 0,
                            child: Text('EPC only'),
                          ),
                          DropdownMenuItem<int>(
                            value: 1,
                            child: Text('EPC + TID'),
                          ),
                          DropdownMenuItem<int>(
                            value: 2,
                            child: Text('EPC + TID + User'),
                          ),
                        ],
                        onChanged: _isReaderConnected
                            ? (value) {
                                if (value != null) {
                                  _setEpcTidUserMode(value);
                                }
                              }
                            : null,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Baud Rate settings
              const Text(
                'Baud Rate',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownButtonFormField<int>(
                        decoration: const InputDecoration(
                          labelText: 'Select Baud Rate',
                          border: OutlineInputBorder(),
                        ),
                        value: _currentBaudRate,
                        items: const [
                          DropdownMenuItem<int>(
                            value: 9600,
                            child: Text('9600'),
                          ),
                          DropdownMenuItem<int>(
                            value: 19200,
                            child: Text('19200'),
                          ),
                          DropdownMenuItem<int>(
                            value: 38400,
                            child: Text('38400'),
                          ),
                          DropdownMenuItem<int>(
                            value: 57600,
                            child: Text('57600'),
                          ),
                          DropdownMenuItem<int>(
                            value: 115200,
                            child: Text('115200'),
                          ),
                        ],
                        onChanged: _isReaderConnected
                            ? (value) {
                                if (value != null) {
                                  _setBaudRate(value);
                                }
                              }
                            : null,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // More Tag Optimization setting
              const Text(
                'Performance Settings',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SwitchListTile(
                        title: const Text('Optimize for Large Tag Counts'),
                        subtitle: const Text(
                          'Enable when scanning 1000+ tags. May affect performance with smaller tag counts.',
                        ),
                        value: _isMoreTagsEnabled,
                        onChanged: _isReaderConnected
                            ? (value) {
                                _setMoreTags(value);
                              }
                            : null,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Sound settings
              const Text(
                'Application Settings',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SwitchListTile(
                        title: const Text('Sound Effects'),
                        subtitle: const Text(
                          'Play sound when new tag is detected',
                        ),
                        value: _isSoundEnabled,
                        onChanged: (value) {
                          _toggleSound(value);
                        },
                      ),
                      const Divider(),
                      ListTile(
                        title: const Text('Test Sound'),
                        subtitle: const Text('Test the sound settings'),
                        trailing: const Icon(Icons.volume_up),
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
              ),

              const SizedBox(height: 24),

              // API Configuration settings
              const Text(
                'API Configuration',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: _actionEndpointController,
                        decoration: const InputDecoration(
                          labelText: 'Action Endpoint URL',
                          hintText: 'https://example.com/api/action',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _actionKeyController,
                        decoration: const InputDecoration(
                          labelText: 'API Key',
                          hintText: 'Enter your API key',
                          border: OutlineInputBorder(),
                        ),
                        obscureText: true,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _saveApiSettings,
                          child: const Text('Save API Settings'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Connection status indicator
              Card(
                elevation: 2,
                color: _isReaderConnected ? Colors.green[50] : Colors.red[50],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Icon(
                        _isReaderConnected ? Icons.check_circle : Icons.error,
                        color: _isReaderConnected ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isReaderConnected
                                  ? 'Reader Connected'
                                  : 'Reader Disconnected',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              _isReaderConnected
                                  ? 'You can change settings'
                                  : 'Connect the reader to change settings',
                              style: TextStyle(
                                color: Colors.grey[700],
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!_isReaderConnected)
                        ElevatedButton(
                          onPressed: () {
                            context.read<ReaderCubit>().connectReader();
                          },
                          child: const Text('Connect'),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
