import '../models/contact.dart';

abstract interface class ContactRepository {
  Future<List<Contact>> lister();

  Future<Contact> ajouter(Contact contact);

  Future<Contact> modifier(Contact contact);

  Future<void> supprimer(int id);
}
