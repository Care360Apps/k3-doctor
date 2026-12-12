import 'dart:io';

import 'package:doctro/localization/care360_framework_locale_fallback.dart';
import 'package:doctro/localization/language_localization.dart';
import 'package:doctro/localization/plus_navigation_labels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const english = <String, String>{
    'drawer_payments': 'Payments',
    'drawer_withdrawal': 'Withdrawal',
    'drawer_canceled_appointment': 'Canceled',
    'chats': 'Chats',
    'drawer_review': 'Review',
    'drawer_callHistory': 'Call History',
    'drawer_notes': 'Notes',
    'upcoming_title': 'Upcoming Appointments',
    'plus_medical_practice': 'My medical practice',
    'plus_professional_services': 'Professional services',
    'plus_training': 'Training',
    'plus_nearby_care': 'Nearby Care',
  };
  const hausa = <String>[
    'Biyan kuɗi',
    'Cire kuɗi',
    'An soke',
    'Saƙonni',
    'Bita',
    'Tarihin kira',
    'Bayanai',
    'Alƙawura masu zuwa',
    'Aikin likitancina',
    'Ayyukan ƙwararru',
    'Horo',
    'Kula da lafiya a kusa',
  ];

  Widget labels(Locale locale) => MaterialApp(
    locale: locale,
    supportedLocales: const [Locale('en', 'US'), Locale('ha', 'NG')],
    localizationsDelegates: const [
      LanguageLocalization.delegate,
      Care360MaterialFallbackDelegate(),
      Care360WidgetsFallbackDelegate(),
      Care360CupertinoFallbackDelegate(),
    ],
    home: Scaffold(body: Builder(builder: (context) => Column(children: [
      for (final label in english.entries)
        Text(plusNavigationLabel(context, label.key, label.value)),
    ]))),
  );

  testWidgets('reported Plus labels switch from English to Hausa', (tester) async {
    await tester.pumpWidget(labels(const Locale('en', 'US')));
    await tester.pumpAndSettle();
    for (final label in english.values) {
      expect(find.text(label), findsOneWidget);
    }
    await tester.pumpWidget(labels(const Locale('ha', 'NG')));
    await tester.pumpAndSettle();
    for (final label in hausa) {
      expect(find.text(label), findsOneWidget);
    }
    for (final label in english.values) {
      expect(find.text(label), findsNothing);
    }
    expect(tester.takeException(), isNull);
  });

  test('translated labels wire into existing Plus routes without changing targets', () {
    final home = File('lib/screens/home page/login_home.dart').readAsStringSync();
    for (final key in [
      'plus_medical_practice', 'plus_professional_services',
      'plus_training', 'plus_nearby_care',
    ]) {
      expect(home, contains("plusNavigationLabel(context, '$key'"));
    }
    expect(home, contains('ProfessionalAvailabilityScreen()'));
    expect(home, contains("Navigator.pushNamed(context, 'Courses')"));
    expect(home, contains("Navigator.popAndPushNamed(context, 'withdrawal')"));
  });
}
