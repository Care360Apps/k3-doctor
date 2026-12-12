import 'dart:io';

import 'package:doctro/constant/app_string.dart';
import 'package:doctro/localization/care360_framework_locale_fallback.dart';
import 'package:doctro/localization/language_localization.dart';
import 'package:doctro/localization/localization_constant.dart';
import 'package:doctro/screens/schedule/schedule_weekday_label.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const rawDays = <String?>[
    ' Monday ', 'Tuesday', 'WEDNESDAY', 'Thursday',
    'Friday', 'Saturday', 'Sunday', 'Unlisted day', null,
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
    home: Scaffold(body: Builder(
      builder: (context) => Column(children: [
        Text(getTranslated(context, AppString.schedule_heading)!),
        Text(getTranslated(context, AppString.schedule_time_slot)!),
        Text(getTranslated(context, AppString.schedule_status)!),
        for (final day in rawDays) Text(scheduleWeekdayLabel(context, day)),
      ]),
    )),
  );

  testWidgets('Plus schedule shows live English and Hausa labels for the same API names',
      (tester) async {
    await tester.pumpWidget(labels(const Locale('en', 'US')));
    await tester.pumpAndSettle();
    for (final label in [
      'Doctor Schedule', 'Time Slots', 'Status', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
    ]) {
      expect(find.text(label), findsOneWidget);
    }

    await tester.pumpWidget(labels(const Locale('ha', 'NG')));
    await tester.pumpAndSettle();
    for (final label in [
      'Jadawalin likita', 'Lokutan aiki', 'Matsayi', 'Litinin', 'Talata', 'Laraba', 'Alhamis', 'Jumma’a', 'Asabar', 'Lahadi', 'Unlisted day',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('Monday'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('Schedule route uses the localized label and keeps saving by row ID', () {
    final screen = File('lib/screens/schedule/ScheduleTimings.dart').readAsStringSync();
    expect(screen, contains('scheduleWeekdayLabel(context, workingReq[index].dayIndex)'));
    final update = screen.split('Future<BaseModel<UpdateTiming>> updateHours() async {').last;
    expect(update, contains('"id": id.toString()'));
    expect(update, contains('"period_list": hours'));
    expect(update, isNot(contains('scheduleWeekdayLabel(')));
  });
}
