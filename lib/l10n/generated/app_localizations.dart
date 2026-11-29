import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mon Répertoire'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Gérez vos contacts facilement'**
  String get appSubtitle;

  /// No description provided for @loginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get loginTitle;

  /// No description provided for @signupTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get signupTitle;

  /// No description provided for @email.
  ///
  /// In fr, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @emailRequired.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez saisir votre email'**
  String get emailRequired;

  /// No description provided for @invalidEmail.
  ///
  /// In fr, this message translates to:
  /// **'Email invalide'**
  String get invalidEmail;

  /// No description provided for @password.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get password;

  /// No description provided for @passwordRequired.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez saisir votre mot de passe'**
  String get passwordRequired;

  /// No description provided for @passwordMinLength.
  ///
  /// In fr, this message translates to:
  /// **'Minimum 6 caractères'**
  String get passwordMinLength;

  /// No description provided for @forgotPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get forgotPassword;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @send.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get send;

  /// No description provided for @recoveryInstructions.
  ///
  /// In fr, this message translates to:
  /// **'Si ce compte existe, les instructions de récupération ont été préparées.'**
  String get recoveryInstructions;

  /// No description provided for @noAccount.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de compte ?'**
  String get noAccount;

  /// No description provided for @signUp.
  ///
  /// In fr, this message translates to:
  /// **'S\'inscrire'**
  String get signUp;

  /// No description provided for @firstName.
  ///
  /// In fr, this message translates to:
  /// **'Prénom'**
  String get firstName;

  /// No description provided for @firstNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez saisir votre prénom'**
  String get firstNameRequired;

  /// No description provided for @lastName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get lastName;

  /// No description provided for @lastNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez saisir votre nom'**
  String get lastNameRequired;

  /// No description provided for @phone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get phone;

  /// No description provided for @phoneRequired.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez saisir votre numéro de téléphone'**
  String get phoneRequired;

  /// No description provided for @confirmPassword.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get confirmPassword;

  /// No description provided for @passwordsMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas'**
  String get passwordsMismatch;

  /// No description provided for @alreadyAccount.
  ///
  /// In fr, this message translates to:
  /// **'Déjà un compte ? Se connecter'**
  String get alreadyAccount;

  /// No description provided for @welcomeNewAccount.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue {name} ! Compte créé.'**
  String welcomeNewAccount(String name);

  /// No description provided for @registrationLoginFailed.
  ///
  /// In fr, this message translates to:
  /// **'Compte créé, mais connexion automatique impossible : {message}'**
  String registrationLoginFailed(String message);

  /// No description provided for @contactsHeading.
  ///
  /// In fr, this message translates to:
  /// **'Mon Répertoire'**
  String get contactsHeading;

  /// No description provided for @searchContacts.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un contact...'**
  String get searchContacts;

  /// No description provided for @contactsCount.
  ///
  /// In fr, this message translates to:
  /// **'Mes contacts ({count})'**
  String contactsCount(int count);

  /// No description provided for @noContacts.
  ///
  /// In fr, this message translates to:
  /// **'Aucun contact trouvé'**
  String get noContacts;

  /// No description provided for @addContact.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un contact'**
  String get addContact;

  /// No description provided for @editContact.
  ///
  /// In fr, this message translates to:
  /// **'Modifier un contact'**
  String get editContact;

  /// No description provided for @selectPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une photo'**
  String get selectPhoto;

  /// No description provided for @removePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la photo'**
  String get removePhoto;

  /// No description provided for @contactDetails.
  ///
  /// In fr, this message translates to:
  /// **'Détails du contact'**
  String get contactDetails;

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @deleteContactTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ce contact ?'**
  String get deleteContactTitle;

  /// No description provided for @contactWillBeDeleted.
  ///
  /// In fr, this message translates to:
  /// **'{name} sera supprimé.'**
  String contactWillBeDeleted(String name);

  /// No description provided for @delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get edit;

  /// No description provided for @viewDetails.
  ///
  /// In fr, this message translates to:
  /// **'Voir les détails'**
  String get viewDetails;

  /// No description provided for @logout.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get logout;

  /// No description provided for @requiredField.
  ///
  /// In fr, this message translates to:
  /// **'{field} obligatoire'**
  String requiredField(String field);

  /// No description provided for @detailName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get detailName;

  /// No description provided for @detailPhone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get detailPhone;

  /// No description provided for @detailEmail.
  ///
  /// In fr, this message translates to:
  /// **'Email'**
  String get detailEmail;

  /// No description provided for @favoritesOnly.
  ///
  /// In fr, this message translates to:
  /// **'Favoris uniquement'**
  String get favoritesOnly;

  /// No description provided for @sortContacts.
  ///
  /// In fr, this message translates to:
  /// **'Trier les contacts'**
  String get sortContacts;

  /// No description provided for @sortByName.
  ///
  /// In fr, this message translates to:
  /// **'Par nom'**
  String get sortByName;

  /// No description provided for @newestFirst.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutés récemment'**
  String get newestFirst;

  /// No description provided for @oldestFirst.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutés anciennement'**
  String get oldestFirst;

  /// No description provided for @markFavorite.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter aux favoris'**
  String get markFavorite;

  /// No description provided for @removeFavorite.
  ///
  /// In fr, this message translates to:
  /// **'Retirer des favoris'**
  String get removeFavorite;

  /// No description provided for @offlineMode.
  ///
  /// In fr, this message translates to:
  /// **'Mode hors ligne : les modifications seront synchronisées au retour du réseau.'**
  String get offlineMode;

  /// No description provided for @pendingChanges.
  ///
  /// In fr, this message translates to:
  /// **'{count} modification(s) en attente de synchronisation'**
  String pendingChanges(int count);

  /// No description provided for @contactAccessibleLabel.
  ///
  /// In fr, this message translates to:
  /// **'{name}, téléphone {phone}'**
  String contactAccessibleLabel(String name, String phone);

  /// No description provided for @callContact.
  ///
  /// In fr, this message translates to:
  /// **'Appeler'**
  String get callContact;

  /// No description provided for @smsContact.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer un SMS'**
  String get smsContact;

  /// No description provided for @cannotOpenPhoneApp.
  ///
  /// In fr, this message translates to:
  /// **'Aucune application ne peut ouvrir cette action.'**
  String get cannotOpenPhoneApp;

  /// No description provided for @importCsv.
  ///
  /// In fr, this message translates to:
  /// **'Importer un CSV'**
  String get importCsv;

  /// No description provided for @exportCsv.
  ///
  /// In fr, this message translates to:
  /// **'Exporter en CSV'**
  String get exportCsv;

  /// No description provided for @csvHeaderError.
  ///
  /// In fr, this message translates to:
  /// **'Le fichier CSV doit contenir les colonnes nom, prenom et telephone.'**
  String get csvHeaderError;

  /// No description provided for @csvImportSummary.
  ///
  /// In fr, this message translates to:
  /// **'Importés : {imported} · doublons ignorés : {duplicates} · lignes invalides : {invalid}'**
  String csvImportSummary(int imported, int duplicates, int invalid);

  /// No description provided for @csvExportSaved.
  ///
  /// In fr, this message translates to:
  /// **'Le fichier CSV a été exporté.'**
  String get csvExportSaved;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
