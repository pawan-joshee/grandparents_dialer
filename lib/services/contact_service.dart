import 'package:grandparents_dialer/models/contact.dart';
import 'package:grandparents_dialer/services/hive_service.dart';

/// A high-level service for managing contacts
/// This service provides a convenient interface for contact operations
class ContactService {
  final HiveService _hiveService;

  ContactService(this._hiveService);

  // Basic CRUD operations
  Future<void> addContact(Contact contact) async {
    await _hiveService.addContact(contact);
  }

  Future<void> updateContact(int index, Contact contact) async {
    await _hiveService.updateContact(index, contact);
  }

  Future<void> deleteContact(int index) async {
    await _hiveService.deleteContact(index);
  }

  Future<void> deleteContactByKey(dynamic key) async {
    await _hiveService.deleteContactByKey(key);
  }

  // Get operations
  List<Contact> getAllContacts() {
    return _hiveService.getAllContacts();
  }

  Contact? getContact(int index) {
    return _hiveService.getContact(index);
  }

  int getContactsCount() {
    return _hiveService.getContactsCount();
  }

  // Search and filter operations
  List<Contact> searchContacts(String query) {
    if (query.isEmpty) return getAllContacts();
    
    final contacts = getAllContacts();
    final lowerQuery = query.toLowerCase();
    
    return contacts.where((contact) {
      return contact.name.toLowerCase().contains(lowerQuery) ||
             contact.phoneNumber.replaceAll(RegExp(r'[^\d]'), '').contains(lowerQuery);
    }).toList();
  }

  List<Contact> getContactsWithImages() {
    return getAllContacts().where((contact) => contact.imagePath.isNotEmpty).toList();
  }

  List<Contact> getContactsWithoutImages() {
    return getAllContacts().where((contact) => contact.imagePath.isEmpty).toList();
  }

  // Validation operations
  bool isValidContact(Contact contact) {
    return contact.name.trim().isNotEmpty && 
           contact.phoneNumber.trim().isNotEmpty &&
           _isValidPhoneNumber(contact.phoneNumber);
  }

  bool _isValidPhoneNumber(String phoneNumber) {
    // Remove all non-digit characters
    final digits = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    // Check if it has at least 10 digits (minimum for most phone numbers)
    return digits.length >= 10;
  }

  bool contactExists(String name, String phoneNumber) {
    final contacts = getAllContacts();
    return contacts.any((contact) => 
      contact.name.toLowerCase() == name.toLowerCase() ||
      contact.phoneNumber.replaceAll(RegExp(r'[^\d]'), '') == 
      phoneNumber.replaceAll(RegExp(r'[^\d]'), '')
    );
  }

  // Utility operations
  Future<void> reorderContact(int oldIndex, int newIndex) async {
    await _hiveService.reorderContact(oldIndex, newIndex);
  }

  Future<void> clearAllContacts() async {
    await _hiveService.clearAllContacts();
  }

  // Rebuild contact indices to ensure they're sequential
  Future<void> rebuildContactIndices() async {
    await _hiveService.rebuildContactIndices();
  }

  // Sorting operations
  List<Contact> getContactsSortedByName() {
    final contacts = getAllContacts();
    contacts.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return contacts;
  }

  List<Contact> getContactsSortedByIndex() {
    final contacts = getAllContacts();
    contacts.sort((a, b) => a.index.compareTo(b.index));
    return contacts;
  }

  List<Contact> getContactsSortedByRecentlyAdded() {
    // Since we can't track creation time, return in reverse order (most recently added last)
    final contacts = getAllContacts();
    return contacts.reversed.toList();
  }

  // Batch operations
  Future<void> addMultipleContacts(List<Contact> contacts) async {
    for (final contact in contacts) {
      if (isValidContact(contact)) {
        await addContact(contact);
      }
    }
  }

