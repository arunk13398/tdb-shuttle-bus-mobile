import 'en_us/en_us_translations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/cupertino.dart';

import 'es_us/es_us_translations.dart';

class AppLocalization {
  final Locale locale;

  AppLocalization(this.locale);

  static const Map<String, String> _mlIn = {
    'search': 'തിരയുക',
    'type_to_search...': 'തിരയാൻ ടൈപ്പ് ചെയ്യുക...',
    'please_select_option': 'ദയവായി ഒരു ഓപ്ഷൻ തിരഞ്ഞെടുക്കുക',
    'Select option': 'ഓപ്ഷൻ തിരഞ്ഞെടുക്കുക',
    'Search option': 'ഓപ്ഷൻ തിരയുക',
    'select_all': 'എല്ലാം തിരഞ്ഞെടുക്കുക',
    'No data found': 'വിവരങ്ങൾ ഒന്നും കണ്ടെത്തിയില്ല',
  };

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': enUs,
    'es': esUs,
    'ml': _mlIn,
  };

  static AppLocalization of(BuildContext context) {
    return Localizations.of<AppLocalization>(context, AppLocalization)!;
  }

  static List<String> languages() => _localizedValues.keys.toList();

  String getString(String key) =>
      _localizedValues[locale.languageCode]?[key] ?? key;
}

class AppLocalizationDelegate extends LocalizationsDelegate<AppLocalization> {
  const AppLocalizationDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalization.languages().contains(locale.languageCode);

  @override
  Future<AppLocalization> load(Locale locale) {
    return SynchronousFuture<AppLocalization>(AppLocalization(locale));
  }

  @override
  bool shouldReload(AppLocalizationDelegate old) => false;
}

extension LocalizationExtension on String {
  String tr(BuildContext context) =>
      AppLocalization.of(context).getString(this);
}
