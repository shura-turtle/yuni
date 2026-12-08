import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Lightweight persistent-connection client for the VPS Rust (Axum) sidecar.
///
/// Every method returns `null` on network/server failure so callers can fall
/// back transparently to Supabase.
class RustFastClient {
  RustFastClient._();
  static final RustFastClient instance = RustFastClient._();

  static const String baseUrl = String.fromEnvironment(
    'RUST_API_URL',
    defaultValue: 'http://77.216.187.115:8787',
  );

  final HttpClient _http = HttpClient()
    ..connectionTimeout = const Duration(seconds: 3)
    ..idleTimeout = const Duration(seconds: 30);

  Future<bool?> isUsernameAvailable(
    String cleanUsername, {
    String? excludeId,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/v1/username/available').replace(
        queryParameters: {
          'u': cleanUsername,
          if (excludeId != null && excludeId.isNotEmpty)
            'exclude_id': excludeId,
        },
      );
      final req = await _http.getUrl(uri).timeout(const Duration(seconds: 3));
      final resp = await req.close().timeout(const Duration(seconds: 3));
      if (resp.statusCode != 200) {
        await resp.drain<void>();
        return null;
      }
      final body = await utf8.decodeStream(resp);
      final map = jsonDecode(body) as Map<String, dynamic>;
      return map['available'] as bool?;
    } catch (_) {
      return null;
    }
  }

  Future<String?> uploadMedia(
    Uint8List bytes, {
    required String bucket,
    int maxDim = 960,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/v1/media/upload').replace(
        queryParameters: {
          'bucket': bucket,
          'max_dim': '$maxDim',
        },
      );
      final req = await _http.postUrl(uri).timeout(const Duration(seconds: 4));
      req.headers.contentType = ContentType.binary;
      req.add(bytes);
      final resp = await req.close().timeout(const Duration(seconds: 10));
      if (resp.statusCode != 200) {
        await resp.drain<void>();
        return null;
      }
      final body = await utf8.decodeStream(resp);
      final map = jsonDecode(body) as Map<String, dynamic>;
      final url = map['url'] as String?;
      return (url != null && url.isNotEmpty) ? url : null;
    } catch (_) {
      return null;
    }
  }
}
