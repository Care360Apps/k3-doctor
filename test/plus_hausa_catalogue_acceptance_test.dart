import 'dart:convert';
import 'dart:io';
import 'package:doctro/localization/care360_framework_locale_fallback.dart';
import 'package:doctro/localization/language_localization.dart';
import 'package:doctro/localization/localization_constant.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const unchanged = <String>{
    // Existing product names and established prescription/card abbreviations.
    'payment_gateway_flutter_wave',
    'payment_gateway_pay_stack',
    'payment_gateway_paypal',
    'payment_gateway_razorpay',
    'payment_gateway_stripe',
    'pdf_medicine_afternoon',
    'pdf_medicine_morning',
    'pdf_medicine_night',
    'stripe_cvv',
  };

  test('Hausa catalogue covers every app-owned English catalogue key', () {
    Map<String, dynamic> read(String lang) => jsonDecode(
      File('lib/localization/language/$lang.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final en = read('en');
    for (final lang in ['ha', 'fr', 'ig', 'yo', 'ar']) {
      final translated = read(lang);
      expect(translated.keys.toSet().containsAll(en.keys), isTrue, reason: lang);
      for (final key in en.keys) {
        expect(translated[key], isA<String>(), reason: '$lang:$key');
        expect((translated[key] as String).trim(), isNotEmpty, reason: '$lang:$key');
      }
    }
    final ha = read('ha');
    expect(ha.keys.toSet(), en.keys.toSet());
    for (final key in en.keys) {
      expect(ha[key], isA<String>());
      expect((ha[key] as String).trim(), isNotEmpty);
      if (unchanged.contains(key)) {
        expect(ha[key], en[key], reason: key);
      } else {
        expect(ha[key], isNot(en[key]), reason: key);
      }
    }
  });

  testWidgets('Hausa payment and withdrawal feedback resolves from real assets',
      (tester) async {
    const english = Locale('en', 'US');
    const hausa = Locale('ha', 'NG');
    const keys = [
      'plus_payment_records_unverified',
      'plus_withdrawal_history_unavailable',
      'plus_withdrawal_submitted_notice',
      'plus_withdrawal_uncertain',
      'plus_finance_retry',
      'withdrawal_request',
    ];
    for (final locale in [english, hausa]) {
      await tester.pumpWidget(MaterialApp(
        locale: locale,
        supportedLocales: const [english, hausa],
        localizationsDelegates: const [
          LanguageLocalization.delegate,
          Care360MaterialFallbackDelegate(),
          Care360WidgetsFallbackDelegate(),
          Care360CupertinoFallbackDelegate(),
        ],
        home: Scaffold(body: Builder(
          builder: (context) => ListView(children: [
            for (final key in keys) Text(getTranslated(context, key)!),
          ]),
        )),
      ));
      await tester.pumpAndSettle();
      for (final label in locale == english
          ? [
              'Payment records could not be verified.',
              'Withdrawal history unavailable.',
              'Withdrawal request submitted. This does not mean it has been paid.',
              'Submission status is uncertain. Check request history before retrying.',
              'Retry',
              'Request Withdrawal',
            ]
          : [
              'Ba a iya tabbatar da bayanan biyan kuɗi ba.',
              'Ba a samu tarihin cire kuɗi ba.',
              'An miƙa buƙatar cire kuɗi. Wannan ba yana nufin an biya kuɗin ba.',
              'Ba a tabbatar da matsayin miƙa buƙatar ba. Duba tarihin buƙatunka kafin ka sake gwadawa.',
              'Sake gwadawa',
              'Nemi cire kuɗi',
            ]) {
        expect(find.text(label), findsOneWidget, reason: locale.languageCode);
      }
      expect(tester.takeException(), isNull);
    }
  });
}
