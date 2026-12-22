import 'package:doctro/constant/common_function.dart';
import 'package:doctro/localization/localization_constant.dart';
import 'package:doctro/main.dart' show navigatorKey;
import 'package:dio/dio.dart' hide Headers;

class ServerError implements Exception {
  final int? _errorCode;
  final String _errorMessage;

  ServerError.withError({Object? error})
      : _errorCode = error is DioException ? error.response?.statusCode : null,
        _errorMessage = _message(error) {
    CommonFunction.toastMessage(_errorMessage);
  }

  int? getErrorCode() => _errorCode;
  String getErrorMessage() => _errorMessage;

  static String _message(Object? error) {
    final message = describe(error);
    return localizedOr(navigatorKey.currentContext, message.key, message.fallback);
  }

  /// A safe UI message depends only on the transport/status; response bodies,
  /// request URLs, headers and exception text may contain private information.
  static ({String key, String fallback}) describe(Object? error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.cancel:
          return (key: 'plus_error_cancelled', fallback: 'Request was cancelled.');
        case DioExceptionType.connectionError:
          return (key: 'plus_error_connection', fallback: 'Connection failed. Check your internet connection.');
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return (key: 'plus_error_timeout', fallback: 'The connection timed out. Check the request status before retrying.');
        case DioExceptionType.badCertificate:
          return (key: 'plus_error_secure_connection', fallback: 'Could not establish a secure connection.');
        default:
          final code = error.response?.statusCode;
          switch (code) {
            case 401:
              return (key: 'plus_error_access', fallback: 'Access was not accepted. Please sign in again.');
            case 403:
              return (key: 'plus_error_forbidden', fallback: 'You do not have permission to complete this request.');
            case 404:
              return (key: 'plus_error_not_found', fallback: 'The requested information was not found.');
            case 400:
            case 422:
              return (key: 'plus_error_validation', fallback: 'Please review the information you entered.');
            case 409:
              return (key: 'plus_error_conflict', fallback: 'The request could not be completed. Refresh and check the current status.');
            case 429:
              return (key: 'plus_error_rate_limit', fallback: 'Too many attempts. Please wait before trying again.');
            default:
              if (code != null && code >= 500) {
                return (key: 'plus_error_unavailable', fallback: 'The service is temporarily unavailable. Check the request status before retrying.');
              }
          }
      }
    }
    return (key: 'plus_error_generic', fallback: 'The request could not be completed. Check its status before trying again.');
  }
}
