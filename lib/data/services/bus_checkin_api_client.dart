import 'dart:async';
import 'dart:convert';
import 'dart:io' show IOException;

import 'package:http/http.dart' as http;

import '../models/big_event_parts.dart' show asMap, mapList;
import '../models/bus_checkin.dart';
import 'api_auth.dart';

/// The bus check-in endpoints on `apps/api`. The server decides who may work
/// which bus; the app only asks.
abstract interface class BusCheckinApi {
  /// The big events and buses I may check people in on.
  Future<List<BusCheckinEvent>> fetchAccess();

  /// [busId]'s list on [leg] (`out` or `home`).
  Future<BusList> fetchBusList(String slug, String busId, String leg);

  /// Checks the holder of the member pass [code] in on [busId].
  Future<ScanAnswer> scan(
    String slug, {
    required String busId,
    required String leg,
    required String code,
  });

  /// Ticks [participantId] on by hand, or off again with [undo].
  Future<TickAnswer> tick(
    String slug, {
    required String busId,
    required String leg,
    required String participantId,
    bool undo = false,
  });
}

enum BusCheckinErrorKind {
  network,
  unauthorized,
  noAccess,
  notFound,
  rateLimited,
  notOnBus,
  invalid,
  notConfigured,
  server,
}

/// A bus check-in request that failed. It never carries a body or a header,
/// so it is safe to log.
class BusCheckinException implements Exception {
  const BusCheckinException(this.kind, {this.statusCode});

  final BusCheckinErrorKind kind;
  final int? statusCode;

  @override
  String toString() =>
      'BusCheckinException(${statusCode ?? '-'}, ${kind.name})';
}

class BusCheckinApiClient implements BusCheckinApi {
  BusCheckinApiClient({
    this._httpClient,
    ApiJwtProvider? jwtProvider,
    ApiJwtInvalidator? invalidateJwt,
  }) : _jwtProvider = jwtProvider ?? appwriteJwt,
       _invalidateJwt = invalidateJwt ?? clearAppwriteJwtCache;

  final http.Client? _httpClient;
  final ApiJwtProvider _jwtProvider;
  final ApiJwtInvalidator _invalidateJwt;

  static const Duration _timeout = Duration(seconds: 20);

  /// How long to wait for a token before giving up as a network failure.
  static const Duration _jwtTimeout = Duration(seconds: 8);
  static final RegExp _safeError = RegExp(r'^[a-z_]{1,40}$');

  @override
  Future<List<BusCheckinEvent>> fetchAccess() async {
    final body = await _request('GET', '/api/big-events/checkin');
    final events = body['events'];
    if (events is! List) throw _badBody();
    return [
      for (final event in mapList(events)) BusCheckinEvent.fromJson(event),
    ];
  }

  @override
  Future<BusList> fetchBusList(String slug, String busId, String leg) async {
    final body = await _request(
      'GET',
      '/api/big-events/checkin/${Uri.encodeComponent(slug)}'
          '/buses/${Uri.encodeComponent(busId)}',
      query: {'leg': _leg(leg)},
    );
    if (body['bus'] is! Map) throw _badBody();
    return BusList.fromJson(body);
  }

  @override
  Future<ScanAnswer> scan(
    String slug, {
    required String busId,
    required String leg,
    required String code,
  }) async {
    final body = await _request(
      'POST',
      '/api/big-events/checkin/${Uri.encodeComponent(slug)}/scan',
      json: {'busId': busId, 'leg': _leg(leg), 'code': code},
    );
    if (body['result'] is! String) throw _badBody();
    return ScanAnswer.fromJson(body);
  }

  @override
  Future<TickAnswer> tick(
    String slug, {
    required String busId,
    required String leg,
    required String participantId,
    bool undo = false,
  }) async {
    final body = await _request(
      'POST',
      '/api/big-events/checkin/${Uri.encodeComponent(slug)}/tick',
      json: {
        'busId': busId,
        'leg': _leg(leg),
        'participantId': participantId,
        if (undo) 'undo': true,
      },
    );
    if (body['person'] is! Map) throw _badBody();
    return TickAnswer.fromJson(asMap(body));
  }

  static String _leg(String leg) {
    if (leg != 'out' && leg != 'home') {
      throw ArgumentError.value(leg, 'leg', 'must be out or home');
    }
    return leg;
  }

  BusCheckinException _badBody() =>
      const BusCheckinException(BusCheckinErrorKind.server, statusCode: 502);

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, Object?>? json,
  }) async {
    final response = await _send(method, path, query, json);
    final status = response.statusCode;
    if (status >= 200 && status < 300) {
      final decoded = _decode(response);
      if (decoded is Map<String, dynamic>) return decoded;
      throw _badBody();
    }
    throw _failure(response);
  }

  /// Sends the request, and once more with a new token when the token that
  /// was sent is refused. A 401 never ends the session.
  Future<http.Response> _send(
    String method,
    String path,
    Map<String, String>? query,
    Map<String, Object?>? json,
  ) async {
    final client = _httpClient ?? http.Client();
    final shouldClose = _httpClient == null;
    try {
      final jwt = await _jwtProvider().timeout(_jwtTimeout);
      final response = await _sendOnce(client, method, path, query, json, jwt);
      if (response.statusCode != 401 || jwt == null) return response;
      _invalidateJwt();
      final fresh = await _jwtProvider().timeout(_jwtTimeout);
      return await _sendOnce(client, method, path, query, json, fresh);
    } on TimeoutException {
      throw const BusCheckinException(BusCheckinErrorKind.network);
    } on http.ClientException {
      throw const BusCheckinException(BusCheckinErrorKind.network);
    } on IOException {
      throw const BusCheckinException(BusCheckinErrorKind.network);
    } finally {
      if (shouldClose) client.close();
    }
  }

  Future<http.Response> _sendOnce(
    http.Client client,
    String method,
    String path,
    Map<String, String>? query,
    Map<String, Object?>? json,
    String? jwt,
  ) async {
    final request = http.Request(method, apiUri(path, query))
      ..headers.addAll({
        'accept': 'application/json',
        if (jwt != null) 'Authorization': 'Bearer $jwt',
      });
    if (json != null) {
      request.headers['content-type'] = 'application/json';
      request.body = jsonEncode(json);
    }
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

  BusCheckinException _failure(http.Response response) {
    final status = response.statusCode;
    final token = _token(response);
    final kind = switch ((status, token)) {
      (401, _) => BusCheckinErrorKind.unauthorized,
      (403, 'no_access') => BusCheckinErrorKind.noAccess,
      (404, _) => BusCheckinErrorKind.notFound,
      (429, _) => BusCheckinErrorKind.rateLimited,
      (400, 'not_on_bus') => BusCheckinErrorKind.notOnBus,
      (400, _) => BusCheckinErrorKind.invalid,
      (503, _) => BusCheckinErrorKind.notConfigured,
      _ => BusCheckinErrorKind.server,
    };
    return BusCheckinException(kind, statusCode: status);
  }
}
