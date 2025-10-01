import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/reader_cubit/reader_cubit.dart';
import '../cubits/language_cubit/language_cubit.dart';
import '../utils/utils.dart';
import '../utils/localization_helper.dart';
import '../services/settings_storage_service.dart';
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

  // Protocol settings
  int _selectedSession = 0;
  int _inventoryTarget = 0; // 0 = A->B (dynamic), 1 = static
  int _targetFlag = 0; // A or B for static target
  int _inventoryMode = 0; // 0 = power saving, 1 = fast
  bool _inventoryTid = false; // Whether to include TID in inventory

  // Frequency point settings
  int _frequencyPoint = 902750;
  List<String> _frequencyPointOptions = [];

  // RF Link mode
  int _rfLinkMode = 2;
  // _rfLinkModeOptions removed as it's not used

  // Baud rate settings
  int _baudRate = 115200;
  final List<int> _baudRateOptions = [9600, 19200, 38400, 57600, 115200];

  // Version information - these were removed as they're not used
  // String _firmwareVersion = "Unknown";
  // String _hardwareVersion = "Unknown";
  // String _moduleType = "EL-UHF-RH03";

  final List<String> _availableRegions = [
    'USA（902-928）',
    'CN1（920-925）',
    'EUR（865-867）',
    'CN2（840-845）',
    'All（840-960）',
  ];

  // Protocol session options
  final List<String> _sessionOptions = [
    'S0 - No persistence',
    'S1 - Persistence ~0.5s',
    'S2 - Persistence ~2s',
    'S3 - Persistence indefinite',
  ];

  // Inventory mode options - removed as unused
  // final List<String> _inventoryModeOptions = [
  //   'Power Saving - Longer battery life',
  //   'Fast Mode - Better performance',
  // ];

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

    // Load all reader settings
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Load saved action endpoint settings
      try {
        final settingsService = await SettingsStorageService.getInstance();
        final settings = await settingsService.loadDeviceSettings();
        setState(() {
          _actionEndpointController.text = settings['actionEndpoint'] ?? '';
          _actionKeyController.text = settings['actionKey'] ?? '';
          _baudRate = settings['baudRate'] ?? 115200;
          _rfLinkMode = settings['rfLinkMode'] ?? 2;
          _frequencyPoint = settings['frequencyPoint'] ?? 902750;
        });
      } catch (e) {
        debugPrint('Error loading settings: $e');
      }

      // Get power setting
      _readerCubit.getPower();

      // Get frequency region
      try {
        final region = await _readerCubit.reader.getFrequencyRegion();
        if (region != null) {
          _updateRegionFromCode(region.toInt());

          // Load appropriate frequency point options based on region
          _loadFrequencyPointOptions(region.toInt());
        }
      } catch (e) {
        debugPrint('Error loading frequency region: $e');
      }

      // Get session
      try {
        final session = await _readerCubit.reader.getSession();
        if (session != null) {
          setState(() {
            _selectedSession = session.toInt();
          });
        }
      } catch (e) {
        debugPrint('Error loading session: $e');
      }

      // Get target settings
      try {
        final targets = await _readerCubit.reader.getTarget();
        if (targets != null && targets.length >= 2) {
          setState(() {
            _inventoryTarget = targets[0].toInt(); // 0 = dynamic, 1 = static
            _targetFlag = targets[1].toInt(); // Target value (A=0, B=1)
          });
        }
      } catch (e) {
        debugPrint('Error loading target settings: $e');
      }

      // Get inventory TID setting
      try {
        final tidEnabled = await _readerCubit.reader.getInventoryTidModel();
        if (tidEnabled != null) {
          setState(() {
            _inventoryTid = tidEnabled;
          });
        }
      } catch (e) {
        debugPrint('Error loading TID setting: $e');
      }

      // Get RF Link mode
      try {
        // Native method not available, so we use saved setting
        debugPrint('Using saved RF Link mode: $_rfLinkMode');
      } catch (e) {
        debugPrint('Error loading RF Link mode: $e');
      }

      // Get versions
      try {
        final versions = await _readerCubit.reader.getVersions();
        if (versions != null) {
          // We're no longer storing the version info in state variables
          // Just log them for debugging purposes
          debugPrint(
            'Firmware Version: ${versions.firmwareVersion ?? "Unknown"}',
          );
          debugPrint(
            'Hardware Version: ${versions.hardwareVersion ?? "Unknown"}',
          );
        }
      } catch (e) {
        debugPrint('Error loading versions: $e');
      }

      // Get module type
      try {
        final moduleType = await _readerCubit.reader.getModuleType();
        if (moduleType != null) {
          // Just log the module type for debugging purposes
          debugPrint('Module Type: $moduleType');
        }
      } catch (e) {
        debugPrint('Error loading module type: $e');
      }
    });
  }

  void changePower(double value) {
    setState(() {
      _currentPower = value;
    });
  }

  Future<void> _setPower() async {
    await _readerCubit.setPower(_currentPower.toInt());
  }

  // Convert region code from reader to human-readable string
  void _updateRegionFromCode(int regionCode) {
    String region;
    switch (regionCode) {
      case 1:
        region = 'CN1（920-925）';
        break;
      case 8:
        region = 'EUR（865-867）';
        break;
      case 2:
        region = 'USA（902-928）';
        break;
      case 10:
        region = 'CN2（840-845）';
        break;
      case 255:
        region = 'All（840-960）';
        break;
      default:
        region = 'USA（902-928）';
    }

    setState(() {
      _selectedRegion = region;
    });
  }

  // Load frequency point options based on selected region
  void _loadFrequencyPointOptions(int regionCode) {
    List<String> options = [];

    switch (regionCode) {
      case 1: // CN1 (920-925)
        for (int i = 920250; i <= 924750; i += 250) {
          options.add('$i kHz');
        }
        break;
      case 2: // USA (902-928)
        for (int i = 902250; i <= 927750; i += 250) {
          options.add('$i kHz');
        }
        break;
      case 8: // EUR (865-867)
        for (int i = 865100; i <= 867900; i += 200) {
          options.add('$i kHz');
        }
        break;
      case 10: // CN2 (840-845)
        for (int i = 840250; i <= 844750; i += 250) {
          options.add('$i kHz');
        }
        break;
      case 255: // All (840-960)
      default:
        for (int i = 902250; i <= 927750; i += 250) {
          options.add('$i kHz');
        }
        break;
    }

    setState(() {
      _frequencyPointOptions = options;

      // Set a default frequency point for this region if one isn't already set
      if (!options.contains('$_frequencyPoint kHz')) {
        _frequencyPoint = int.parse(options[0].split(' ')[0]);
      }
    });
  }

  // Convert human-readable region to code for reader
  int _getRegionCode(String region) {
    switch (region) {
      case 'CN1（920-925）':
        return 1;
      case 'EUR（865-867）':
        return 8;
      case 'USA（902-928）':
        return 2;
      case 'CN2（840-845）':
        return 10;
      case 'All（840-960）':
        return 255;
      default:
        return 2; // Default to USA
    }
  }

  // Set frequency point was here (removed as it's not referenced)

  // Set RF Link mode was here (removed as it's not referenced)

  // Set baud rate was here (removed as it's not referenced)

  // Save region setting to reader was here (removed as it's not referenced)

  // Save session setting to reader was here (removed as it's not referenced)

  // Save inventory mode setting to reader was here (removed as it's not referenced)

  // Save target settings to reader was here (removed as it's not referenced)

  // Toggle TID inclusion in inventory was here (removed as it's not referenced)

  // Save API endpoint settings to storage
  Future<void> _saveApiSettings() async {
    try {
      final endpoint = _actionEndpointController.text.trim();
      final key = _actionKeyController.text.trim();

      // Validate endpoint if it's not empty
      if (endpoint.isNotEmpty && !Uri.parse(endpoint).isAbsolute) {
        ToastService.showError(context, context.translate('enterValidUrl'));
        return;
      }

      // Save to storage
      final settingsService = await SettingsStorageService.getInstance();
      final settings = await settingsService.loadDeviceSettings();

      // Update with new values
      settings['actionEndpoint'] = endpoint;
      settings['actionKey'] = key;

      // Save updated settings
      await settingsService.saveDeviceSettings(settings);

      ToastService.showSuccess(context, context.translate('apiSettingsSaved'));
    } catch (e) {
      debugPrint('Error saving API settings: $e');
      ToastService.showError(
        context,
        context.translate('failedToSaveApiSettings'),
      );
    }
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
          ToastService.showSuccess(
            context,
            context.translate(
              'powerSetTo',
              args: {'power': state.power.toString()},
            ),
          );
        } else if (state is ReaderFailedState) {
          ToastService.showError(context, state.message);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.translate('settingsTitle')),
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

              // DEVICE SETTINGS SECTION
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.settings_input_antenna,
                      color: theme.colorScheme.primary,
                    ),
                    SizedBox(width: 8),
                    Text(
                      context.translate('readerSettings').toUpperCase(),
                      style: theme.textTheme.titleMedium!.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Power settings
              _buildSectionTitle(context, context.translate('transmitPower')),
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

                      // Power dropdown
                      DropdownButtonFormField<int>(
                        value: _currentPower.round(),
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          labelText: 'Select Power Level',
                          hintText: 'Select power level in dBm',
                        ),
                        onChanged: (newValue) {
                          setState(() {
                            _currentPower = newValue!.toDouble();
                          });
                        },
                        items: List.generate(29, (index) => index + 5).map((
                          power,
                        ) {
                          return DropdownMenuItem<int>(
                            value: power,
                            child: Text(
                              context.translate(
                                'powerSetting',
                                args: {'power': power.toString()},
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Recommended power range: 5-33 dBm',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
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
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.save, size: 18),
                            const SizedBox(width: 8),
                            Text(context.translate('applyPowerSetting')),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),
                      Text(
                        context.translate('powerInfo'),
                        style: const TextStyle(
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
              _buildSectionTitle(context, context.translate('frequencyRegion')),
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
                          labelText: 'Select Region',
                        ),
                        onChanged: (newValue) {
                          setState(() {
                            _selectedRegion = newValue!;
                          });

                          // Update frequency region on device
                          final regionCode = _getRegionCode(_selectedRegion);
                          _readerCubit.reader
                              .setFrequencyRegion(regionCode)
                              .then((success) {
                                if (success) {
                                  // Update frequency point options for this region
                                  _loadFrequencyPointOptions(regionCode);
                                  ToastService.showSuccess(
                                    context,
                                    "Region set to $_selectedRegion",
                                  );
                                } else {
                                  ToastService.showError(
                                    context,
                                    "Failed to set region",
                                  );
                                }
                              })
                              .catchError((e) {
                                ToastService.showError(
                                  context,
                                  context.translate('error') +
                                      ": " +
                                      e.toString(),
                                );
                              });
                        },
                        items: _availableRegions.map((region) {
                          return DropdownMenuItem<String>(
                            value: region,
                            child: Text(region),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 16),
                      Text(
                        context.translate('regionInfo'),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Frequency Point Settings
              _buildSectionTitle(context, context.translate('frequencyPoint')),
              Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current Point: $_frequencyPoint kHz',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),

                      if (_frequencyPointOptions.isNotEmpty)
                        DropdownButtonFormField<String>(
                          value: '$_frequencyPoint kHz',
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            labelText: 'Select Frequency Point',
                          ),
                          onChanged: (newValue) {
                            // Save frequency point setting
                            final pointValue = int.parse(
                              newValue!.split(' ')[0],
                            );

                            // Use ReaderCubit to set and save
                            SettingsStorageService.getInstance().then((
                              service,
                            ) {
                              service.loadDeviceSettings().then((settings) {
                                settings['frequencyPoint'] = pointValue;
                                service.saveDeviceSettings(settings);

                                setState(() {
                                  _frequencyPoint = pointValue;
                                });

                                ToastService.showSuccess(
                                  context,
                                  context.translate(
                                    'frequencyPointSet',
                                    args: {'value': '$pointValue kHz'},
                                  ),
                                );
                              });
                            });
                          },
                          items: _frequencyPointOptions.map((point) {
                            return DropdownMenuItem<String>(
                              value: point,
                              child: Text(point),
                            );
                          }).toList(),
                        )
                      else
                        Text(context.translate('noFrequencyPoints')),

                      const SizedBox(height: 16),
                      Text(
                        context.translate('frequencyPointInfo'),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // RF Link Settings
              _buildSectionTitle(context, context.translate('rfLinkMode')),
              Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current RF Link Mode: $_rfLinkMode',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),

                      DropdownButtonFormField<int>(
                        value: _rfLinkMode,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          labelText: 'Select RF Link Mode',
                        ),
                        onChanged: (newValue) {
                          // Save RF Link mode
                          SettingsStorageService.getInstance().then((service) {
                            service.loadDeviceSettings().then((settings) {
                              settings['rfLinkMode'] = newValue!;
                              service.saveDeviceSettings(settings);

                              setState(() {
                                _rfLinkMode = newValue;
                              });

                              ToastService.showSuccess(
                                context,
                                "RF Link mode set to Mode $newValue",
                              );
                            });
                          });
                        },
                        items: [0, 1, 2, 3].map((mode) {
                          return DropdownMenuItem<int>(
                            value: mode,
                            child: Text(
                              context.translate(
                                'sessionMode',
                                args: {'mode': mode.toString()},
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 16),
                      Text(
                        context.translate('rfLinkInfo'),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Baud Rate Settings
              _buildSectionTitle(context, context.translate('baudRateTitle')),
              Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current Baud Rate: $_baudRate',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),

                      DropdownButtonFormField<int>(
                        value: _baudRate,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          labelText: 'Select Baud Rate',
                        ),
                        onChanged: (newValue) {
                          // Save Baud Rate
                          SettingsStorageService.getInstance().then((service) {
                            service.loadDeviceSettings().then((settings) {
                              settings['baudRate'] = newValue!;
                              service.saveDeviceSettings(settings);

                              setState(() {
                                _baudRate = newValue;
                              });

                              ToastService.showSuccess(
                                context,
                                context.translate(
                                  'baudRateSet',
                                  args: {'value': '$newValue bps'},
                                ),
                              );
                            });
                          });
                        },
                        items: _baudRateOptions.map((rate) {
                          return DropdownMenuItem<int>(
                            value: rate,
                            child: Text(
                              context.translate(
                                'baudRate',
                                args: {'rate': rate.toString()},
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 16),
                      Text(
                        context.translate('baudRateInfo'),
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

              // Protocol settings
              _buildSectionTitle(
                context,
                context.translate('protocolSettings'),
              ),
              Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Session selection
                      Text(
                        context.translate('session'),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        context.translate('sessionDescription'),
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<int>(
                        value: _selectedSession,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _selectedSession = value;
                            });
                            // Call session change method
                            _readerCubit.setSession(value);
                          }
                        },
                        items: [
                          DropdownMenuItem<int>(
                            value: 0,
                            child: Text(_sessionOptions[0]),
                          ),
                          DropdownMenuItem<int>(
                            value: 1,
                            child: Text(_sessionOptions[1]),
                          ),
                          DropdownMenuItem<int>(
                            value: 2,
                            child: Text(_sessionOptions[2]),
                          ),
                          DropdownMenuItem<int>(
                            value: 3,
                            child: Text(_sessionOptions[3]),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Target selection
                      Text(
                        context.translate('inventoryTarget'),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        context.translate('inventoryTargetDescription'),
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),

                      // Target type (dynamic or static)
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<int>(
                              title: Text(context.translate('dynamicAToB')),
                              value: 0,
                              groupValue: _inventoryTarget,
                              onChanged: (value) {
                                setState(() {
                                  _inventoryTarget = value ?? 0;
                                  _targetFlag = 0; // Default to A→B
                                });
                                _readerCubit.setDynamicTarget(_targetFlag);
                              },
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<int>(
                              title: Text(context.translate('staticTarget')),
                              value: 1,
                              groupValue: _inventoryTarget,
                              onChanged: (value) {
                                setState(() {
                                  _inventoryTarget = value ?? 1;
                                });
                                _readerCubit.setStaticTarget(_targetFlag);
                              },
                            ),
                          ),
                        ],
                      ),

                      // Show different controls based on target type
                      if (_inventoryTarget == 0) // Dynamic target (A→B or B→A)
                        Row(
                          children: [
                            Expanded(
                              child: RadioListTile<int>(
                                title: Text(context.translate('targetAtoB')),
                                value: 0,
                                groupValue: _targetFlag,
                                onChanged: (value) {
                                  setState(() {
                                    _targetFlag = value ?? 0;
                                  });
                                  _readerCubit.setDynamicTarget(_targetFlag);
                                },
                              ),
                            ),
                            Expanded(
                              child: RadioListTile<int>(
                                title: Text(context.translate('targetBtoA')),
                                value: 1,
                                groupValue: _targetFlag,
                                onChanged: (value) {
                                  setState(() {
                                    _targetFlag = value ?? 1;
                                  });
                                  _readerCubit.setDynamicTarget(_targetFlag);
                                },
                              ),
                            ),
                          ],
                        )
                      else // Static target (A or B)
                        Row(
                          children: [
                            Expanded(
                              child: RadioListTile<int>(
                                title: Text(context.translate('targetA')),
                                value: 0,
                                groupValue: _targetFlag,
                                onChanged: (value) {
                                  setState(() {
                                    _targetFlag = value ?? 0;
                                  });
                                  _readerCubit.setStaticTarget(_targetFlag);
                                },
                              ),
                            ),
                            Expanded(
                              child: RadioListTile<int>(
                                title: Text(context.translate('targetB')),
                                value: 1,
                                groupValue: _targetFlag,
                                onChanged: (value) {
                                  setState(() {
                                    _targetFlag = value ?? 1;
                                  });
                                  _readerCubit.setStaticTarget(_targetFlag);
                                },
                              ),
                            ),
                          ],
                        ),

                      const SizedBox(height: 24),

                      // Inventory mode
                      Text(
                        context.translate('inventoryMode'),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        context.translate('inventoryModeDescription'),
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<int>(
                              title: Text(context.translate('powerSaving')),
                              value: 0,
                              groupValue: _inventoryMode,
                              onChanged: (value) {
                                setState(() {
                                  _inventoryMode = value ?? 0;
                                });
                                _readerCubit.setInventoryMode(_inventoryMode);
                              },
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<int>(
                              title: Text(context.translate('fast')),
                              value: 1,
                              groupValue: _inventoryMode,
                              onChanged: (value) {
                                setState(() {
                                  _inventoryMode = value ?? 1;
                                });
                                _readerCubit.setInventoryMode(_inventoryMode);
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // TID inventory
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.translate('includeTidInventory'),
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              SizedBox(
                                width: MediaQuery.of(context).size.width * 0.6,
                                child: Text(
                                  context.translate('tidInventoryDescription'),
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                          Switch(
                            value: _inventoryTid,
                            onChanged: (value) {
                              setState(() {
                                _inventoryTid = value;
                              });
                              _readerCubit.setInventoryTid(value);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // APP SETTINGS SECTION
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.app_settings_alt,
                      color: theme.colorScheme.primary,
                    ),
                    SizedBox(width: 8),
                    Text(
                      context.translate('appSettings'),
                      style: theme.textTheme.titleMedium!.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Sound Settings
              _buildSectionTitle(context, context.translate('soundSettings')),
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
                          Text(context.translate('enableSounds')),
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
                                context.translate(
                                  value ? 'soundsEnabled' : 'soundsDisabled',
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        context.translate('soundsDescription'),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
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
                        icon: const Icon(Icons.music_note),
                        label: Text(context.translate('testSounds')),
                      ),
                      // Remove duplicate button
                    ],
                  ),
                ),
              ),

              // Language Settings
              _buildSectionTitle(
                context,
                context.translate('languageSettings'),
              ),
              Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.translate('selectLanguage'),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      BlocBuilder<LanguageCubit, LanguageState>(
                        builder: (context, state) {
                          return Column(
                            children: [
                              RadioListTile<String>(
                                title: Text(context.translate('indonesian')),
                                value: 'id',
                                groupValue: state.locale.languageCode,
                                onChanged: (value) {
                                  if (value != null) {
                                    context.read<LanguageCubit>().setLanguage(
                                      value,
                                    );
                                    ToastService.showSuccess(
                                      context,
                                      'Bahasa diubah ke Indonesia',
                                    );
                                  }
                                },
                              ),
                              RadioListTile<String>(
                                title: Text(context.translate('english')),
                                value: 'en',
                                groupValue: state.locale.languageCode,
                                onChanged: (value) {
                                  if (value != null) {
                                    context.read<LanguageCubit>().setLanguage(
                                      value,
                                    );
                                    ToastService.showSuccess(
                                      context,
                                      context.translate(
                                        'languageChanged',
                                        args: {
                                          'language': context.translate(
                                            'english',
                                          ),
                                        },
                                      ),
                                    );
                                  }
                                },
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // Advanced settings
              _buildSectionTitle(
                context,
                context.translate('advancedSettings'),
              ),
              Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.refresh),
                      title: Text(context.translate('getReaderTemperature')),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        _showTemperatureDialog(context);
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.devices),
                      title: Text(context.translate('readerInformation')),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        // TODO: Implement reader info dialog
                        _showReaderInfoDialog(context);
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.volume_up),
                      title: Text(context.translate('soundTest')),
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
              _buildSectionTitle(context, context.translate('apiIntegration')),
              Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.translate('actionEndpointSettings'),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _actionEndpointController,
                        decoration: InputDecoration(
                          labelText: context.translate('actionEndpointUrl'),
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
                          labelText: context.translate('actionKey'),
                          hintText: context.translate('enterAuthKey'),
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
                          onPressed: _saveApiSettings,
                          icon: const Icon(Icons.save),
                          label: Text(context.translate('saveApiSettings')),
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
                    context.translate('deviceName'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.translate('connectedViaUsb'),
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium!.copyWith(color: Colors.green),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.translate('firmware'),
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
              return AlertDialog(
                title: Text(context.translate('readerTemperature')),
                content: const Center(
                  heightFactor: 2,
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (snapshot.hasError) {
              return AlertDialog(
                title: Text(context.translate('error')),
                content: Text(
                  context.translate(
                    'failedGetTemperature',
                    args: {'error': snapshot.error.toString()},
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(context.translate('close')),
                  ),
                ],
              );
            }

            final temperature = snapshot.data ?? 0;
            return AlertDialog(
              title: Text(context.translate('readerTemperature')),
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
                  child: Text(context.translate('refresh')),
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
                title: Text(context.translate('readerInformation')),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InfoRow(
                        label: context.translate('model'),
                        value: readerInfo.model,
                      ),
                      InfoRow(
                        label: context.translate('serialNumber'),
                        value: readerInfo.serialNumber,
                      ),
                      InfoRow(
                        label: context.translate('firmwareVersion'),
                        value: readerInfo.firmwareVersion,
                      ),
                      InfoRow(
                        label: context.translate('protocol'),
                        value: readerInfo.protocol,
                      ),
                      InfoRow(
                        label: context.translate('frequencyRange'),
                        value: readerInfo.frequencyRange,
                      ),
                      InfoRow(
                        label: context.translate('maxPower'),
                        value: readerInfo.maxPower,
                      ),
                      InfoRow(
                        label: context.translate('currentPower'),
                        value: readerInfo.currentPower,
                      ),
                      InfoRow(
                        label: context.translate('temperature'),
                        value: readerInfo.temperature,
                      ),
                      InfoRow(
                        label: context.translate('interface'),
                        value: readerInfo.interface,
                      ),
                      InfoRow(
                        label: context.translate('apiVersion'),
                        value: readerInfo.apiVersion,
                      ),
                      InfoRow(
                        label: context.translate('appVersion'),
                        value: readerInfo.appVersion,
                      ),
                      InfoRow(
                        label: context.translate('status'),
                        value: readerInfo.connected
                            ? context.translate('connected')
                            : context.translate('disconnected'),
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
                title: Text(context.translate('error')),
                content: Text(
                  context.translate(
                    'failedGetReaderInfo',
                    args: {'error': error.toString()},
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
