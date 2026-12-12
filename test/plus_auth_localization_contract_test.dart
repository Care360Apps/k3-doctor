import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Plus authentication and entry controls have app-owned copy in every runtime locale', () {
    const root = 'lib/localization/language';
    Map<String, dynamic> catalog(String locale) =>
        jsonDecode(File('$root/$locale.json').readAsStringSync()) as Map<String, dynamic>;
    final english = catalog('en');
    const keys = <String>[
      'auth_tab_other_providers',
      'login_dont_have_account',
      'please_enter_email',
      'please_enter_password',
      'please_enter_valid_password',
      'register_all_ready_account',
      'register_birth_date_hint',
      'register_email_hint',
      'register_full_name',
      'register_heading',
      'register_phone_code_search',
      'register_phone_no',
      'register_select_gender_hint',
      'register_typing_search',
      'forgot_reset_button',
      'forgot_password_description',
      'plus_auth_doctor_role',
      'plus_auth_show_password',
      'plus_auth_hide_password',
      'plus_onboarding_skip',
      'plus_onboarding_continue',
      'plus_onboarding_get_started',
      'plus_onboarding_retry',
      'please_enter_valid_email',
    ];
    for (final locale in ['ha', 'ig', 'yo', 'fr', 'ar']) {
      final translated = catalog(locale);
      for (final key in keys) {
        expect(translated[key], isA<String>(), reason: '$locale: $key');
        expect((translated[key] as String).trim(), isNotEmpty, reason: '$locale: $key');
        expect(translated[key], isNot(english[key]), reason: '$locale: $key');
      }
      expect(translated['please_enter_valid_password'], contains(RegExp(r'[6٦]')), reason: locale);
    }
  });

  test('Plus sign-in and onboarding consume translated controls without touching submission', () {
    final signIn = File('lib/screens/auth/SignIn.dart').readAsStringSync();
    final entry = File('lib/brand/care360_entry.dart').readAsStringSync();
    for (final key in ['plus_auth_doctor_role', 'plus_auth_show_password', 'plus_auth_hide_password']) {
      expect(signIn, contains("'$key'"));
    }
    for (final key in ['plus_onboarding_skip', 'plus_onboarding_continue',
      'plus_onboarding_get_started', 'plus_onboarding_retry']) {
      expect(entry, contains("_copy('$key'"));
    }
    expect(signIn, contains('value.length < 6'));
    expect(signIn, contains('callApiForLogin()'));
    expect(entry, contains('await widget.onComplete()'));
  });
}
