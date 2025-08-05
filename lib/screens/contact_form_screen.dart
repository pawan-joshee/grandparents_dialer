import 'dart:io';
import 'package:flutter/material.dart';
import 'package:grandparents_dialer/models/contact.dart';
import 'package:grandparents_dialer/services/hive_service.dart';
import 'package:grandparents_dialer/services/service_locator.dart';
import 'package:grandparents_dialer/widgets/translated_text.dart';
import 'package:image_picker/image_picker.dart';

class ContactFormScreen extends StatefulWidget {
  final Contact? contact;
  final int? index;

  const ContactFormScreen({super.key, this.contact, this.index});

  @override
  State<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends State<ContactFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final HiveService _hiveService = HiveService();
  late String _name;
  late String _phoneNumber;
  File? _image;

  @override
  void initState() {
    super.initState();
    if (widget.contact != null) {
      _name = widget.contact!.name;
      _phoneNumber = widget.contact!.phoneNumber;
      if (widget.contact!.imagePath.isNotEmpty) {
        _image = File(widget.contact!.imagePath);
      }
    }
  }

  Future<void> _pickImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  void _saveContact() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      
      String imagePath = '';
      if (_image != null) {
        imagePath = _image!.path;
      }

      final newContact = Contact(
        name: _name,
        phoneNumber: _phoneNumber,
        imagePath: imagePath,
        index: widget.contact?.index ?? _hiveService.getContactsCount(),
      );
      if (widget.contact != null) {
        _hiveService.updateContact(widget.index!, newContact);
      } else {
        _hiveService.addContact(newContact);
      }
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: AnimatedBuilder(
          animation: translationService,
          builder: (context, child) {
            return Text(
              widget.contact != null ? 'edit_contact'.tr : 'add_contact'.tr,
            );
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 50,
                  backgroundImage: _image != null ? FileImage(_image!) : null,
                  child: _image == null ? const Icon(Icons.add_a_photo) : null,
                ),
              ),
              TextFormField(
                initialValue: widget.contact?.name,
                decoration: InputDecoration(labelText: 'contact_name'.tr),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'invalid_contact_name'.tr;
                  }
                  return null;
                },
                onSaved: (value) {
                  _name = value!;
                },
              ),
              TextFormField(
                initialValue: widget.contact?.phoneNumber,
                decoration: InputDecoration(labelText: 'phone_number'.tr),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'invalid_phone_number'.tr;
                  }
                  return null;
                },
                onSaved: (value) {
                  _phoneNumber = value!;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveContact,
                child: TranslatedText('save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
