import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:grandparents_dialer/models/contact.dart';

class HiveService {
  static const String contactBoxName = 'contacts';
  static const String settingsBoxName = 'settings';
  static const String settingsKey = 'app_settings';

  static Future<void> init() async {
    final appDocumentDir = await getApplicationDocumentsDirectory();
    await Hive.initFlutter(appDocumentDir.path);
    
    // Register adapters
    Hive.registerAdapter(ContactAdapter());
    
    // Open boxes
    await Hive.openBox<Contact>(contactBoxName);
    
  }


  // Contact Box Operations
  Box<Contact> getContactBox() {
    return Hive.box<Contact>(contactBoxName);
  }



  // Contact CRUD Operations
  Future<void> addContact(Contact contact) async {
    final box = getContactBox();
    // Ensure the index is set correctly
    contact.index = box.length;
    await box.add(contact);
  }

  Future<void> updateContact(int index, Contact contact) async {
    final box = getContactBox();
    await box.putAt(index, contact);
  }

  Future<void> deleteContact(int index) async {
    final box = getContactBox();
    await box.deleteAt(index);
  }

  Future<void> deleteContactByKey(dynamic key) async {
    final box = getContactBox();
    await box.delete(key);
  }

  Future<void> reorderContact(int oldIndex, int newIndex) async {
    final box = getContactBox();
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final contact = box.getAt(oldIndex);
    if (contact != null) {
      await box.deleteAt(oldIndex);
      // Insert at the new position by adding all items back in the right order
      final allContacts = box.values.toList();
      allContacts.insert(newIndex, contact);
      await box.clear();
      
      // Update indices for all contacts
      for (int i = 0; i < allContacts.length; i++) {
        allContacts[i].index = i;
      }
      
      await box.addAll(allContacts);
    }
  }

  List<Contact> getAllContacts() {
    final box = getContactBox();
    return box.values.toList();
  }

  Contact? getContact(int index) {
    final box = getContactBox();
    return box.getAt(index);
  }

  Future<void> clearAllContacts() async {
    final box = getContactBox();
    await box.clear();
  }

  int getContactsCount() {
    final box = getContactBox();
    return box.length;
  }

  // Utility method to rebuild all contact indices
  Future<void> rebuildContactIndices() async {
    final box = getContactBox();
    final allContacts = box.values.toList();
    await box.clear();
    
    // Update indices for all contacts
    for (int i = 0; i < allContacts.length; i++) {
      allContacts[i].index = i;
    }
    
    await box.addAll(allContacts);
  }



  // Utility methods
  Future<void> closeBoxes() async {
    await Hive.close();
  }

  Future<void> clearAllData() async {
    await clearAllContacts();
  }

  // Backup and restore methods
  Map<String, dynamic> exportData() {
    final contacts = getAllContacts();
    
    return {
      'contacts': contacts.map((contact) => {
        'name': contact.name,
        'phoneNumber': contact.phoneNumber,
        'imagePath': contact.imagePath,
        'index': contact.index,
      }).toList(),
  
    };
  }

  Future<void> importData(Map<String, dynamic> data) async {
    // Clear existing data
    await clearAllData();

    // Import contacts
    if (data['contacts'] != null) {
      final contactsData = data['contacts'] as List;
      for (int i = 0; i < contactsData.length; i++) {
        final contactData = contactsData[i];
        final contact = Contact(
          name: contactData['name'],
          phoneNumber: contactData['phoneNumber'],
          imagePath: contactData['imagePath'],
          index: contactData['index'] ?? i,
        );
        await addContact(contact);
      }
    }

 
  }
}
