import 'package:doctro/constant/preferences.dart';
import 'package:doctro/constant/app_string.dart';
import 'package:doctro/localization/care360_framework_locale_fallback.dart';
import 'package:doctro/localization/language_localization.dart';
import 'package:doctro/localization/localization_constant.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const labels = <String, List<String>>{
    'en': ['Information', 'Qualifications', 'Other'],
    'ha': ['Bayani', 'Cancantar aiki', 'Sauran bayanai'],
    'ig': ['Ozi', 'Asambodo', 'Ozi ndị ọzọ'],
    'yo': ['Àlàyé', 'Àwọn ìwé-ẹ̀rí', 'Àwọn àlàyé mìíràn'],
    'fr': ['Informations', 'Diplômes et titres', 'Autres informations'],
    'ar': ['المعلومات', 'المؤهلات', 'معلومات أخرى'],
  };

  testWidgets('Plus locale survives persisted round-trip and profile headings load', (tester) async {
    final locals = <String, Locale>{};
    await tester.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      final store = (await SharedPreferenceHelper.init())!;
      for (final code in labels.keys) {
        final selected = await setLocale(code);
        await store.reload();
        final reopened = await getLocale();
        expect(reopened, selected);
        expect(reopened.languageCode, code);
        locals[code] = reopened;
      }
    });

    for (final code in labels.keys) {
      await tester.pumpWidget(MaterialApp(
        locale: locals[code]!,
        supportedLocales: locals.values.toList(),
        localizationsDelegates: const [
          LanguageLocalization.delegate,
          Care360MaterialFallbackDelegate(),
          Care360WidgetsFallbackDelegate(),
          Care360CupertinoFallbackDelegate(),
        ],
        home: Scaffold(body: Builder(builder: (context) => Column(children: [
          Text(getTranslated(context, AppString.information)!),
          Text(getTranslated(context, AppString.qualifications)!),
          Text(getTranslated(context, AppString.other)!),
          Text(Directionality.of(context).name),
        ]))),
      ));
      await tester.pumpAndSettle();
      for (final label in labels[code]!) {
        expect(find.text(label), findsOneWidget, reason: code);
      }
      expect(find.text(code == 'ar' ? 'rtl' : 'ltr'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
