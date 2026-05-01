import 'en_us.dart';
import 'hi_in.dart';
import 'te_in.dart';

// Current locale key — updated in-memory on every language change.
// The BlocBuilder on MaterialApp triggers a full widget tree rebuild,
// so all .tr usages automatically reflect the new language instantly.
String _currentLocaleKey = 'en_US';

void setAppLocale(String localeKey) {
  _currentLocaleKey = localeKey;
}

String getCurrentLocaleKey() => _currentLocaleKey;

class AppTranslations {
  static const Map<String, Map<String, String>> all = {
    'en_US': enUS,
    'hi_IN': hiIN,
    'te_IN': teIN,
  };
}

extension StringTr on String {
  String get tr =>
      AppTranslations.all[_currentLocaleKey]?[this] ??
      AppTranslations.all['en_US']?[this] ??
      this;
}
