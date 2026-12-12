import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Shared Care360 labels do not fall back to English', () {
    const folder = 'lib/localization/language';
    Map<String, dynamic> load(String locale) =>
        jsonDecode(File('$folder/$locale.json').readAsStringSync())
            as Map<String, dynamic>;
    final english = load('en');
    const sharedKeys = [
      'change_enter_new_password',
      'change_enter_new_password_hint',
      'change_old_password',
      'change_old_password_hint',
      'notification_view_all',
      'phone_enter_your_otp_code',
      'phone_resend_new_code',
      'please_enter_full_name',
      'please_enter_new_password',
      'please_enter_old_password',
      'please_enter_profile_valid_name',
      'please_enter_valid_name',
      'please_enter_valid_number',
      'please_select_gender',
      'profile_date_of_birth',
      'profile_date_of_birth_hint',
      'profile_gender',
      'view_all_payment',
    ];
    const extraKeys = <String, List<String>>{
      'ig': [
        'up_coming_appointment',
      ],
      'yo': [
        'up_coming_appointment',
      ],
    };
    for (final locale in ['ha', 'ig', 'yo', 'fr']) {
      final translated = load(locale);
      for (final key in [...sharedKeys, ...?extraKeys[locale]]) {
        expect(english[key], isA<String>(), reason: key);
        expect(translated[key], isA<String>(), reason: '$locale:$key');
        expect((translated[key] as String).trim(), isNotEmpty,
            reason: '$locale:$key');
        expect(translated[key], isNot(equals(english[key])),
            reason: '$locale:$key');
      }
    }
  });
}
