import 'package:csv/csv.dart';

import '../models/contact.dart';

class CsvHeaderException implements Exception {
  const CsvHeaderException();
}

class ContactCsvParseResult {
  const ContactCsvParseResult({
    required this.contacts,
    required this.invalidRows,
  });

  final List<Contact?> contacts;
  final int invalidRows;
}

class ContactCsvService {
  static const _headers = [
    'nom',
    'prenom',
    'telephone',
    'email',
    'is_favorite',
    'created_at',
  ];

  String export(List<Contact> contacts) {
    final rows = <List<dynamic>>[
      _headers,
      for (final contact in contacts)
        [
          contact.nom,
          contact.prenom,
          contact.telephone,
          contact.email ?? '',
          contact.isFavorite ? 'true' : 'false',
          contact.createdAt?.toUtc().toIso8601String() ?? '',
        ],
    ];
    return const CsvEncoder().convert(rows);
  }

  ContactCsvParseResult parse(String content) {
    final normalizedContent = content.startsWith('\uFEFF')
        ? content.substring(1)
        : content;
    final rows = const CsvDecoder().convert(normalizedContent);
    if (rows.isEmpty) {
      return const ContactCsvParseResult(contacts: [], invalidRows: 0);
    }

    final headers = rows.first
        .map((cell) => '$cell'.trim().toLowerCase())
        .toList();
    for (final requiredHeader in ['nom', 'prenom', 'telephone']) {
      if (!headers.contains(requiredHeader)) {
        throw const CsvHeaderException();
      }
    }

    final contacts = <Contact?>[];
    var invalidRows = 0;
    for (final row in rows.skip(1)) {
      if (row.every((value) => '$value'.trim().isEmpty)) continue;
      final values = <String>[
        for (var index = 0; index < headers.length; index++)
          index < row.length ? '${row[index]}'.trim() : '',
      ];
      String valueFor(String name) {
        final index = headers.indexOf(name);
        return index < 0 || index >= values.length ? '' : values[index];
      }

      final nom = valueFor('nom');
      final prenom = valueFor('prenom');
      final telephone = valueFor('telephone');
      final email = valueFor('email');
      if (nom.isEmpty ||
          prenom.isEmpty ||
          telephone.isEmpty ||
          (email.isNotEmpty && (!email.contains('@') || email.contains(' ')))) {
        contacts.add(null);
        invalidRows++;
        continue;
      }

      final createdAtValue = valueFor('created_at');
      final favorite = valueFor('is_favorite').toLowerCase();
      contacts.add(
        Contact(
          nom: nom,
          prenom: prenom,
          telephone: telephone,
          email: email.isEmpty ? null : email,
          isFavorite: favorite == 'true' || favorite == '1',
          createdAt: DateTime.tryParse(createdAtValue)?.toUtc(),
        ),
      );
    }
    return ContactCsvParseResult(contacts: contacts, invalidRows: invalidRows);
  }
}
