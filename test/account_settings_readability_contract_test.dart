import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
void main() {
  test('Account and profile interfaces preserve safe navigation and readable names', () {
    final settings = File('lib/screens/setting/Setting.dart').readAsStringSync();
    final profile = File('lib/screens/profile/profile.dart').readAsStringSync();
    expect(settings, contains('Account & preferences'));
    expect(profile, contains('AutofillHints.name'));
    expect(profile, contains('FocusScope.of(context).unfocus()'));
    expect(profile, contains('MaterialLocalizations.of(context).backButtonTooltip'));
    expect(profile, contains('overflow: TextOverflow.ellipsis')); 
  });
}
