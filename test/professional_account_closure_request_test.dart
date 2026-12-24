import 'dart:async';
import 'dart:io';

import 'package:doctro/localization/care360_framework_locale_fallback.dart';
import 'package:doctro/localization/language_localization.dart';
import 'package:doctro/screens/setting/professional_account_closure_request.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const tileKey = Key('plus-account-deletion-link');
  const expectedUrl = 'https://medic.care360hms.com/account-deletion.html';

  Widget view(Future<bool> Function(Uri) opener, {Locale locale = const Locale('en', 'US')}) {
    return MaterialApp(
      locale: locale,
      supportedLocales: const [
        Locale('en', 'US'), Locale('ha', 'NG'), Locale('ig', 'NG'),
        Locale('yo', 'NG'), Locale('fr', 'FR'), Locale('ar', 'AE'),
      ],
      localizationsDelegates: const [
        LanguageLocalization.delegate,
        Care360MaterialFallbackDelegate(),
        Care360WidgetsFallbackDelegate(),
        Care360CupertinoFallbackDelegate(),
      ],
      home: Scaffold(body: ProfessionalAccountClosureRequestTile(openLink: opener)),
    );
  }

  test('Plus Settings provides the existing account deletion request page, not erase API', () {
    final settings = File('lib/screens/setting/Setting.dart').readAsStringSync();
    expect(settings, contains('ProfessionalAccountClosureRequestTile'));
    expect(settings, isNot(contains('deleteAccountRequest()')));
    expect(settings, isNot(contains('_callDeleteAccount')));
    expect(settings, isNot(contains('clearPrefSecurely')));
    final uri = ProfessionalAccountClosureRequestTile.requestPage;
    expect(uri.toString(), expectedUrl);
    expect(uri.scheme, 'https');
    expect(uri.hasQuery, isFalse);
    expect(uri.hasFragment, isFalse);
    expect(uri.userInfo, isEmpty);
    final source = File('lib/screens/setting/professional_account_closure_request.dart').readAsStringSync();
    expect(source, contains('LaunchMode.externalApplication'));
    expect(source, isNot(contains('mailto:')));
  });

  // Keep the asset bundle in one widget-test zone while switching the app
  // locale, matching the production language-switch flow. A separate test
  // zone can otherwise retain unresolved cached asset futures.
  testWidgets('Deletion link is user driven, guarded and localizes both failed launcher cases',
      (tester) async {
    final urls = <Uri>[];
    final completion = Completer<bool>();
    await tester.pumpWidget(view((uri) {
      urls.add(uri);
      return completion.future;
    }));
    await tester.pumpAndSettle();
    expect(urls, isEmpty);
    expect(find.text('Request account deletion'), findsOneWidget);
    expect(find.textContaining('does not submit a request or delete your account'), findsOneWidget);
    await tester.tap(find.byKey(tileKey));
    await tester.pump();
    expect(urls.map((uri) => uri.toString()), [expectedUrl]);
    expect(tester.widget<ListTile>(find.byKey(tileKey)).onTap, isNull);
    completion.complete(true);
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
    expect(tester.widget<ListTile>(find.byKey(tileKey)).onTap, isNotNull);

    // Both return-false and exception launch outcomes must show a safe,
    // localized, actionable fallback without claiming the request was sent.
    for (final throwsError in [false, true]) {
      urls.clear();
      await tester.pumpWidget(view((uri) async {
        urls.add(uri);
        if (throwsError) throw StateError('SYNTHETIC_PRIVATE_EXCEPTION');
        return false;
      }, locale: const Locale('ha', 'NG')));
      await tester.pumpAndSettle();
      expect(find.text('Nemi share asusu'), findsOneWidget);
      expect(urls, isEmpty);
      await tester.tap(find.byKey(tileKey));
      await tester.pumpAndSettle();
      expect(urls.map((uri) => uri.toString()), [expectedUrl]);
      final feedback = tester.widget<SelectableText>(find.byType(SelectableText));
      expect(feedback.data, contains('Ba a iya buɗe shafin buƙatar ba'));
      expect(feedback.data, contains(expectedUrl));
      expect(feedback.data, isNot(contains('SYNTHETIC_PRIVATE_EXCEPTION')));
      expect(tester.widget<ListTile>(find.byKey(tileKey)).onTap, isNotNull);
      ScaffoldMessenger.of(tester.element(find.byKey(tileKey))).hideCurrentSnackBar();
      await tester.pumpAndSettle();
    }
  });
}
