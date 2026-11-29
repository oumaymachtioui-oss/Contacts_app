import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mon_repertoire/l10n/generated/app_localizations.dart';
import 'package:mon_repertoire/models/contact.dart';
import 'package:mon_repertoire/providers/app_locale.dart';
import 'package:mon_repertoire/providers/contacts_model.dart';
import 'package:mon_repertoire/screens/home_screen.dart';
import 'package:mon_repertoire/services/contact_repository.dart';
import 'package:mon_repertoire/widgets/contact_card.dart';
import 'package:provider/provider.dart';

class FakeContactRepository implements ContactRepository {
  List<Contact> contacts = const [];

  @override
  Future<Contact> ajouter(Contact contact) async {
    final savedContact = contact.copyWith(id: 1);
    contacts = [...contacts, savedContact];
    return savedContact;
  }

  @override
  Future<List<Contact>> lister() async => contacts;

  @override
  Future<Contact> modifier(Contact contact) async {
    contacts = contacts
        .map((item) => item.id == contact.id ? contact : item)
        .toList();
    return contact;
  }

  @override
  Future<void> supprimer(int id) async {
    contacts = contacts.where((contact) => contact.id != id).toList();
  }
}

Widget _localizedApp(Widget child) => MaterialApp(
  locale: const Locale('fr'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

void main() {
  test('contact JSON round trip preserves nullable email and id', () {
    const contact = Contact(
      id: 7,
      nom: 'Lovelace',
      prenom: 'Ada',
      telephone: '555-123',
    );

    expect(Contact.fromJson(contact.toJson()).toJson(), contact.toJson());
  });

  testWidgets('ContactCard displays name and phone', (tester) async {
    const contact = Contact(
      id: 1,
      nom: 'Lovelace',
      prenom: 'Ada',
      telephone: '555-123',
    );
    var callRequested = false;

    await tester.pumpWidget(
      _localizedApp(
        Scaffold(
          body: ContactCard(
            contact: contact,
            onTap: () {},
            onEdit: () {},
            onDelete: () {},
            onToggleFavorite: () {},
            onCall: () => callRequested = true,
          ),
        ),
      ),
    );

    expect(find.text('Ada Lovelace'), findsOneWidget);
    expect(find.textContaining('555-123'), findsOneWidget);
    await tester.tap(find.byTooltip('Appeler'));
    expect(callRequested, isTrue);
  });

  testWidgets('adding a contact opens its details from the home screen', (
    tester,
  ) async {
    final repository = FakeContactRepository();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AppLocale()),
          ChangeNotifierProvider(create: (_) => ContactsModel(repository)),
        ],
        child: _localizedApp(const HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Lovelace');
    await tester.enterText(find.byType(TextFormField).at(1), 'Ada');
    await tester.enterText(find.byType(TextFormField).at(2), '555-123');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(find.text('Ada Lovelace'), findsOneWidget);
    await tester.tap(find.text('Ada Lovelace'));
    await tester.pumpAndSettle();
    expect(find.text('Détails du contact'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('ContactsModel loads repository contacts', () async {
    final repository = FakeContactRepository();
    repository.contacts = const [
      Contact(id: 3, nom: 'Benali', prenom: 'Nadia', telephone: '0600000000'),
    ];
    final model = ContactsModel(repository);

    await model.load();

    expect(model.loading, isFalse);
    expect(model.error, isNull);
    expect(model.contacts, hasLength(1));
  });
}
