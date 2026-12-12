import 'package:doctro/localization/language_localization.dart';
import 'package:flutter/widgets.dart';

const _weekdayKeys = {
  'monday': 'schedule_weekday_monday',
  'tuesday': 'schedule_weekday_tuesday',
  'wednesday': 'schedule_weekday_wednesday',
  'thursday': 'schedule_weekday_thursday',
  'friday': 'schedule_weekday_friday',
  'saturday': 'schedule_weekday_saturday',
  'sunday': 'schedule_weekday_sunday',
};

/// The API sends an English day name. Translate only its visible label;
/// leave the schedule record, IDs, and update payload untouched.
String scheduleWeekdayLabel(BuildContext context, String? dayIndex) {
  final day = dayIndex?.trim() ?? '';
  final key = _weekdayKeys[day.toLowerCase()];
  if (key == null) return day;
  return LanguageLocalization.of(context)?.getTranslateValue(key) ?? day;
}
