import 'package:flutter/material.dart';
import 'package:grandparents_dialer/models/contact.dart';
import 'package:grandparents_dialer/screens/contact_management_screen.dart';
import 'package:grandparents_dialer/services/service_locator.dart';
import 'package:grandparents_dialer/widgets/contact_tile.dart';
import 'package:grandparents_dialer/widgets/translated_text.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

class ContactListScreen extends StatefulWidget {
  const ContactListScreen({super.key});

  @override
  State<ContactListScreen> createState() => _ContactListScreenState();
}

class _ContactListScreenState extends State<ContactListScreen> {
  @override
  void initState() {
    super.initState();
    // Listen to settings changes
    settingsService.addListener(_onSettingsChanged);
  }

  @override
  void dispose() {
    settingsService.removeListener(_onSettingsChanged);
    super.dispose();
  }

  void _onSettingsChanged() {
    // Rebuild when settings change
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentSettings = settingsService.currentSettings;
    
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            title: TranslatedText('app_name'),
            elevation: 2,
            floating: true,
            snap: true,
             bottom: PreferredSize(
              preferredSize: const Size.fromHeight(5),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Colors.deepOrange[200]!, width: 1),
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      // show scaffold message to tap again to manage contacts
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: TranslatedText('tap_again_to_manage_contacts'),
                          duration: const Duration(seconds: 2),
                        ),
                      );  
                    },
                    onDoubleTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ContactManagementScreen(),
                        ),
                      );
                    },
                    child: TranslatedText(
                      'app_subtitle',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: ValueListenableBuilder(
              valueListenable: hiveService.getContactBox().listenable(),
              builder: (context, Box<Contact> contactBox, _) {
                if (contactBox.values.isEmpty) {
                  return SizedBox(
                    height: MediaQuery.of(context).size.height - 200,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.contact_phone,
                            size: 80,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          TranslatedText(
                            'no_contacts_yet',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 8),
                          TranslatedText(
                            'no_contacts_subtitle',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[500],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }
                
                return Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: MasonryGridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: contactBox.length,
                    gridDelegate: SliverSimpleGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: currentSettings.gridCount,
                    ),
                    itemBuilder: (context, index) {
                      final contact = contactBox.getAt(index) as Contact;
                      return ContactTile(
                        contact: contact,
                        textSize: currentSettings.textSize,
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
