import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import '../constants/app_constants.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException({required this.message, this.statusCode});

  @override
  String toString() => 'ApiException: $message (status: $statusCode)';
}

/// API client for Google Apps Script Web App.
///
/// Apps Script redirects every request to a different subdomain.
/// POST bodies are silently dropped during that redirect (HTTP spec).
/// The reliable fix: use GET for ALL requests, encoding every payload
/// as query parameters. The Apps Script reads them from e.parameter.
class ApiClient {
  static ApiClient? _instance;
  final Logger _logger = Logger();

  ApiClient._internal();

  factory ApiClient() {
    _instance ??= ApiClient._internal();
    return _instance!;
  }

  /// Send any action to Apps Script via GET + query params.
  /// Works for both reads (getDashboard) and writes (addParcel, deleteParcel).
  Future<Map<String, dynamic>> call(
    String action, {
    Map<String, dynamic>? data,
  }) async {
    final params = <String, String>{'action': action};

    // Flatten data into query params.
    // Complex values (lists, maps) are JSON-encoded.
    if (data != null) {
      data.forEach((key, value) {
        if (value == null) return;
        if (value is String) {
          params[key] = value;
        } else if (value is num || value is bool) {
          params[key] = value.toString();
        } else {
          params[key] = jsonEncode(value);
        }
      });
    }

    final uri = Uri.parse(AppConstants.appsScriptBaseUrl)
        .replace(queryParameters: params);

    _logger.d('REQUEST: GET $uri');

    try {
      final response = await http.get(uri).timeout(
        const Duration(seconds: AppConstants.requestTimeoutSeconds),
      );

      _logger.d('RESPONSE: ${response.statusCode} — ${response.body.substring(0, response.body.length.clamp(0, 200))}');

      if (response.statusCode >= 400) {
        throw ApiException(
          message: 'Server error ${response.statusCode}',
          statusCode: response.statusCode,
        );
      }

      return _parseBody(response.body, response.statusCode);
    } on ApiException {
      rethrow;
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('NetworkException')) {
        throw ApiException(message: 'No internet connection.');
      }
      if (e.toString().contains('TimeoutException')) {
        throw ApiException(message: 'Request timed out. Check your connection.');
      }
      throw ApiException(message: 'Network error: $e');
    }
  }

  Map<String, dynamic> _parseBody(String body, int? statusCode) {
    if (body.trim().isEmpty) {
      throw ApiException(
        message: 'Empty response from server.',
        statusCode: statusCode,
      );
    }

    // Apps Script may redirect to a Google login/error HTML page
    if (body.trimLeft().startsWith('<')) {
      throw ApiException(
        message:
            'Apps Script returned HTML instead of JSON. '
            'Make sure the Web App is deployed with access set to "Anyone".',
        statusCode: statusCode,
      );
    }

    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        // Unwrap { success: true, data: {...} } envelope
        if (decoded.containsKey('data') && decoded['data'] is Map) {
          return decoded['data'] as Map<String, dynamic>;
        }
        return decoded;
      }
      return {'result': decoded};
    } catch (_) {
      throw ApiException(
        message: 'Could not parse server response.',
        statusCode: statusCode,
      );
    }
  }

  // ─── Convenience wrappers ─────────────────────────────────────────────────

  /// Read operations (getDashboard, getParcels, getHistory, …)
  Future<Map<String, dynamic>> get(
    String action, {
    Map<String, dynamic>? params,
  }) =>
      call(action, data: params);

  /// Write operations (addParcel, updateParcel, deleteParcel, …)
  /// Sent as GET because POST bodies are lost during Apps Script redirects.
  Future<Map<String, dynamic>> post(
    String action, {
    Map<String, dynamic>? data,
  }) =>
      call(action, data: data);
}
