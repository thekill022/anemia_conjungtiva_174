import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:final_ucp/core/constants/api_config.dart';
import 'package:final_ucp/core/errors/exceptions.dart';

class ApiClient {
  final http.Client client;
  String? _authToken;

  ApiClient(this.client);

  void setAuthToken(String token) {
    _authToken = token;
  }

  void clearAuthToken() {
    _authToken = null;
  }

  Map<String, String> get _headers {
    final headers = {'Content-Type': 'application/json'};
    if (_authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    return headers;
  }

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Duration? timeout,
    bool retryable = true,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path').replace(
      queryParameters: queryParameters?.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
    );

    return _executeRequest(
      () => client.get(uri, headers: _headers),
      timeout: timeout ?? ApiConfig.defaultTimeout,
      retryable: retryable,
    );
  }

  Future<T> post<T>(
    String path, {
    dynamic body,
    Duration? timeout,
    bool retryable = false,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');

    return _executeRequest(
      () => client.post(uri, headers: _headers, body: jsonEncode(body)),
      timeout: timeout ?? ApiConfig.defaultTimeout,
      retryable: retryable,
    );
  }

  Future<T> put<T>(
    String path, {
    dynamic body,
    Duration? timeout,
    bool retryable = false,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');

    return _executeRequest(
      () => client.put(uri, headers: _headers, body: jsonEncode(body)),
      timeout: timeout ?? ApiConfig.defaultTimeout,
      retryable: retryable,
    );
  }

  Future<T> delete<T>(
    String path, {
    Duration? timeout,
    bool retryable = false,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');

    return _executeRequest(
      () => client.delete(uri, headers: _headers),
      timeout: timeout ?? ApiConfig.defaultTimeout,
      retryable: retryable,
    );
  }

  Future<T> _executeRequest<T>(
    Future<http.Response> Function() requestFn, {
    required Duration timeout,
    required bool retryable,
  }) async {
    int attempt = 0;
    Duration delay = RetryConfig.initialDelay;

    while (true) {
      try {
        final response = await requestFn().timeout(timeout);
        return _handleResponse<T>(response);
      } on TimeoutException {
        final exception = const ApiTimeoutException(
          'Request timeout. Silakan coba lagi.',
        );
        if (!_shouldRetry(retryable, attempt, exception)) {
          throw exception;
        }
        await Future.delayed(delay);
        delay = _nextDelay(delay);
        attempt++;
      } on SocketException catch (e) {
        final exception = NetworkException(
          'Tidak dapat terhubung ke server: ${e.message}',
        );
        if (!_shouldRetry(retryable, attempt, exception)) {
          throw exception;
        }
        await Future.delayed(delay);
        delay = _nextDelay(delay);
        attempt++;
      } on http.ClientException catch (e) {
        final exception = NetworkException(
          'Terjadi kesalahan jaringan: ${e.message}',
        );
        if (!_shouldRetry(retryable, attempt, exception)) {
          throw exception;
        }
        await Future.delayed(delay);
        delay = _nextDelay(delay);
        attempt++;
      } catch (e) {
        rethrow;
      }
    }
  }

  bool _shouldRetry(bool retryable, int attempt, Exception exception) {
    if (!retryable || attempt >= RetryConfig.maxRetries) {
      return false;
    }

    return exception is ApiTimeoutException ||
        exception is NetworkException ||
        (exception is ServerException && exception.statusCode >= 500) ||
        (exception is ServerException && exception.statusCode == 429);
  }

  Duration _nextDelay(Duration currentDelay) {
    return Duration(
      milliseconds:
          (currentDelay.inMilliseconds * RetryConfig.backoffMultiplier).round(),
    );
  }

  T _handleResponse<T>(http.Response response) {
    final statusCode = response.statusCode;

    if (statusCode >= 200 && statusCode < 300) {
      try {
        final jsonResponse = jsonDecode(response.body);
        if (jsonResponse is Map<String, dynamic>) {
          if (jsonResponse['success'] == true && jsonResponse['data'] != null) {
            return jsonResponse['data'] as T;
          }
          return jsonResponse as T;
        }
        return jsonResponse as T;
      } catch (e) {
        return response.body as T;
      }
    } else if (statusCode >= 400 && statusCode < 500) {
      throw ServerException(_extractErrorMessage(response.body), statusCode);
    } else {
      throw ServerException('Server error', statusCode);
    }
  }

  String _extractErrorMessage(String body) {
    try {
      final json = jsonDecode(body);
      if (json is Map<String, dynamic>) {
        final message = json['message'];
        if (message is List) {
          return message.map((item) => item.toString()).join('\n');
        }

        final text = message?.toString() ?? 'Request failed';
        if (text.toLowerCase() == 'invalid credentials') {
          return 'Email atau password salah';
        }

        return text;
      }
      return 'Request failed';
    } catch (e) {
      return 'Request failed with status code';
    }
  }
}
