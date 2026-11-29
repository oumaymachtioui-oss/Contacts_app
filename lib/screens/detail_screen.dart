import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/contact.dart';
import '../providers/contacts_model.dart';
import '../widgets/contact_avatar.dart';
import 'add_contact_screen.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.contact});

  final Contact contact;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Contact _contact = widget.contact;

  Future<void> _editContact() async {
    final updatedContact = await Navigator.of(context).push<Contact>(
      MaterialPageRoute(builder: (_) => AddContactScreen(contact: _contact)),
    );
    if (updatedContact != null && mounted) {
      setState(() => _contact = updatedContact);
    }
  }

  Future<void> _toggleFavorite() async {
    try {
      final updated = await context.read<ContactsModel>().update(
        _contact.copyWith(isFavorite: !_contact.isFavorite),
      );
      if (mounted) setState(() => _contact = updated);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Future<void> _openPhoneAction(Uri uri) async {
    try {
      final opened = await launchUrl(uri);
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.cannotOpenPhoneApp),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.contactDetails),
        actions: [
          IconButton(
            tooltip: _contact.isFavorite
                ? l10n.removeFavorite
                : l10n.markFavorite,
            onPressed: _toggleFavorite,
            icon: Icon(_contact.isFavorite ? Icons.star : Icons.star_border),
          ),
          IconButton(
            tooltip: l10n.edit,
            onPressed: _editContact,
            icon: const Icon(Icons.edit),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: ContactAvatar(
              photoData: _contact.photoData,
              initials: _contact.prenom.isNotEmpty
                  ? _contact.prenom[0].toUpperCase()
                  : '?',
              radius: 48,
            ),
          ),
          const SizedBox(height: 24),
          _DetailRow(
            label: l10n.detailName,
            value: '${_contact.prenom} ${_contact.nom}',
          ),
          _DetailRow(label: l10n.detailPhone, value: _contact.telephone),
          _DetailRow(label: l10n.detailEmail, value: _contact.email ?? ''),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton.icon(
                onPressed: () => _openPhoneAction(
                  Uri(scheme: 'tel', path: _contact.telephone),
                ),
                icon: const Icon(Icons.call),
                label: Text(l10n.callContact),
              ),
              OutlinedButton.icon(
                onPressed: () => _openPhoneAction(
                  Uri(scheme: 'sms', path: _contact.telephone),
                ),
                icon: const Icon(Icons.sms),
                label: Text(l10n.smsContact),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      subtitle: Text(value.isEmpty ? '—' : value),
    );
  }
}
