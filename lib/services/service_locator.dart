import 'package:grandparents_dialer/services/hive_service.dart';
import 'package:grandparents_dialer/services/contact_service.dart';
import 'package:grandparents_dialer/services/settings_service.dart';
import 'package:grandparents_dialer/services/translation_service.dart';

/// Service locator for managing app services
/// This provides a centralized way to access all services
class ServiceLocator {
  static final ServiceLocator _instance = ServiceLocator._internal();
  factory ServiceLocator() => _instance;
  ServiceLocator._internal();

  static ServiceLocator get instance => _instance;

  late final HiveService _hiveService;
  late final ContactService _contactService;
  late final SettingsService _settingsService;
  late final TranslationService _translationService;

  bool _isInitialized = false;

  /// Initialize all services
  /// This should be called once when the app starts
  Future<void> initialize() async {
    if (_isInitialized) return;

    // Initialize Hive service first
    await HiveService.init();
    _hiveService = HiveService();

    // Initialize settings service
    _settingsService = SettingsService();
    await _settingsService.initialize();

    // Initialize translation service
    _translationService = TranslationService();
    _translationService.setLanguage(_settingsService.currentSettings.language);

    // Set up language change callback
    _settingsService.setLanguageChangeCallback((languageCode) {
      _translationService.setLanguage(languageCode);
    });

    // Initialize other services that depend on HiveService
    _contactService = ContactService(_hiveService);

    _isInitialized = true;
  }

  /// Get the HiveService instance
  HiveService get hiveService {
    _ensureInitialized();
    return _hiveService;
  }

  /// Get the ContactService instance
  ContactService get contactService {
    _ensureInitialized();
    return _contactService;
  }

  /// Get the SettingsService instance
  SettingsService get settingsService {
    _ensureInitialized();
    return _settingsService;
  }

  /// Get the TranslationService instance
  TranslationService get translationService {
    _ensureInitialized();
    return _translationService;
  }



  /// Reset all services (useful for testing)
  Future<void> reset() async {
    if (_isInitialized) {
      await _settingsService.dispose();
      await _hiveService.clearAllData();
      await _hiveService.closeBoxes();
      _isInitialized = false;
    }
  }

  void _ensureInitialized() {
    if (!_isInitialized) {
      throw StateError('ServiceLocator has not been initialized. Call initialize() first.');
    }
  }

  /// Check if services are initialized
  bool get isInitialized => _isInitialized;
}

/// Global convenience methods for accessing services
HiveService get hiveService => ServiceLocator.instance.hiveService;
ContactService get contactService => ServiceLocator.instance.contactService;
SettingsService get settingsService => ServiceLocator.instance.settingsService;
TranslationService get translationService => ServiceLocator.instance.translationService;
