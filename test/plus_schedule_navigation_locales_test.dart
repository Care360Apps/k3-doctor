import 'package:doctro/localization/care360_framework_locale_fallback.dart';
import 'package:doctro/localization/language_localization.dart';
import 'package:doctro/localization/localization_constant.dart';
import 'package:doctro/localization/plus_navigation_labels.dart';
import 'package:doctro/screens/schedule/schedule_weekday_label.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const english = Locale('en', 'US');
  const french = Locale('fr', 'FR');
  const igbo = Locale('ig', 'NG');
  const yoruba = Locale('yo', 'NG');

  Widget labels(Locale locale) => MaterialApp(
        locale: locale,
        supportedLocales: const [english, french, igbo, yoruba],
        localizationsDelegates: const [
          LanguageLocalization.delegate,
          Care360MaterialFallbackDelegate(),
          Care360WidgetsFallbackDelegate(),
          Care360CupertinoFallbackDelegate(),
        ],
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                Text(getTranslated(context, 'schedule_end_time')!),
                Text(scheduleWeekdayLabel(context, ' Monday ')),
                Text(plusNavigationLabel(context, 'plus_training', 'Training')),
              ],
            ),
          ),
        ),
      );

  testWidgets('Plus uses the selected catalog on schedule and navigation',
      (tester) async {
    for (final entry in const {
      english: ['End Time', 'Monday', 'Training'],
      french: ['Heure de fin', 'Lundi', 'Formation'],
      igbo: ['Oge ngwụcha', 'Monday', 'Ọzụzụ'],
      yoruba: ['Àkókò ìparí', 'Monday', 'Ìdánilẹ́kọ̀ọ́'],
    }.entries) {
      await tester.pumpWidget(labels(entry.key));
      await tester.pumpAndSettle();
      for (final label in entry.value) {
        expect(find.text(label), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    }
  });
}
