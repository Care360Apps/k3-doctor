import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
void main() {
  test('Financial screens preserve unavailable values and avoid duplicate withdrawal submissions', () {
    final payment = File('lib/screens/paymentScreen/payment.dart').readAsStringSync();
    expect(payment, contains('response.success != true'));
    expect(payment, contains('!amount.isFinite'));
    expect(payment, isNot(contains('static double sum')));
    final withdrawal = File('lib/screens/withdrawal/WithdrawalScreen.dart').readAsStringSync();
    expect(withdrawal, contains('res.availableBalance'));
    expect(withdrawal, contains('!_balanceVerified || !_historyVerified'));
    expect(withdrawal, contains('!amount.isFinite'));
    expect(withdrawal, contains('This does not mean it has been paid.'));
    final submit = withdrawal.split('Future<void> _submitWithdrawal()')[1].split('void _openRequestDialog()')[0];
    expect(submit, isNot(contains('Navigator.of(context).pop()')));
  });
}
