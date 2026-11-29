import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/contact.dart';
import '../providers/app_locale.dart';
import '../providers/contacts_model.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/contact_csv_service.dart';
import '../widgets/contact_card.dart';
import 'add_contact_screen.dart';
import 'detail_screen.dart';

enum _ContactSort { name, newest, oldest }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ContactCsvService _csvService = ContactCsvService();
  bool _favoritesOnly = false;
  _ContactSort _sort = _ContactSort.name;

  List<Contact> _filteredContacts(List<Contact> contacts) {
    final query = _searchController.text.trim().toLowerCase();
    return contacts.where((contact) {
      if (_favoritesOnly && !contact.isFavorite) return false;
      if (query.isEmpty) return true;
      return contact.nom.toLowerCase().contains(query) ||
          contact.prenom.toLowerCase().contains(query) ||
          contact.telephone.toLowerCase().contains(query) ||
          (contact.email ?? '').toLowerCase().contains(query);
    }).toList()..sort(_compareContacts);
  }

  int _compareContacts(Contact first, Contact second) {
    switch (_sort) {
      case _ContactSort.name:
        final byLastName = first.nom.toLowerCase().compareTo(
          second.nom.toLowerCase(),
        );
        return byLastName != 0
            ? byLastName
            : first.prenom.toLowerCase().compareTo(second.prenom.toLowerCase());
      case _ContactSort.newest:
        return (second.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0))
            .compareTo(
              first.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0),
            );
      case _ContactSort.oldest:
        return (first.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0))
            .compareTo(
              second.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0),
            );
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ContactsModel>().load();
    });
  }

  Future<void> _openAddContact({Contact? contact}) async {
    await Navigator.of(context).push<Contact>(
      MaterialPageRoute(builder: (_) => AddContactScreen(contact: contact)),
    );
  }

  Future<void> _openDetails(Contact contact) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => DetailScreen(contact: contact)),
    );
  }

  Future<void> _deleteContact(Contact contact) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteContactTitle),
        content: Text(
          l10n.contactWillBeDeleted('${contact.prenom} ${contact.nom}'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || contact.id == null || !mounted) return;

    try {
      await context.read<ContactsModel>().delete(contact.id!);
    } catch (error) {
      _handleError(error);
    }
  }

  Future<void> _toggleFavorite(Contact contact) async {
    try {
      await context.read<ContactsModel>().update(
        contact.copyWith(isFavorite: !contact.isFavorite),
      );
    } catch (error) {
      _handleError(error);
    }
  }

  Future<void> _callContact(Contact contact) async {
    try {
      final opened = await launchUrl(
        Uri(scheme: 'tel', path: contact.telephone),
      );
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

  Future<void> _importCsv() async {
    final l10n = AppLocalizations.of(context)!;
    final model = context.read<ContactsModel>();
    try {
      final selection = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['csv'],
      );
      if (selection.isEmpty || !mounted) return;
      final text = utf8
          .decode(await selection.first.readAsBytes())
          .replaceFirst('\uFEFF', '');
      final parsed = _csvService.parse(text);
      final phones = model.contacts.map((contact) => contact.telephone).toSet();
      var imported = 0;
      var duplicates = 0;
      final invalid = parsed.invalidRows;
      for (final contact in parsed.contacts) {
        if (contact == null) continue;
        if (!phones.add(contact.telephone)) {
          duplicates++;
          continue;
        }
        try {
          await model.add(contact);
          imported++;
        } on ApiException catch (error) {
          if (error.statusCode != 400) rethrow;
          duplicates++;
        }
      }
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.importCsv),
          content: Text(l10n.csvImportSummary(imported, duplicates, invalid)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      );
    } on CsvHeaderException {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.csvHeaderError)));
    } catch (error) {
      _handleError(error);
    }
  }

  Future<void> _exportCsv() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final bytes = Uint8List.fromList(
        utf8.encode(_csvService.export(context.read<ContactsModel>().contacts)),
      );
      final savedFile = await FilePicker.saveFile(
        fileName: 'contacts.csv',
        bytes: bytes,
        mimeType: 'text/csv',
      );
      if (savedFile == null || !mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.csvExportSaved)));
    } catch (error) {
      _handleError(error);
    }
  }

  Future<void> _logout() async {
    try {
      await AuthService().logout();
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
    } catch (error) {
      _handleError(error);
    }
  }

  void _handleError(Object error) {
    if (!mounted) return;
    if (error is ApiException && error.unauthorized) {
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error is ApiException ? error.message : '$error')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final model = context.watch<ContactsModel>();
    final appLocale = context.watch<AppLocale>();
    final contacts = _filteredContacts(model.contacts);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.contactsHeading),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        actions: [
          TextButton(
            onPressed: appLocale.toggle,
            child: Text(
              appLocale.isFrench ? 'العربية' : 'FR',
              style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
            ),
          ),
          IconButton(
            tooltip: l10n.logout,
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
          PopupMenuButton<_ContactSort>(
            tooltip: l10n.sortContacts,
            icon: const Icon(Icons.sort),
            onSelected: (sort) => setState(() => _sort = sort),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: _ContactSort.name,
                child: Text(l10n.sortByName),
              ),
              PopupMenuItem(
                value: _ContactSort.newest,
                child: Text(l10n.newestFirst),
              ),
              PopupMenuItem(
                value: _ContactSort.oldest,
                child: Text(l10n.oldestFirst),
              ),
            ],
          ),
          PopupMenuButton<String>(
            tooltip: l10n.importCsv,
            icon: const Icon(Icons.more_vert),
            onSelected: (action) {
              if (action == 'import') _importCsv();
              if (action == 'export') _exportCsv();
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'import', child: Text(l10n.importCsv)),
              PopupMenuItem(value: 'export', child: Text(l10n.exportCsv)),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: l10n.searchContacts,
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilterChip(
                selected: _favoritesOnly,
                label: Text(l10n.favoritesOnly),
                avatar: const Icon(Icons.star),
                onSelected: (selected) =>
                    setState(() => _favoritesOnly = selected),
              ),
            ),
            if (model.offline || model.pendingSyncCount > 0)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  model.pendingSyncCount > 0
                      ? l10n.pendingChanges(model.pendingSyncCount)
                      : l10n.offlineMode,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                ),
              ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.people_alt_outlined,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    l10n.contactsCount(contacts.length),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: model.loading
                  ? const Center(child: CircularProgressIndicator())
                  : model.error != null
                  ? Center(child: Text('${model.error}'))
                  : contacts.isEmpty
                  ? Center(child: Text(l10n.noContacts))
                  : ListView.builder(
                      itemCount: contacts.length,
                      itemBuilder: (context, index) {
                        final contact = contacts[index];
                        return ContactCard(
                          contact: contact,
                          onTap: () => _openDetails(contact),
                          onEdit: () => _openAddContact(contact: contact),
                          onDelete: () => _deleteContact(contact),
                          onToggleFavorite: () => _toggleFavorite(contact),
                          onCall: () => _callContact(contact),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.addContact,
        onPressed: _openAddContact,
        child: const Icon(Icons.add),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
