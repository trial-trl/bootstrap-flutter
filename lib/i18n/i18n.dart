import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:i18next/i18next.dart' hide I18NextLocalizationDelegate;
import 'package:i18next/i18next.dart' as i18next
    show I18NextLocalizationDelegate;

export 'package:i18next/i18next.dart' hide I18NextLocalizationDelegate;

export 'generated/localizations.dart' show I18n;

/// The languages of the app: one folder per language in `localizations/`,
/// one JSON per namespace. The keys become the class `I18n`
/// (`yarn generate`): `I18n.of(context).note.title`.
const supportedLocales = [Locale('pt', 'BR')];

/// The translations out of a widget (a use case, an error message): the
/// instance loaded by the delegate.
abstract final class GlobalI18n {
  static late I18Next pure;

  static String t(
    String key, {
    int? count,
    Map<String, dynamic>? variables,
  }) =>
      pure.t(key, count: count, variables: variables);
}

class I18NextLocalizationDelegate extends i18next.I18NextLocalizationDelegate {
  I18NextLocalizationDelegate()
      : super(
          locales: supportedLocales,
          dataSource: AssetBundleLocalizationDataSource(
            bundlePath: 'localizations',
          ),
        );

  @override
  Future<I18Next> load(Locale locale) async =>
      GlobalI18n.pure = await super.load(locale);
}

/// The delegates of the app: the translations of `localizations/` and the
/// texts of the Material widgets in the same language.
final localizationsDelegates = <LocalizationsDelegate<dynamic>>[
  ...GlobalMaterialLocalizations.delegates,
  I18NextLocalizationDelegate(),
];
