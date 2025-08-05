import 'package:flutter/foundation.dart';
import 'package:grandparents_dialer/services/service_locator.dart';

/// Simple translation service for English and Hindi
class TranslationService extends ChangeNotifier {
  late Map<String, String> _currentTranslations;
  String _currentLanguage = 'en';

  // Initialize with English by default
  TranslationService() {
    _currentTranslations = _englishTranslations;
  }

  /// Set the language and update translations
  void setLanguage(String languageCode) {
    _currentLanguage = languageCode;
    switch (languageCode) {
      case 'hi':
        _currentTranslations = _hindiTranslations;
        break;
      case 'en':
      default:
        _currentTranslations = _englishTranslations;
        break;
    }
    notifyListeners();
  }

  /// Get translated string by key
  String translate(String key) {
    return _currentTranslations[key] ?? key;
  }

  /// Shorthand method for translation
  String tr(String key) => translate(key);

  /// Get current language
  String get currentLanguage => _currentLanguage;

  /// English translations
  static const Map<String, String> _englishTranslations = {
    // App name and general
    'app_name': 'GrandParents Dialer',
    'app_subtitle': 'Please tap here twice to make changes',
    'tap_again_to_manage_contacts': 'Tap again to manage contacts',
    // Settings
    'quick_settings': 'Quick Settings',
    'settings': 'Settings',
    'theme_mode': 'Theme Mode',
    'language': 'Language',
    'text_size': 'Text Size',
    'grid_layout': 'Grid Layout',
    'grid_layout_columns': 'columns',
    'auto': 'Auto',
    'light': 'Light',
    'dark': 'Dark',
    'done': 'Done',
    'reset': 'Reset',
    'cancel': 'Cancel',
    'reset_settings': 'Reset Settings',
    'reset_settings_confirm': 'Reset all settings to defaults?',
    'settings_reset_success': 'Settings reset to defaults',
    'settings_update_failed': 'Failed to update settings',
    'quick_settings_tooltip': 'Quick Settings',
    
    // Contacts
    'manage_contacts': 'Manage Contacts',
    'no_contacts_yet': 'No contacts yet',
    'no_contacts_subtitle': 'Double tap above to add your first contact',
    'no_contacts_management': 'No contacts yet.\nTap + to add one!',
    'add_contact': 'Add Contact',
    'edit_contact': 'Edit Contact',
    'delete_contact': 'Delete Contact',
    'contact_name': 'Contact Name',
    'phone_number': 'Phone Number',
    'save': 'Save',
    'delete': 'Delete',
    'call': 'Call',
    'delete_contact_confirm': 'Are you sure you want to delete this contact?',
    'contact_saved': 'Contact saved',
    'contact_deleted': 'Contact deleted',
    'contact_save_failed': 'Failed to save contact',
    'contact_delete_failed': 'Failed to delete contact',
    'invalid_phone_number': 'Please enter a valid phone number',
    'invalid_contact_name': 'Please enter a contact name',
    
    // Phone actions
    'calling': 'Calling',
    'call_failed': 'Call failed',
    'call_permission_required': 'Phone permission required to make calls',
    
    // General UI
    'yes': 'Yes',
    'no': 'No',
    'ok': 'OK',
    'error': 'Error',
    'success': 'Success',
    'loading': 'Loading...',
  };

  /// Hindi translations
  static const Map<String, String> _hindiTranslations = {
    // App name and general
    'app_name': 'दादा दादी डायलर',
    'app_subtitle': 'बदलाव करने के लिए यहाँ दो बार टैप करें',
    'tap_again_to_manage_contacts': 'संपर्क प्रबंधन के लिए फिर से टैप करें',
    // Settings
    'quick_settings': 'त्वरित सेटिंग्स',
    'settings': 'सेटिंग्स',
    'theme_mode': 'थीम मोड',
    'language': 'भाषा',
    'text_size': 'टेक्स्ट साइज़',
    'grid_layout': 'ग्रिड लेआउट',
    'grid_layout_columns': 'कॉलम',
    'auto': 'ऑटो',
    'light': 'लाइट',
    'dark': 'डार्क',
    'done': 'हो गया',
    'reset': 'रीसेट',
    'cancel': 'रद्द करें',
    'reset_settings': 'सेटिंग्स रीसेट करें',
    'reset_settings_confirm': 'सभी सेटिंग्स को डिफ़ॉल्ट पर रीसेट करें?',
    'settings_reset_success': 'सेटिंग्स डिफ़ॉल्ट पर रीसेट हो गईं',
    'settings_update_failed': 'सेटिंग्स अपडेट करने में विफल',
    'quick_settings_tooltip': 'त्वरित सेटिंग्स',
    
    // Contacts
    'manage_contacts': 'संपर्क प्रबंधन',
    'no_contacts_yet': 'अभी तक कोई संपर्क नहीं',
    'no_contacts_subtitle': 'अपना पहला संपर्क जोड़ने के लिए ऊपर दो बार टैप करें',
    'no_contacts_management': 'अभी तक कोई संपर्क नहीं।\nएक जोड़ने के लिए + टैप करें!',
    'add_contact': 'संपर्क जोड़ें',
    'edit_contact': 'संपर्क संपादित करें',
    'delete_contact': 'संपर्क हटाएं',
    'contact_name': 'संपर्क का नाम',
    'phone_number': 'फोन नंबर',
    'save': 'सेव करें',
    'delete': 'हटाएं',
    'call': 'कॉल करें',
    'delete_contact_confirm': 'क्या आप वाकई इस संपर्क को हटाना चाहते हैं?',
    'contact_saved': 'संपर्क सेव हो गया',
    'contact_deleted': 'संपर्क हटा दिया गया',
    'contact_save_failed': 'संपर्क सेव करने में विफल',
    'contact_delete_failed': 'संपर्क हटाने में विफल',
    'invalid_phone_number': 'कृपया एक वैध फोन नंबर दर्ज करें',
    'invalid_contact_name': 'कृपया संपर्क का नाम दर्ज करें',
    
    // Phone actions
    'calling': 'कॉल हो रही है',
    'call_failed': 'कॉल असफल',
    'call_permission_required': 'कॉल करने के लिए फोन की अनुमति आवश्यक है',
    
    // General UI
    'yes': 'हाँ',
    'no': 'नहीं',
    'ok': 'ठीक है',
    'error': 'त्रुटि',
    'success': 'सफलता',
    'loading': 'लोड हो रहा है...',
  };
}

/// Global translation service instance for easy access
TranslationService get translationService => ServiceLocator.instance.translationService;

/// Helper function for translations - can be used throughout the app
String tr(String key) => translationService.translate(key);
