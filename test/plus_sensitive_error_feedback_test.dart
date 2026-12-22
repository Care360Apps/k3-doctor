import 'dart:io';

import 'package:dio/dio.dart';
import 'package:doctro/retrofit/server_error.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final req = RequestOptions(
    path: '/synthetic-only/PRIVATE_PATH',
    headers: {'Authorization': 'Bearer SYNTHETIC_PRIVATE_HEADER'},
  );

  test('Server errors never expose request metadata or response bodies', () {
    const expected = {
      400: 'plus_error_validation',
      401: 'plus_error_access',
      403: 'plus_error_forbidden',
      404: 'plus_error_not_found',
      409: 'plus_error_conflict',
      422: 'plus_error_validation',
      429: 'plus_error_rate_limit',
      500: 'plus_error_unavailable',
      503: 'plus_error_unavailable',
    };
    for (final item in expected.entries) {
      for (final body in <dynamic>[
        null,
        'SYNTHETIC_PRIVATE_BODY',
        {'msg': 'SYNTHETIC_PRIVATE_BODY', 'errors': {'email': ['SYNTHETIC_PRIVATE_BODY']}},
      ]) {
        final result = ServerError.describe(DioException(
          requestOptions: req,
          type: DioExceptionType.badResponse,
          response: Response(requestOptions: req, statusCode: item.key, data: body),
        ));
        expect(result.key, item.value);
        expect(result.fallback, isNot(contains('SYNTHETIC_PRIVATE')));
        expect(result.fallback, isNot(contains('PRIVATE_PATH')));
      }
    }
  });

  test('Missing response and unexpected exceptions remain safe', () {
    const expected = {
      DioExceptionType.connectionError: 'plus_error_connection',
      DioExceptionType.connectionTimeout: 'plus_error_timeout',
      DioExceptionType.receiveTimeout: 'plus_error_timeout',
      DioExceptionType.sendTimeout: 'plus_error_timeout',
      DioExceptionType.cancel: 'plus_error_cancelled',
      DioExceptionType.badCertificate: 'plus_error_secure_connection',
      DioExceptionType.unknown: 'plus_error_generic',
    };
    for (final item in expected.entries) {
      final result = ServerError.describe(DioException(
        requestOptions: req,
        type: item.key,
        error: 'SYNTHETIC_PRIVATE_EXCEPTION',
      ));
      expect(result.key, item.value);
      expect(result.fallback, isNot(contains('SYNTHETIC_PRIVATE')));
    }
    final unknown = ServerError.describe(StateError('SYNTHETIC_PRIVATE_EXCEPTION'));
    expect(unknown.key, 'plus_error_generic');
    expect(unknown.fallback, isNot(contains('SYNTHETIC_PRIVATE')));
  });

  test('Sensitive runtime diagnostic expressions do not recur in Plus source', () {
    final files = Directory('lib').listSync(recursive: true).whereType<File>()
      .where((file) => file.path.endsWith('.dart'));
    final prohibited = RegExp(r'(?:print|debugPrint)\s*\([^\n]*(?:\$error|\$stacktrace|\$\{user\?\.uid\}|\$currentUserId|\$newGroupId|OneSignal\.User\.pushSubscription\.id|\$duration|\$e\b|error\.response)');
    for (final file in files) {
      final source = file.readAsStringSync();
      expect(prohibited.hasMatch(source), isFalse, reason: file.path);
      expect(source, isNot(contains('OneSignal.Debug.setLogLevel(OSLogLevel.info)')), reason: file.path);
    }
    final settings = File('lib/screens/setting/Setting.dart').readAsStringSync();
    expect(settings, contains('ProfessionalAccountClosureRequestTile'));
    expect(settings, isNot(contains('deleteAccountRequest()')));
    expect(settings, isNot(contains('Fluttertoast.showToast(msg: e.toString())')));
  });
}
