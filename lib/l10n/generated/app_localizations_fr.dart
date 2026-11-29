// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Mon Répertoire';

  @override
  String get appSubtitle => 'Gérez vos contacts facilement';

  @override
  String get loginTitle => 'Connexion';

  @override
  String get signupTitle => 'Créer un compte';

  @override
  String get email => 'Email';

  @override
  String get emailRequired => 'Veuillez saisir votre email';

  @override
  String get invalidEmail => 'Email invalide';

  @override
  String get password => 'Mot de passe';

  @override
  String get passwordRequired => 'Veuillez saisir votre mot de passe';

  @override
  String get passwordMinLength => 'Minimum 6 caractères';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get cancel => 'Annuler';

  @override
  String get send => 'Envoyer';

  @override
  String get recoveryInstructions =>
      'Si ce compte existe, les instructions de récupération ont été préparées.';

  @override
  String get noAccount => 'Pas encore de compte ?';

  @override
  String get signUp => 'S\'inscrire';

  @override
  String get firstName => 'Prénom';

  @override
  String get firstNameRequired => 'Veuillez saisir votre prénom';

  @override
  String get lastName => 'Nom';

  @override
  String get lastNameRequired => 'Veuillez saisir votre nom';

  @override
  String get phone => 'Téléphone';

  @override
  String get phoneRequired => 'Veuillez saisir votre numéro de téléphone';

  @override
  String get confirmPassword => 'Confirmer le mot de passe';

  @override
  String get passwordsMismatch => 'Les mots de passe ne correspondent pas';

  @override
  String get alreadyAccount => 'Déjà un compte ? Se connecter';

  @override
  String welcomeNewAccount(String name) {
    return 'Bienvenue $name ! Compte créé.';
  }

  @override
  String registrationLoginFailed(String message) {
    return 'Compte créé, mais connexion automatique impossible : $message';
  }

  @override
  String get contactsHeading => 'Mon Répertoire';

  @override
  String get searchContacts => 'Rechercher un contact...';

  @override
  String contactsCount(int count) {
    return 'Mes contacts ($count)';
  }

  @override
  String get noContacts => 'Aucun contact trouvé';

  @override
  String get addContact => 'Ajouter un contact';

  @override
  String get editContact => 'Modifier un contact';

  @override
  String get selectPhoto => 'Ajouter une photo';

  @override
  String get removePhoto => 'Supprimer la photo';

  @override
  String get contactDetails => 'Détails du contact';

  @override
  String get save => 'Enregistrer';

  @override
  String get deleteContactTitle => 'Supprimer ce contact ?';

  @override
  String contactWillBeDeleted(String name) {
    return '$name sera supprimé.';
  }

  @override
  String get delete => 'Supprimer';

  @override
  String get edit => 'Modifier';

  @override
  String get viewDetails => 'Voir les détails';

  @override
  String get logout => 'Se déconnecter';

  @override
  String requiredField(String field) {
    return '$field obligatoire';
  }

  @override
  String get detailName => 'Nom';

  @override
  String get detailPhone => 'Téléphone';

  @override
  String get detailEmail => 'Email';

  @override
  String get favoritesOnly => 'Favoris uniquement';

  @override
  String get sortContacts => 'Trier les contacts';

  @override
  String get sortByName => 'Par nom';

  @override
  String get newestFirst => 'Ajoutés récemment';

  @override
  String get oldestFirst => 'Ajoutés anciennement';

  @override
  String get markFavorite => 'Ajouter aux favoris';

  @override
  String get removeFavorite => 'Retirer des favoris';

  @override
  String get offlineMode =>
      'Mode hors ligne : les modifications seront synchronisées au retour du réseau.';

  @override
  String pendingChanges(int count) {
    return '$count modification(s) en attente de synchronisation';
  }

  @override
  String contactAccessibleLabel(String name, String phone) {
    return '$name, téléphone $phone';
  }

  @override
  String get callContact => 'Appeler';

  @override
  String get smsContact => 'Envoyer un SMS';

  @override
  String get cannotOpenPhoneApp =>
      'Aucune application ne peut ouvrir cette action.';

  @override
  String get importCsv => 'Importer un CSV';

  @override
  String get exportCsv => 'Exporter en CSV';

  @override
  String get csvHeaderError =>
      'Le fichier CSV doit contenir les colonnes nom, prenom et telephone.';

  @override
  String csvImportSummary(int imported, int duplicates, int invalid) {
    return 'Importés : $imported · doublons ignorés : $duplicates · lignes invalides : $invalid';
  }

  @override
  String get csvExportSaved => 'Le fichier CSV a été exporté.';
}
