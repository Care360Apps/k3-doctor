import 'dart:io';

import 'package:doctro/model/Subscription.dart';
import 'package:doctro/payments/pending_paystack_subscription.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final pending = PendingPaystackSubscription(
    reference: 'synthetic-reference',
    subscriptionId: 4,
    duration: 3,
  );

  SubscriptionPlan snapshot({
    bool success = true,
    int status = 1,
    int paid = 1,
    int plan = 4,
    int duration = 3,
    String type = 'PayStack',
    String reference = 'synthetic-reference',
  }) =>
      SubscriptionPlan(
        success: success,
        purchaseSubscription: PurchaseSubsciptionModel(
          status: status,
          paymentStatus: paid,
          subscriptionId: plan,
          duration: duration,
          paymentType: type,
          paymentToken: reference,
        ),
      );

  test('only the exact active paid subscription is confirmed', () {
    expect(pending.isConfirmed(snapshot()), isTrue);
    for (final candidate in [
      snapshot(success: false),
      snapshot(status: 0),
      snapshot(paid: 0),
      snapshot(plan: 5),
      snapshot(duration: 6),
      snapshot(type: 'COD'),
      snapshot(reference: 'previous-paid-plan'),
      SubscriptionPlan(success: true),
      null,
    ]) {
      expect(pending.isConfirmed(candidate), isFalse);
    }
  });

  test('pending receipt and submission uncertainty survive serialization', () {
    final restored = PendingPaystackSubscription.decode(pending.encode());
    expect(restored.submissionAttempted, isFalse);
    final attempted = PendingPaystackSubscription.decode(
      restored.markSubmissionAttempted().encode(),
    );
    expect(attempted.submissionAttempted, isTrue);
    expect(attempted.subscriptionId, 4);
    expect(attempted.duration, 3);
    expect(attempted.isConfirmed(snapshot()), isTrue);
  });

  test('malformed or ambiguous stored checkout fails closed', () {
    for (final raw in [
      '{}',
      '{"reference":"invalid reference","subscriptionId":4,"duration":3,"submissionAttempted":false}',
      '{"reference":"synthetic","subscriptionId":0,"duration":3,"submissionAttempted":false}',
      '{"reference":"synthetic","subscriptionId":4,"duration":0,"submissionAttempted":false}',
      '{"reference":"synthetic","subscriptionId":4,"duration":3}',
    ]) {
      expect(() => PendingPaystackSubscription.decode(raw), throwsFormatException);
    }
  });

  test('only documented cancelled or failed SDK responses are terminal', () {
    expect(isTerminalUnsuccessfulPaystackResult('cancelled'), isTrue);
    expect(isTerminalUnsuccessfulPaystackResult('failed'), isTrue);
    for (final status in ['', 'success', 'pending', 'unknown']) {
      expect(isTerminalUnsuccessfulPaystackResult(status), isFalse);
    }
  });
  test('screen writes intent before SDK launch and submission before request', () {
    final screen = File('lib/screens/paymentScreen/PaymentGateway.dart').readAsStringSync();
    final start = screen.indexOf('Future<void> payStackFunction()');
    final end = screen.indexOf('Future<Care360PaystackSession?> _createPaystackSession', start);
    final flow = screen.substring(start, end);
    expect(flow.indexOf('if (_paystackSubmitting || _subscriptionSubmitting'), greaterThanOrEqualTo(0));
    expect(flow.indexOf('_pendingStorage.write(key: key, value: pending.encode())'),
        lessThan(flow.indexOf('_paystack.launch(session.accessCode)')));
    expect(flow, contains('await _settlePaystack(key, pending)'));
    expect(flow, isNot(contains('purchaseSubscriptions()')));
    final settleStart = screen.indexOf('Future<void> _settlePaystack(');
    final settle = screen.substring(settleStart, start);
    expect(settle, contains('!pending.submissionAttempted'));
    expect(settle.indexOf('_pendingStorage.write(key: key, value: attempted.encode())'),
        lessThan(settle.indexOf('purchaseSubscriptionRequest')));
    expect(settle.lastIndexOf('_readConfirmedPaystack(key, attempted)'),
        greaterThan(settle.indexOf('purchaseSubscriptionRequest')));
    expect(settle, contains('if (confirmed)'));
    expect(settle, contains('await _activateVerifiedSubscription()'));
  });
}
