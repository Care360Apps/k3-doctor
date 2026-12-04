import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
void main() {
  test('Settings permissions use guarded confirmed actions', () {
    final code = File('lib/screens/setting/Setting.dart').readAsStringSync();
    expect(code, contains('!_callSettingKnown || _callSettingBusy ? null'));
    expect(code, contains('response.success == true'));
    expect(code, contains('isCallEnable = vCallData == 1'));
    expect(code, contains('_callSettingKnown = false'));
    expect(code, isNot(contains('isCallEnable = value;')));
  });
}
