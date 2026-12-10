import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../i18n/i18n.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => I18n.of(context).common.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      locale: supportedLocales.first,
      supportedLocales: supportedLocales,
      localizationsDelegates: localizationsDelegates,
      routerConfig: ModularApp.routerConfigOf(context),
    );
  }
}
