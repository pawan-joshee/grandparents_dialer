import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:grandparents_dialer/models/settings.dart';

/// Service for managing app settings
/// Provides a centralized way to manage user preferences with memory optimization
class SettingsService extends ChangeNotifier {
  static const String _settingsBoxName = 'settings';
  static const String _settingsKey = 'user_settings';
  
  Box<Settings>? _settingsBox;
  Settings? _currentSettings;
  
  // Callback for language changes
  Function(String)? _onLanguageChanged;
  
  /// Initialize the settings service
  Future<void> initialize() async {
    // Always set default settings first as fallback
    _currentSettings = Settings.defaultSettings();
    
    try {
      // Register adapter if not already registered
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(SettingsAdapter());
      }
      
      // Try to open settings box with multiple fallback strategies
      await _initializeSettingsBox();
      
    } catch (e) {
      // Final fallback - use in-memory settings only
      if (kDebugMode) {
        print('Settings service initialization failed, using in-memory defaults: $e');
      }
      _currentSettings = Settings.defaultSettings();
    }
  }
  
  /// Helper method to initialize the settings box with multiple fallback strategies
  Future<void> _initializeSettingsBox() async {
    // Strategy 1: Try to open the existing box
    try {
      _settingsBox = await Hive.openBox<Settings>(_settingsBoxName);
      
      // Try to read existing settings
      try {
        final existingSettings = _settingsBox!.get(_settingsKey);
        if (existingSettings != null) {
          _currentSettings = existingSettings;
          if (kDebugMode) {
            print('Successfully loaded existing settings');
          }
          return;
        }
      } catch (typeError) {
        if (kDebugMode) {
          print('Type error reading settings, clearing box: $typeError');
        }
        await _settingsBox!.clear();
      }
      
      // Save default settings if box is empty or was cleared
      _currentSettings = Settings.defaultSettings();
      await _saveSettings(_currentSettings!);
      return;
      
    } catch (e) {
      if (kDebugMode) {
        print('Failed to open settings box: $e');
      }
    }
    
    // Strategy 2: Delete corrupted box and recreate
    try {
      if (kDebugMode) {
        print('Attempting to delete and recreate settings box');
      }
      
      // Close any existing box first
      try {
        await _settingsBox?.close();
      } catch (_) {}
      
      // Use a different box name to avoid conflicts
      final String newBoxName = '${_settingsBoxName}_v2';
      
      // Try to delete both old and new box names
      try {
        await Hive.deleteBoxFromDisk(_settingsBoxName);
      } catch (_) {
        // Ignore deletion errors for old box
      }
      
      try {
        await Hive.deleteBoxFromDisk(newBoxName);
      } catch (_) {
        // Ignore deletion errors for new box
      }
      
      // Create new box with fresh name
      _settingsBox = await Hive.openBox<Settings>(newBoxName);
      _currentSettings = Settings.defaultSettings();
      await _saveSettings(_currentSettings!);
      
      if (kDebugMode) {
        print('Successfully created fresh settings box');
      }
      return;
      
    } catch (e) {
      if (kDebugMode) {
        print('Failed to recreate settings box: $e');
      }
    }
    
    // Strategy 3: Use in-memory only (no persistent storage)
    if (kDebugMode) {
      print('Using in-memory settings only (no persistence)');
    }
    _settingsBox = null;
    _currentSettings = Settings.defaultSettings();
  }
  
  /// Get current settings
  Settings get currentSettings {
    return _currentSettings ?? Settings.defaultSettings();
  }
  
  /// Update grid count (1-5 for performance on low-end devices)
  Future<void> updateGridCount(int count) async {
    if (count < 1 || count > 5) {
      throw ArgumentError('Grid count must be between 1 and 5');
    }
    
    final newSettings = currentSettings.copyWith(gridCount: count);
    await _updateSettings(newSettings);
  }
  
  /// Update text size (12-30 for readability and performance)
  Future<void> updateTextSize(double size) async {
    if (size < 12.0 || size > 30.0) {
      throw ArgumentError('Text size must be between 12.0 and 30.0');
    }
    
    final newSettings = currentSettings.copyWith(textSize: size);
    await _updateSettings(newSettings);
  }
  
  /// Update language
  Future<void> updateLanguage(String languageCode) async {
    final supportedCodes = SupportedLanguage.values.map((e) => e.code).toList();
    if (!supportedCodes.contains(languageCode)) {
      throw ArgumentError('Unsupported language code: $languageCode');
    }
    
    final newSettings = currentSettings.copyWith(language: languageCode);
    await _updateSettings(newSettings);
    
    // Notify language change callback
    _onLanguageChanged?.call(languageCode);
  }
  
  /// Update theme mode
  Future<void> updateThemeMode(String themeModeString) async {
    final validModes = ['light', 'dark', 'system'];
    if (!validModes.contains(themeModeString)) {
      throw ArgumentError('Invalid theme mode: $themeModeString');
    }
    
    final newSettings = currentSettings.copyWith(themeModeString: themeModeString);
    await _updateSettings(newSettings);
  }
  
  /// Reset to default settings
  Future<void> resetToDefaults() async {
    final defaultSettings = Settings.defaultSettings();
    await _updateSettings(defaultSettings);
  }
  
  /// Internal method to update and save settings
  Future<void> _updateSettings(Settings newSettings) async {
    _currentSettings = newSettings;
    await _saveSettings(newSettings);
    notifyListeners();
  }
  
  /// Save settings to persistent storage
  Future<void> _saveSettings(Settings settings) async {
    try {
      // Validate settings before saving to prevent corruption
      if (!settings.isValidGridCount || !settings.isValidTextSize) {
        if (kDebugMode) {
          print('Invalid settings detected, using defaults instead');
        }
        settings = Settings.defaultSettings();
      }
      
      // Only save if we have a valid box
      if (_settingsBox != null) {
        await _settingsBox!.put(_settingsKey, settings);
      } else {
        if (kDebugMode) {
          print('No settings box available, storing in memory only');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error saving settings: $e');
      }
      // If saving fails, ensure we still have valid in-memory settings
      _currentSettings = settings;
    }
  }
  
  /// Close the settings box (call on app disposal)
  @override
  Future<void> dispose() async {
    await _settingsBox?.close();
    super.dispose();
  }
  
  /// Get a stream of settings changes
  Stream<Settings> get settingsStream async* {
    yield currentSettings;
    
    // Listen to box changes
    await for (final _ in _settingsBox?.watch() ?? const Stream.empty()) {
      final settings = _settingsBox?.get(_settingsKey);
      if (settings != null) {
        _currentSettings = settings;
        yield settings;
      }
    }
  }
  
  /// Memory-efficient validation
  bool get isValid {
    final settings = currentSettings;
    return settings.isValidGridCount && settings.isValidTextSize;
  }
  
  /// Quick access getters for common settings
  int get gridCount => currentSettings.gridCount;
  double get textSize => currentSettings.textSize;
  String get language => currentSettings.language;
  String get themeModeString => currentSettings.themeModeString;
  
  /// Get supported languages for UI
  List<SupportedLanguage> get supportedLanguages => SupportedLanguage.values;
  
  /// Get current language display name
  String get currentLanguageDisplayName {
    return SupportedLanguage.fromCode(language).displayName;
  }
  
  /// Clear all settings data (useful for debugging or data corruption)
  Future<void> clearAllData() async {
    try {
      if (_settingsBox != null) {
        await _settingsBox!.clear();
      }
      _currentSettings = Settings.defaultSettings();
      await _saveSettings(_currentSettings!);
      notifyListeners();
      
      if (kDebugMode) {
        print('All settings data cleared and reset to defaults');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error clearing settings data: $e');
      }
      // Ensure we have valid settings even if clearing fails
      _currentSettings = Settings.defaultSettings();
      notifyListeners();
    }
  }

  /// Set language change callback
  void setLanguageChangeCallback(Function(String) callback) {
    _onLanguageChanged = callback;
  }
}
