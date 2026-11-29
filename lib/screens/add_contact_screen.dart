import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/contact.dart';
import '../providers/contacts_model.dart';
import '../widgets/contact_avatar.dart';

class AddContactScreen extends StatefulWidget {
  const AddContactScreen({super.key, this.contact});

  final Contact? contact;

  @override
  State<AddContactScreen> createState() => _AddContactScreenState();
}

class _AddContactScreenState extends State<AddContactScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nomController;
  late final TextEditingController _prenomController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  String? _photoData;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final contact = widget.contact;
    _nomController = TextEditingController(text: contact?.nom ?? '');
    _prenomController = TextEditingController(text: contact?.prenom ?? '');
    _phoneController = TextEditingController(text: contact?.telephone ?? '');
    _emailController = TextEditingController(text: contact?.email ?? '');
    _photoData = contact?.photoData;
  }

  Future<void> _selectPhoto() async {
    try {
      final selection = await FilePicker.pickFiles(type: FileType.image);
      if (selection.isEmpty || !mounted) return;
      final bytes = await selection.first.readAsBytes();
      if (!mounted) return;
      setState(() => _photoData = base64Encode(bytes));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final contact = Contact(
      id: widget.contact?.id,
      nom: _nomController.text.trim(),
      prenom: _prenomController.text.trim(),
      telephone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      photoData: _photoData,
    );
    try {
      final model = context.read<ContactsModel>();
      final savedContact = widget.contact == null
          ? await model.add(contact)
          : await model.update(contact);
      if (mounted) Navigator.pop(context, savedContact);
    } catch (error) {
      if (!mounted) return;
      final message = error is Exception ? error.toString() : '$error';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final contact = widget.contact;
    return Scaffold(
      appBar: AppBar(
        title: Text(contact == null ? l10n.addContact : l10n.editContact),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                ContactAvatar(
                  photoData: _photoData,
                  initials: _prenomController.text.isEmpty
                      ? '?'
                      : _prenomController.text[0].toUpperCase(),
                  radius: 48,
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _saving ? null : _selectPhoto,
                      icon: const Icon(Icons.add_a_photo_outlined),
                      label: Text(l10n.selectPhoto),
                    ),
                    if (_photoData != null)
                      TextButton.icon(
                        onPressed: _saving
                            ? null
                            : () => setState(() => _photoData = null),
                        icon: const Icon(Icons.delete_outline),
                        label: Text(l10n.removePhoto),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                _requiredField(_nomController, l10n.lastName, l10n),
                const SizedBox(height: 14),
                _requiredField(_prenomController, l10n.firstName, l10n),
                const SizedBox(height: 14),
                _requiredField(
                  _phoneController,
                  l10n.phone,
                  l10n,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _emailController,
                  decoration: InputDecoration(labelText: l10n.email),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.save),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  TextFormField _requiredField(
    TextEditingController controller,
    String label,
    AppLocalizations l10n, {
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      keyboardType: keyboardType,
      validator: (value) => value == null || value.trim().isEmpty
          ? l10n.requiredField(label)
          : null,
    );
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }
}
