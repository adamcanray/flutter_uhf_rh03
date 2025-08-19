import 'package:just_audio/just_audio.dart';

class SoundService {
  static SoundService? _instance;
  final Map<String, AudioPlayer> _players = {};
  bool _isInitialized = false;
  bool _enabled = true; // Sound enabled by default

  // Private constructor
  SoundService._() {
    _init();
  }

  // Singleton factory
  static SoundService getInstance() {
    _instance ??= SoundService._();
    return _instance!;
  }

  // Enable sounds
  void enable() {
    _enabled = true;
  }

  // Disable sounds
  void disable() {
    _enabled = false;
  }

  // Check if sounds are enabled
  bool isEnabled() {
    return _enabled;
  }

  // Initialize the audio players
  Future<void> _init() async {
    await _loadSounds();
    _isInitialized = true;
  }

  // Load all required sounds
  Future<void> _loadSounds() async {
    try {
      await _loadSound('beep', 'assets/sounds/beep.mp3');
      await _loadSound('success', 'assets/sounds/success.mp3');
      await _loadSound('error', 'assets/sounds/error.mp3');
    } catch (e) {
      print('Error loading sounds: $e');
    }
  }

  // Load a single sound file
  Future<void> _loadSound(String name, String path) async {
    try {
      final player = AudioPlayer();
      await player.setAsset(path);
      _players[name] = player;
    } catch (e) {
      print('Error loading sound $path: $e');
    }
  }

  // Play a sound by name
  Future<void> playSound(String soundName) async {
    // Skip if sounds are disabled
    if (!_enabled) {
      return;
    }

    if (!_isInitialized) {
      await _init();
    }

    final player = _players[soundName];
    if (player != null) {
      print('Playing sound: $soundName');
      try {
        await player.seek(Duration.zero);
        await player.play();
      } catch (e) {
        print('Error playing sound $soundName: $e');
      }
    } else {
      print('Sound not found: $soundName');
    }
  }

  // Play a beep sound (for tag scan)
  Future<void> playBeep() async {
    await playSound('beep');
  }

  // Play a success sound
  Future<void> playSuccess() async {
    await playSound('success');
  }

  // Play an error sound
  Future<void> playError() async {
    await playSound('error');
  }

  // Dispose resources
  void dispose() {
    for (final player in _players.values) {
      player.dispose();
    }
  }
}
