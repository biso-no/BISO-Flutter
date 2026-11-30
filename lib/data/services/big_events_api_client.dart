import 'dart:async';
import 'dart:convert';
import 'dart:io' show IOException;

import 'package:http/http.dart' as http;

import '../models/big_event_parts.dart' show asMap;
import '../models/big_event_view.dart';
import 'api_auth.dart';

/// The big event endpoints on `apps/api`. The server decides who is on the
/// trip; the app only asks.
abstract interface class BigEventsApi {
  /// My visible big events, soonest first, named in [locale] (`no` or
  /// `en`; anything else is sent as `en`).
  Future<List<BigEventSummary>> fetchMine({required String locale});

  /// My trip view for [slug] in [locale] (`no` or `en`; anything else is
  /// sent as `en`).
  Future<BigEventView> fetchView(String slug, {required String locale});
}

enum BigEventsApiErrorKind {
  network,
  unauthorized,
  notFound,
  notParticipant,

  /// A 404 with no `error` token: the route is not there (old API).
  notDeployed,
  server,
}

/// A big events request that failed. It never carries a body or a header,
/// so it is safe to log.
class BigEventsApiException implements Exception {
  const BigEventsApiException(this.kind, {this.statusCode});

  final BigEventsApiErrorKind kind;
  final int? statusCode;

  @override
  String toString() =>
      'BigEventsApiException(${statusCode ?? '-'}, ${kind.name})';
}

class BigEventsApiClient implements BigEventsApi {
  BigEventsApiClient({
    this._httpClient,
    ApiJwtProvider? jwtProvider,
    ApiJwtInvalidator? invalidateJwt,
  }) : _jwtProvider = jwtProvider ?? appwriteJwt,
       _invalidateJwt = invalidateJwt ?? clearAppwriteJwtCache;

  final http.Client? _httpClient;
  final ApiJwtProvider _jwtProvider;
  final ApiJwtInvalidator _invalidateJwt;

  static const Duration _timeout = Duration(seconds: 20);

  /// How long to wait for a token. On a weak signal the screen already has a
  /// saved trip to show; it should not wait 20 s for a token first.
  static const Duration _jwtTimeout = Duration(seconds: 8);
  static final RegExp _safeError = RegExp(r'^[a-z_]{1,40}$');

  @override
  Future<List<BigEventSummary>> fetchMine({required String locale}) async {
    final body = await _get(
      '/api/big-events',
      query: {'locale': _locale(locale)},
    );
    final events = body['events'];
    if (events is! List) throw _badBody();
    return [
      for (final event in events)
        if (event is Map) BigEventSummary.fromJson(asMap(event)),
    ];
  }

  @override
  Future<BigEventView> fetchView(String slug, {required String locale}) async {
    final body = await _get(
      '/api/big-events/${Uri.encodeComponent(slug)}',
      query: {'locale': _locale(locale)},
    );
    final view = body['view'];
    if (view is! Map) throw _badBody();
    return BigEventView.fromJson(asMap(view));
  }

  static String _locale(String locale) => locale == 'no' ? 'no' : 'en';

  BigEventsApiException _badBody() => const BigEventsApiException(
    BigEventsApiErrorKind.server,
    statusCode: 502,
  );

  Future<Map<String, dynamic>> _get(
    String path, {
    Map<String, String>? query,
  }) async {
    final response = await _send(path, query);
    final status = response.statusCode;
    if (status >= 200 && status < 300) {
      final decoded = _decode(response);
      if (decoded is Map<String, dynamic>) return decoded;
      throw _badBody();
    }
    throw _failure(response);
  }

  /// Sends the request, and once more with a new token when the token that
  /// was sent is refused. A 401 never ends the session. A token that takes
  /// longer than [_jwtTimeout] is a network failure.
  Future<http.Response> _send(String path, Map<String, String>? query) async {
    final client = _httpClient ?? http.Client();
    final shouldClose = _httpClient == null;
    try {
      final jwt = await _jwtProvider().timeout(_jwtTimeout);
      final response = await _sendOnce(client, path, query, jwt);
      if (response.statusCode != 401 || jwt == null) return response;
      _invalidateJwt();
      final fresh = await _jwtProvider().timeout(_jwtTimeout);
      return await _sendOnce(client, path, query, fresh);
    } on TimeoutException {
      throw const BigEventsApiException(BigEventsApiErrorKind.network);
    } on http.ClientException {
      throw const BigEventsApiException(BigEventsApiErrorKind.network);
    } on IOException {
      throw const BigEventsApiException(BigEventsApiErrorKind.network);
    } finally {
      if (shouldClose) client.close();
    }
  }

  Future<http.Response> _sendOnce(
    http.Client client,
    String path,
    Map<String, String>? query,
    String? jwt,
  ) async {
    final request = http.Request('GET', apiUri(path, query))
      ..headers.addAll({
        'accept': 'application/json',
        if (jwt != null) 'Authorization': 'Bearer $jwt',
      });
    return http.Response.fromStream(
      await client.send(request).timeout(_timeout),
    ).timeout(_timeout);
  }

  Object? _decode(http.Response response) {
    try {
      return jsonDecode(response.body);
    } catch (_) {
      return null;
    }
  }

  /// The server's `error` token, when the body holds a valid one.
  String? _token(http.Response response) {
    final decoded = _decode(response);
    final value = decoded is Map ? decoded['error'] : null;
    return value is String && _safeError.hasMatch(value) ? value : null;
  }

  BigEventsApiException _failure(http.Response response) {
    final status = response.statusCode;
    final token = _token(response);
    final kind = switch ((status, token)) {
      (404, null) => BigEventsApiErrorKind.notDeployed,
      (404, 'not_found') => BigEventsApiErrorKind.notFound,
      (403, 'not_participant') => BigEventsApiErrorKind.notParticipant,
      (401, _) => BigEventsApiErrorKind.unauthorized,
      _ => BigEventsApiErrorKind.server,
    };
    return BigEventsApiException(kind, statusCode: status);
  }
}