  Future<void> updateMultipleContacts(Map<int, Contact> contactUpdates) async {
    for (final entry in contactUpdates.entries) {
      if (isValidContact(entry.value)) {
        await updateContact(entry.key, entry.value);
      }
    }
  }

  Future<void> deleteMultipleContacts(List<int> indices) async {
    // Sort indices in descending order to avoid index shifting issues
    indices.sort((a, b) => b.compareTo(a));
    for (final index in indices) {
      await deleteContact(index);
    }
  }

  // Export/Import operations
  Map<String, dynamic> exportContacts() {
    final contacts = getAllContacts();
    return {
      'contacts': contacts.map((contact) => {
        'name': contact.name,
        'phoneNumber': contact.phoneNumber,
        'imagePath': contact.imagePath,
        'index': contact.index,
      }).toList(),
      'exportDate': DateTime.now().toIso8601String(),
      'totalContacts': contacts.length,
    };
  }

  Future<int> importContacts(List<Map<String, dynamic>> contactsData, {bool replaceExisting = false}) async {
    if (replaceExisting) {
      await clearAllContacts();
    }

    int importedCount = 0;
    for (final contactData in contactsData) {
      try {
        final contact = Contact(
          name: contactData['name'] ?? '',
          phoneNumber: contactData['phoneNumber'] ?? '',
          imagePath: contactData['imagePath'] ?? '',
          index: contactData['index'] ?? importedCount,
        );

        if (isValidContact(contact)) {
          // Check for duplicates unless replacing existing
          if (!replaceExisting && contactExists(contact.name, contact.phoneNumber)) {
            continue; // Skip duplicate
          }
          
          await addContact(contact);
          importedCount++;
        }
      } catch (e) {
        // Skip invalid contact and continue with next
        continue;
      }
    }
    return importedCount;
  }

  // Statistics and insights
  Map<String, dynamic> getContactStatistics() {
    final contacts = getAllContacts();
    final withImages = getContactsWithImages();
    final withoutImages = getContactsWithoutImages();

    return {
      'totalContacts': contacts.length,
      'contactsWithImages': withImages.length,
      'contactsWithoutImages': withoutImages.length,
      'imagePercentage': contacts.isEmpty ? 0.0 : (withImages.length / contacts.length) * 100,
      'averageNameLength': contacts.isEmpty ? 0.0 : 
        contacts.map((c) => c.name.length).reduce((a, b) => a + b) / contacts.length,
      'isEmpty': contacts.isEmpty,
    };
  }

  // Emergency contact helpers
  List<Contact> getEmergencyContacts() {
    // This could be enhanced to mark contacts as emergency contacts
    // For now, we could consider contacts with specific keywords
    return searchContacts('emergency')
      ..addAll(searchContacts('doctor'))
      ..addAll(searchContacts('hospital'))
      ..addAll(searchContacts('police'));
  }

  // Accessibility helpers for elderly users
  List<Contact> getMostFrequentContacts({int limit = 6}) {
    // Since we don't track frequency, return first contacts (could be enhanced)
    final contacts = getAllContacts();
    return contacts.take(limit).toList();
  }

  String formatPhoneNumber(String phoneNumber) {
    // Remove all non-digit characters
    final digits = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    
    if (digits.length == 10) {
      // Format as (XXX) XXX-XXXX
      return '(${digits.substring(0, 3)}) ${digits.substring(3, 6)}-${digits.substring(6)}';
    } else if (digits.length == 11 && digits.startsWith('1')) {
      // Format as +1 (XXX) XXX-XXXX
      return '+1 (${digits.substring(1, 4)}) ${digits.substring(4, 7)}-${digits.substring(7)}';
    }
    
    // Return original if we can't format it
    return phoneNumber;
  }

  Contact createContact({
    required String name,
    required String phoneNumber,
    String imagePath = '',
    int? index,
  }) {
    return Contact(
      name: name.trim(),
      phoneNumber: formatPhoneNumber(phoneNumber),
      imagePath: imagePath,
      index: index ?? getContactsCount(),
    );
  }
}
