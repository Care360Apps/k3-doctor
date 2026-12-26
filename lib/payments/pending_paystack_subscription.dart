import 'dart:convert';

import '../model/Subscription.dart';

/// A single pending Paystack checkout, scoped by the screen's authenticated account.
/// No gateway credential or SDK access code is retained.
class PendingPaystackSubscription {
  PendingPaystackSubscription({
    required this.reference,
    required this.subscriptionId,
    required this.duration,
    this.submissionAttempted = false,
  }) {
    if (!RegExp(r'^[A-Za-z0-9._=-]{1,200}$').hasMatch(reference) ||
        subscriptionId <= 0 ||
        duration <= 0) {
      throw const FormatException('Invalid pending payment.');
    }
  }

  factory PendingPaystackSubscription.decode(String raw) {
    final json = jsonDecode(raw);
    if (json is! Map<String, dynamic> ||
        json['reference'] is! String ||
        json['subscriptionId'] is! int ||
        json['duration'] is! int ||
        json['submissionAttempted'] is! bool) {
      throw const FormatException('Invalid pending payment.');
    }
    return PendingPaystackSubscription(
      reference: json['reference'] as String,
      subscriptionId: json['subscriptionId'] as int,
      duration: json['duration'] as int,
      submissionAttempted: json['submissionAttempted'] as bool,
    );
  }

  final String reference;
  final int subscriptionId;
  final int duration;
  final bool submissionAttempted;

  String encode() => jsonEncode({
        'reference': reference,
        'subscriptionId': subscriptionId,
        'duration': duration,
        'submissionAttempted': submissionAttempted,
      });

  PendingPaystackSubscription markSubmissionAttempted() =>
      PendingPaystackSubscription(
        reference: reference,
        subscriptionId: subscriptionId,
        duration: duration,
        submissionAttempted: true,
      );

  bool isConfirmed(SubscriptionPlan? snapshot) => isVerifiedPaidSubscription(
        snapshot,
        subscriptionId: subscriptionId,
        duration: duration,
        paymentType: 'PAYSTACK',
        reference: reference,
      );
}

/// Only an authenticated readback of this exact active paid purchase can
/// activate the local dashboard. A transport-level success is not proof of payment.
bool isVerifiedPaidSubscription(
  SubscriptionPlan? snapshot, {
  required int subscriptionId,
  required int duration,
  required String paymentType,
  required String reference,
}) {
  final purchase = snapshot?.purchaseSubscription;
  return snapshot?.success == true &&
      reference.isNotEmpty &&
      purchase != null &&
      purchase.status == 1 &&
      purchase.paymentStatus == 1 &&
      purchase.subscriptionId == subscriptionId &&
      purchase.duration == duration &&
      purchase.paymentType?.toUpperCase() == paymentType.toUpperCase() &&
      purchase.paymentToken == reference;
}

/// These are the explicit non-success transaction results documented by the
/// pinned Paystack SDK. An exception, unknown status or mismatched successful
/// reference must retain the pending checkout.
bool isTerminalUnsuccessfulPaystackResult(String status) =>
    status == 'cancelled' || status == 'failed';
