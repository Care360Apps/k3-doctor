import 'dart:async';

import 'package:doctro/localization/care360_framework_locale_fallback.dart';
import 'package:doctro/localization/language_localization.dart';
import 'package:doctro/model/course_model.dart';
import 'package:doctro/trains/trains_catalogue.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('French training catalogue announces loading and shows retry',
      (tester) async {
    final pending = Completer<List<CourseData>>();
    const french = Locale('fr', 'FR');
    await tester.pumpWidget(MaterialApp(
      locale: french,
      supportedLocales: const [french],
      localizationsDelegates: const [
        LanguageLocalization.delegate,
        Care360MaterialFallbackDelegate(),
        Care360WidgetsFallbackDelegate(),
        Care360CupertinoFallbackDelegate(),
      ],
      home: TrainsCatalogue(loader: () => pending.future),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byTooltip('Actualiser les cours'), findsOneWidget);
    expect(
      tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      ).semanticsLabel,
      'Chargement des cours',
    );
    pending.completeError(StateError('synthetic offline error'));
    await tester.pumpAndSettle();
    expect(find.text('Réessayer'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });
}
