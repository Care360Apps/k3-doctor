import 'dart:io';

import 'package:doctro/constant/prefConstatnt.dart';
import 'package:doctro/constant/preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Legacy payment secrets are removed and cannot be persisted; public IDs remain', () async {
    const keys = [
      Preferences.payPal_sandbox_key,
      Preferences.stripeSecretKey,
      Preferences.paypal_secret_key,
    ];
    SharedPreferences.setMockInitialValues({
      for (final key in keys) key: 'SYNTHETIC_LEGACY_UNUSED_VALUE',
      Preferences.paypal_client_key: 'SYNTHETIC_PUBLIC_CLIENT_ID',
      Preferences.payStack_public_key: 'SYNTHETIC_PUBLIC_PAYSTACK',
      Preferences.stripPublicKey: 'SYNTHETIC_PUBLIC_STRIPE',
    });
    FlutterSecureStorage.setMockInitialValues({});
    final store = (await SharedPreferenceHelper.init())!;
    for (final key in keys) {
      expect(store.containsKey(key), isFalse);
      await expectLater(
        SharedPreferenceHelper.setString(key, 'SYNTHETIC_FORBIDDEN_VALUE'),
        throwsStateError,
      );
      expect(store.containsKey(key), isFalse);
    }
    expect(store.getString(Preferences.paypal_client_key), 'SYNTHETIC_PUBLIC_CLIENT_ID');
    expect(store.getString(Preferences.payStack_public_key), 'SYNTHETIC_PUBLIC_PAYSTACK');
    expect(store.getString(Preferences.stripPublicKey), 'SYNTHETIC_PUBLIC_STRIPE');
  });

  test('Plus payment settings never cache unused gateway secrets; PayPal stays server-mediated', () {
    for (final file in [
      'lib/main.dart',
      'lib/screens/auth/SignIn.dart',
      'lib/screens/home page/login_home.dart',
      'lib/screens/paymentScreen/PaymentGateway.dart',
    ]) {
      final source = File(file).readAsStringSync();
      expect(source, isNot(contains('paypalSandboxKey')), reason: file);
      expect(source, isNot(contains('setString(Preferences.payPal_sandbox_key')), reason: file);
    }
    final service = File('lib/screens/paymentScreen/paypal/paypal_services.dart').readAsStringSync();
    expect(service, contains('paypal/create_payment'));
    expect(service, contains('paypal/execute_payment'));
    expect(service, contains('RetroApi().dioData().post'));
  });
}
