import 'package:flutter/material.dart';

class AppLocale extends ChangeNotifier {
  Locale _locale = const Locale('fr');

  Locale get locale => _locale;
  bool get isFrench => _locale.languageCode == 'fr';

  void toggle() {
    _locale = isFrench ? const Locale('ar') : const Locale('fr');
    notifyListeners();
  }

  void setLocale(Locale locale) {
    if (!['fr', 'ar'].contains(locale.languageCode)) return;
    _locale = Locale(locale.languageCode);
    notifyListeners();
  }
}
