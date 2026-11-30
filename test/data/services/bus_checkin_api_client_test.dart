import 'dart:async';
import 'dart:convert';

import 'package:biso/data/models/bus_checkin.dart';
import 'package:biso/data/services/bus_checkin_api_client.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response json(Object body, int status) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

Map<String, dynamic> personJson({
  bool checkedIn = false,
  bool rodeOut = false,
}) => {
  'participantId': 'p1',
  'name': 'Ada Lovelace',
  'phone': '+4799999999',
  'checkedIn': checkedIn,
  'at': checkedIn ? '2027-01-24T08:00:00.000Z' : null,
  'method': checkedIn ? 'manual' : null,
  'rodeOut': rodeOut,
};

Matcher failsWith(BusCheckinErrorKind kind) =>
    throwsA(isA<BusCheckinException>().having((e) => e.kind, 'kind', kind));

void main() {
  late List<http.Request> sent;

  BusCheckinApiClient clientWith(
    FutureOr<http.Response> Function(http.Request request) respond, {
    Future<String?> Function()? jwt,
    void Function()? invalidate,
  }) {
    sent = [];
    return BusCheckinApiClient(
      httpClient: MockClient((request) async {
        sent.add(request);
        return respond(request);
      }),
      jwtProvider: jwt ?? () async => 'jwt-1',
      invalidateJwt: invalidate ?? () {},
    );
  }

  test('parses access, list, scan and tick', () async {
    var client = clientWith(
      (_) => json({
        'events': [
          {
            'slug': 'wg-2027',
            'name': 'WG 2027',
            'legs': ['out', 'home'],
            'buses': [
              {
                'id': 'b1',
                'name': 'Buss 1',
                'campusId': 'oslo',
                'outDepartsAt': '2027-01-24T06:00:00.000Z',
                'homeDepartsAt': null,
              },
            ],
          },
        ],
      }, 200),
    );
    final events = await client.fetchAccess(locale: 'en');
    expect(sent.single.method, 'GET');
    expect(sent.single.url.path, endsWith('/api/big-events/checkin'));
    expect(events.single.slug, 'wg-2027');
    expect(events.single.buses.single.name, 'Buss 1');
    expect(events.single.buses.single.campusId, 'oslo');
    expect(
      events.single.buses.single.outDepartsAt,
      DateTime.utc(2027, 1, 24, 6),
    );
    expect(events.single.buses.single.homeDepartsAt, isNull);

    client = clientWith(
      (_) => json({
        'bus': {
          'id': 'b1',
          'name': 'Buss 1',
          'leg': 'home',
          'departsAt': '2027-01-27T12:00:00.000Z',
        },
        'onBoard': 1,
        'total': 2,
        'people': [personJson(rodeOut: true), personJson(checkedIn: true)],
      }, 200),
    );
    final list = await client.fetchBusList(
      'wg-2027',
      'b1',
      'home',
      locale: 'en',
    );
    expect(
      sent.single.url.toString(),
      endsWith('/api/big-events/checkin/wg-2027/buses/b1?leg=home&locale=en'),
    );
    expect(list.onBoard, 1);
    expect(list.total, 2);
    expect(list.leg, 'home');
    expect(list.people.first.rodeOut, isTrue);
    expect(list.people.first.phone, '+4799999999');
    expect(list.people.last.checkedIn, isTrue);
    expect(list.people.last.method, BusCheckinMethod.manual);
    expect(list.people.last.at, DateTime.utc(2027, 1, 24, 8));

    client = clientWith(
      (_) => json({
        'result': 'wrong_bus',
        'name': 'Ada Lovelace',
        'busName': 'Buss 2',
        'onBoard': 3,
        'total': 9,
      }, 200),
    );
    final scan = await client.scan(
      'wg-2027',
      busId: 'b1',
      leg: 'out',
      code: 'c',
      locale: 'en',
    );
    expect(scan.result, ScanResult.wrongBus);
    expect(scan.name, 'Ada Lovelace');
    expect(scan.busName, 'Buss 2');
    expect(scan.at, isNull);
    expect(scan.onBoard, 3);

    client = clientWith(
      (_) => json({
        'person': personJson(checkedIn: true),
        'onBoard': 4,
        'total': 9,
      }, 200),
    );
    final tick = await client.tick(
      'wg-2027',
      busId: 'b1',
      leg: 'out',
      participantId: 'p1',
      locale: 'en',
    );
    expect(tick.person.checkedIn, isTrue);
    expect(tick.onBoard, 4);
    expect(tick.total, 9);
  });

  test('asks in the app language on every call: no, else en', () async {
    final client = clientWith(
      (request) => switch (request.url.pathSegments.last) {
        'checkin' => json({'events': <Object>[]}, 200),
        'scan' => json({'result': 'ok', 'onBoard': 1, 'total': 2}, 200),
        'tick' => json({'person': personJson(), 'onBoard': 1, 'total': 2}, 200),
        _ => json({
          'bus': {'id': 'b', 'name': 'Buss 1', 'leg': 'out'},
          'onBoard': 0,
          'total': 0,
          'people': <Object>[],
        }, 200),
      },
    );
    for (final locale in ['no', 'en', 'de']) {
      await client.fetchAccess(locale: locale);
      await client.fetchBusList('s', 'b', 'out', locale: locale);
      await client.scan('s', busId: 'b', leg: 'out', code: 'c', locale: locale);
      await client.tick(
        's',
        busId: 'b',
        leg: 'out',
        participantId: 'p1',
        locale: locale,
      );
    }
    expect(sent.map((request) => request.url.queryParameters['locale']), [
      ...List.filled(4, 'no'),
      ...List.filled(8, 'en'),
    ]);
    // The leg is still sent beside it.
    expect(sent[1].url.queryParameters['leg'], 'out');
  });

  test('unknown scan results are treated as invalid_pass', () async {
    final client = clientWith(
      (_) => json({
        'result': 'something_new',
        'method': 'telepathy',
        'onBoard': 1,
        'total': 2,
      }, 200),
    );
    final scan = await client.scan(
      's',
      busId: 'b',
      leg: 'out',
      code: 'c',
      locale: 'en',
    );
    expect(scan.result, ScanResult.invalidPass);
    expect(ScanResult.fromToken('expired_pass'), ScanResult.expiredPass);
    expect(BusCheckinMethod.fromToken('telepathy'), isNull);
  });

  test('maps 403, 404, 429, 400 not_on_bus, 503 and timeouts', () async {
    Future<void> expectKind(
      int status,
      Map<String, Object?>? body,
      BusCheckinErrorKind kind,
    ) async {
      final client = clientWith(
        (_) => body == null ? http.Response('', status) : json(body, status),
      );
      await expectLater(client.fetchAccess(locale: 'en'), failsWith(kind));
    }

    await expectKind(403, {'error': 'no_access'}, BusCheckinErrorKind.noAccess);
    await expectKind(404, {'error': 'not_found'}, BusCheckinErrorKind.notFound);
    await expectKind(404, null, BusCheckinErrorKind.notFound);
    await expectKind(429, {
      'error': 'rate_limited',
    }, BusCheckinErrorKind.rateLimited);
    await expectKind(400, {
      'error': 'not_on_bus',
    }, BusCheckinErrorKind.notOnBus);
    await expectKind(400, {
      'error': 'invalid_body',
    }, BusCheckinErrorKind.invalid);
    await expectKind(503, {
      'error': 'not_configured',
    }, BusCheckinErrorKind.notConfigured);
    await expectKind(500, {
      'error': 'unexpected_error',
    }, BusCheckinErrorKind.server);
    await expectKind(401, {
      'error': 'unauthorized',
    }, BusCheckinErrorKind.unauthorized);

    await expectLater(
      clientWith((_) => throw http.ClientException('down'))
          .fetchAccess(locale: 'en'),
      failsWith(BusCheckinErrorKind.network),
    );
    await expectLater(
      clientWith((_) => json({'nope': 1}, 200)).fetchAccess(locale: 'en'),
      failsWith(BusCheckinErrorKind.server),
    );
  });

  test('only a 503 not_configured is not configured; other 503s are server '
      'failures to retry', () async {
    Future<void> expectScanKind(
      Map<String, Object?>? body,
      BusCheckinErrorKind kind,
    ) async {
      final client = clientWith(
        (_) => body == null ? http.Response('', 503) : json(body, 503),
      );
      await expectLater(
        client.scan('s', busId: 'b', leg: 'out', code: 'c', locale: 'en'),
        failsWith(kind),
      );
    }

    await expectScanKind({
      'error': 'not_configured',
    }, BusCheckinErrorKind.notConfigured);
    // A gateway or load balancer in the way: no token, or another one.
    await expectScanKind(null, BusCheckinErrorKind.server);
    await expectScanKind({'error': 'unavailable'}, BusCheckinErrorKind.server);
    await expectLater(
      clientWith((_) => http.Response('Service Unavailable', 503))
          .fetchAccess(locale: 'en'),
      failsWith(BusCheckinErrorKind.server),
    );
  });

  group('a scan has 10 s in all', () {
    Matcher isKind(BusCheckinErrorKind kind) =>
        isA<BusCheckinException>().having((e) => e.kind, 'kind', kind);

    test('a slow answer is no connection after 10 s', () {
      fakeAsync((async) {
        final client = clientWith(
          (_) => Future.delayed(
            const Duration(seconds: 15),
            () => json({'result': 'ok', 'onBoard': 1, 'total': 2}, 200),
          ),
        );
        Object? failure;
        client
            .scan('s', busId: 'b', leg: 'out', code: 'c', locale: 'en')
            .then<void>((_) {}, onError: (Object e) => failure = e);
        async.elapse(const Duration(milliseconds: 9900));
        expect(failure, isNull);
        async.elapse(const Duration(milliseconds: 100));
        expect(failure, isKind(BusCheckinErrorKind.network));
        async.elapse(const Duration(seconds: 30));
      });
    });

    test('the token wait and the 401 retry count toward the same 10 s', () {
      fakeAsync((async) {
        var calls = 0;
        var invalidated = 0;
        final client = clientWith(
          (_) => Future.delayed(
            const Duration(seconds: 3),
            () => ++calls == 1
                ? json({'error': 'unauthorized'}, 401)
                : json({'result': 'ok', 'onBoard': 1, 'total': 2}, 200),
          ),
          jwt: () => Future.delayed(const Duration(seconds: 2), () => 'jwt'),
          invalidate: () => invalidated++,
        );
        Object? failure;
        client
            .scan('s', busId: 'b', leg: 'out', code: 'c', locale: 'en')
            .then<void>((_) {}, onError: (Object e) => failure = e);
        // Token 2 s, refused at 5 s, a fresh token at 7 s, its answer at 10 s.
        async.elapse(const Duration(milliseconds: 9999));
        expect(invalidated, 1);
        expect(sent, hasLength(2));
        expect(failure, isNull);
        async.elapse(const Duration(milliseconds: 1));
        expect(failure, isKind(BusCheckinErrorKind.network));
        async.elapse(const Duration(seconds: 30));
      });
    });

    test('a 401 that comes after the 10 s is not retried', () {
      fakeAsync((async) {
        var invalidated = 0;
        final client = clientWith(
          (_) => Future.delayed(
            const Duration(seconds: 11),
            () => json({'error': 'unauthorized'}, 401),
          ),
          invalidate: () => invalidated++,
        );
        Object? failure;
        client
            .scan('s', busId: 'b', leg: 'out', code: 'c', locale: 'en')
            .then<void>((_) {}, onError: (Object e) => failure = e);
        async.elapse(const Duration(seconds: 10));
        expect(failure, isKind(BusCheckinErrorKind.network));
        async.elapse(const Duration(seconds: 30));
        expect(sent, hasLength(1));
        expect(invalidated, 0);
      });
    });

    test('ticks and list reads keep their own, longer timeouts', () {
      fakeAsync((async) {
        final client = clientWith(
          (request) => Future.delayed(
            const Duration(seconds: 15),
            () => request.url.path.endsWith('/tick')
                ? json({'person': personJson(), 'onBoard': 1, 'total': 2}, 200)
                : json({
                    'bus': {'id': 'b', 'name': 'Buss 1', 'leg': 'out'},
                    'onBoard': 1,
                    'total': 2,
                    'people': <Object>[],
                  }, 200),
          ),
        );
        Object? tick;
        Object? list;
        client
            .tick(
              's',
              busId: 'b',
              leg: 'out',
              participantId: 'p1',
              locale: 'en',
            )
            .then<void>(
              (answer) => tick = answer,
              onError: (Object e) => tick = e,
            );
        client
            .fetchBusList('s', 'b', 'out', locale: 'en')
            .then<void>(
              (answer) => list = answer,
              onError: (Object e) => list = e,
            );
        async.elapse(const Duration(seconds: 15));
        expect(tick, isA<TickAnswer>());
        expect(list, isA<BusList>());
      });
    });

    test('a scan that answers in time is not cut short', () {
      fakeAsync((async) {
        final client = clientWith(
          (_) => Future.delayed(
            const Duration(milliseconds: 9900),
            () => json({'result': 'ok', 'onBoard': 1, 'total': 2}, 200),
          ),
        );
        Object? outcome;
        client
            .scan('s', busId: 'b', leg: 'out', code: 'c', locale: 'en')
            .then<void>(
              (answer) => outcome = answer,
              onError: (Object e) => outcome = e,
            );
        async.elapse(const Duration(seconds: 30));
        expect(outcome, isA<ScanAnswer>());
      });
    });
  });

  test('retries a 401 once with a fresh token', () async {
    var invalidated = 0;
    var calls = 0;
    final client = clientWith(
      (_) => ++calls == 1
          ? json({'error': 'unauthorized'}, 401)
          : json({'events': []}, 200),
      jwt: () async => 'jwt-$calls',
      invalidate: () => invalidated++,
    );
    expect(await client.fetchAccess(locale: 'en'), isEmpty);
    expect(invalidated, 1);
    expect(sent.map((r) => r.headers['Authorization']), [
      'Bearer jwt-0',
      'Bearer jwt-1',
    ]);
  });

  test('posts the right bodies with the token', () async {
    var client = clientWith(
      (_) => json({'result': 'ok', 'onBoard': 1, 'total': 2}, 200),
    );
    await client.scan(
      'wg 2027',
      busId: 'b/1',
      leg: 'home',
      code: 'abc',
      locale: 'en',
    );
    final scan = sent.single;
    expect(scan.method, 'POST');
    expect(scan.url.path, endsWith('/api/big-events/checkin/wg%202027/scan'));
    expect(scan.headers['Authorization'], 'Bearer jwt-1');
    expect(scan.headers['content-type'], contains('application/json'));
    expect(jsonDecode(scan.body), {
      'busId': 'b/1',
      'leg': 'home',
      'code': 'abc',
    });

    client = clientWith(
      (_) => json({'person': personJson(), 'onBoard': 1, 'total': 2}, 200),
    );
    await client.tick(
      'wg-2027',
      busId: 'b1',
      leg: 'out',
      participantId: 'p1',
      undo: true,
      locale: 'en',
    );
    expect(sent.single.url.path, endsWith('/wg-2027/tick'));
    expect(jsonDecode(sent.single.body), {
      'busId': 'b1',
      'leg': 'out',
      'participantId': 'p1',
      'undo': true,
    });

    expect(
      () => client.fetchBusList('s', 'b', 'sideways', locale: 'en'),
      throwsArgumentError,
    );
    expect(
      () => client.scan('s', busId: 'b', leg: 'x', code: 'c', locale: 'en'),
      throwsArgumentError,
    );
  });

  test('a token that does not come within 8 s is a network failure', () {
    fakeAsync((async) {
      final client = clientWith(
        (_) => json({'events': []}, 200),
        jwt: () => Completer<String?>().future,
      );
      Object? failure;
      client
          .fetchAccess(locale: 'en')
          .then<void>((_) {}, onError: (Object e) => failure = e);
      async.elapse(const Duration(seconds: 7));
      expect(failure, isNull);
      async.elapse(const Duration(seconds: 1));
      expect(
        failure,
        isA<BusCheckinException>().having(
          (e) => e.kind,
          'kind',
          BusCheckinErrorKind.network,
        ),
      );
      expect(sent, isEmpty);
    });
  });
}
