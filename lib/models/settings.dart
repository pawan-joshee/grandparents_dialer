import 'package:hive/hive.dart';
import 'package:flutter/material.dart';

part 'settings.g.dart';

@HiveType(typeId: 1)
class Settings extends HiveObject {
  @HiveField(0)
  int gridCount;

  @HiveField(1)
  double textSize;

  @HiveField(2)
  String language;

  @HiveField(3)
  String themeModeString;

  Settings({
    this.gridCount = 3,
    this.textSize = 25.0,
    this.language = 'en',
    this.themeModeString = 'system',
  });

  // Convert string to ThemeMode enum
  ThemeMode get themeMode {
    switch (themeModeString) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.light;
    }
  }

  // Convert ThemeMode enum to string
  set themeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        themeModeString = 'light';
        break;
      case ThemeMode.dark:
        themeModeString = 'dark';
        break;
      case ThemeMode.system:
        themeModeString = 'system';
        break;
    }
  }

  // Validation methods to ensure performance on low-end devices
  bool get isValidGridCount => gridCount >= 1 && gridCount <= 5;
  bool get isValidTextSize => textSize >= 12.0 && textSize <= 30.0;

  // Create a copy with updated values
  Settings copyWith({
    int? gridCount,
    double? textSize,
    String? language,
    String? themeModeString,
  }) {
    return Settings(
      gridCount: gridCount ?? this.gridCount,
      textSize: textSize ?? this.textSize,
      language: language ?? this.language,
      themeModeString: themeModeString ?? this.themeModeString,
    );
  }

  // Default settings factory
  factory Settings.defaultSettings() {
    return Settings(
      gridCount: 3,
      textSize: 25.0,
      language: 'en',
      themeModeString: 'system',
    );
  }

  @override
  String toString() {
    return 'Settings(gridCount: $gridCount, textSize: $textSize, language: $language, themeMode: $themeModeString)';
  }
}

// Supported languages
enum SupportedLanguage {
  english('en', 'English'),
  hindi('hi', 'हिंदी');

  const SupportedLanguage(this.code, this.displayName);
  final String code;
  final String displayName;

  static SupportedLanguage fromCode(String code) {
    return SupportedLanguage.values.firstWhere(
      (lang) => lang.code == code,
      orElse: () => SupportedLanguage.english,
    );
  }
}
