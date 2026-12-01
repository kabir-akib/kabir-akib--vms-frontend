import 'dart:async';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';

/// Service for checking backend readiness and waking up sleeping instances.
class HealthService {
  final http.Client _client;
  final String _baseUrl;

  HealthService({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? AppConfig.baseUrl;

  /// Performs a single `GET /api/v1/health` check with the given [timeout].
  /// Returns `true` if the backend responds with a 2xx status code.
  Future<bool> checkHealth({
    Duration timeout = const Duration(seconds: 8),
  }) async {
    final uri = Uri.parse('$_baseUrl${AppConfig.healthEndpoint}');
    try {
      final response = await _client.get(
        uri,
        headers: const {'Accept': 'application/json'},
      ).timeout(timeout);
      return response.statusCode >= 200 && response.statusCode < 300;
    } on TimeoutException {
      return false;
    } on http.ClientException {
      return false;
    } catch (_) {
      return false;
    }
  }
}
