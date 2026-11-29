import 'package:flutter_test/flutter_test.dart';

import 'package:mon_repertoire/models/contact.dart';

void main() {
  test('timestamps without offsets from SQLite are interpreted as UTC', () {
    final contact = Contact.fromJson({
      'id': 1,
      'nom': 'Lovelace',
      'prenom': 'Ada',
      'telephone': '555-123',
      'created_at': '2025-01-02T03:04:05',
      'updated_at': '2025-01-02T03:04:05',
    });

    expect(contact.createdAt, DateTime.utc(2025, 1, 2, 3, 4, 5));
    expect(contact.updatedAt, DateTime.utc(2025, 1, 2, 3, 4, 5));
  });
}
