import 'dart:io';
import 'package:flutter/material.dart';
import 'package:grandparents_dialer/models/contact.dart';
import 'package:grandparents_dialer/services/service_locator.dart';
import 'package:grandparents_dialer/screens/contact_form_screen.dart';
import 'package:grandparents_dialer/widgets/settings_modal.dart';
import 'package:grandparents_dialer/widgets/translated_text.dart';
import 'package:hive_flutter/hive_flutter.dart';

class ContactManagementScreen extends StatefulWidget {
  const ContactManagementScreen({super.key});

  @override
  State<ContactManagementScreen> createState() =>
      _ContactManagementScreenState();
}

class _ContactManagementScreenState extends State<ContactManagementScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TranslatedText('manage_contacts'),

        actions: [
          // Quick settings modal
          IconButton(
            onPressed: () {
              SettingsModal.show(context);
            },
            icon: const Icon(Icons.tune),
            tooltip: 'quick_settings_tooltip'.tr,
          ),
        ],
      ),
      body: Column(
        children: [
          // Contact list
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: hiveService.getContactBox().listenable(),
              builder: (context, Box<Contact> contactBox, _) {
                if (contactBox.values.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(20.0),
                      child: TranslatedText(
                        'no_contacts_management',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  );
                }
                return ReorderableListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: contactBox.length,
                  itemBuilder: (context, index) {
                    final contact = contactBox.getAt(index) as Contact;
                    return Card(
                      key: ValueKey(contact),
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: AspectRatio(
                          aspectRatio: 1,
                          child: Image.file(
                            File(contact.imagePath),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.person, size: 80);
                            },
                          ),
                        ),
                        title: Text(
                          contact.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          contact.phoneNumber,
                          style: const TextStyle(fontSize: 14),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ContactFormScreen(
                                      contact: contact,
                                      index: index,
                                    ),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _showDeleteDialog(index),
                            ),
                            ReorderableDragStartListener(
                              index: index,
                              child: const Icon(
                                Icons.drag_handle,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  onReorder: (oldIndex, newIndex) {
                    contactService.reorderContact(oldIndex, newIndex);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ContactFormScreen()),
          );
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showDeleteDialog(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: TranslatedText('delete_contact'),
        content: TranslatedText('delete_contact_confirm'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: TranslatedText('cancel'),
          ),
          TextButton(
            onPressed: () {
              contactService.deleteContact(index);
              Navigator.pop(context);
            },
            child: TranslatedText('delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
