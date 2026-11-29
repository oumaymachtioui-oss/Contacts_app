import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'l10n/generated/app_localizations.dart';
import 'providers/app_locale.dart';
import 'providers/contacts_model.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/offline_first_contact_repository.dart';
import 'services/rest_repository.dart';
import 'services/sqlite_database_factory.dart';
import 'services/sqlite_repository.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureSqliteForPlatform();
  final apiClient = ApiClient();
  final database = await DatabaseHelper.instance.database;
  final contactRepository = OfflineFirstContactRepository(
    local: SqliteRepository(database, accountKey: apiClient.accountKey),
    remote: RestRepository(client: apiClient),
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppLocale()),
        ChangeNotifierProvider(create: (_) => ContactsModel(contactRepository)),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appLocale = context.watch<AppLocale>();
    return MaterialApp(
      title: 'Mon Répertoire',
      debugShowCheckedModeBanner: false,
      locale: appLocale.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      localeResolutionCallback: (locale, supportedLocales) {
        if (locale != null &&
            supportedLocales.any(
              (item) => item.languageCode == locale.languageCode,
            )) {
          return Locale(locale.languageCode);
        }
        return const Locale('fr');
      },
      theme: AppTheme.light,
      routes: {
        '/': (context) => const AuthenticationGate(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignUpScreen(),
        '/contacts': (context) => const HomeScreen(),
      },
    );
  }
}

class AuthenticationGate extends StatefulWidget {
  const AuthenticationGate({super.key});

  @override
  State<AuthenticationGate> createState() => _AuthenticationGateState();
}

class _AuthenticationGateState extends State<AuthenticationGate> {
  late final Future<bool> _hasSession = AuthService().hasSession();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _hasSession,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text(
                'Impossible de vérifier la session : ${snapshot.error}',
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return snapshot.data! ? const HomeScreen() : const LoginScreen();
      },
    );
  }
}
