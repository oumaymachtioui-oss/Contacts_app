import 'package:flutter_test/flutter_test.dart';

import 'package:mon_repertoire/models/contact.dart';
import 'package:mon_repertoire/services/contact_csv_service.dart';

void main() {
  final service = ContactCsvService();

  test('CSV export preserves quoted fields and contact metadata', () {
    final contact = Contact(
      nom: 'Lovelace, Byron',
      prenom: 'Ada',
      telephone: '+33, 555-123',
      email: 'ada@example.com',
      isFavorite: true,
      createdAt: DateTime.utc(2025, 1, 2),
    );

    final parsed = service.parse(service.export([contact]));

    expect(parsed.invalidRows, 0);
    final imported = parsed.contacts.single!;
    expect(imported.nom, contact.nom);
    expect(imported.prenom, contact.prenom);
    expect(imported.telephone, contact.telephone);
    expect(imported.email, contact.email);
    expect(imported.isFavorite, isTrue);
    expect(imported.createdAt, contact.createdAt);
  });

  test('CSV parser counts invalid rows and requires contact headers', () {
    final parsed = service.parse(
      'nom,prenom,telephone,email\nLovelace,Ada,555-123,\n,Grace,555-456,',
    );

    expect(parsed.invalidRows, 1);
    expect(parsed.contacts, hasLength(2));
    expect(parsed.contacts.first?.telephone, '555-123');
    expect(parsed.contacts.last, isNull);
    expect(
      () => service.parse('name,phone\nAda,555-123'),
      throwsA(isA<CsvHeaderException>()),
    );
  });
}
