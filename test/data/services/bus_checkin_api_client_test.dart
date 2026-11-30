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
    http.Response Function(http.Request request) respond, {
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
    final events = await client.fetchAccess();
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
    final list = await client.fetchBusList('wg-2027', 'b1', 'home');
    expect(
      sent.single.url.toString(),
      endsWith('/api/big-events/checkin/wg-2027/buses/b1?leg=home'),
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
    );
    expect(tick.person.checkedIn, isTrue);
    expect(tick.onBoard, 4);
    expect(tick.total, 9);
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
    final scan = await client.scan('s', busId: 'b', leg: 'out', code: 'c');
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
      await expectLater(client.fetchAccess(), failsWith(kind));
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
      clientWith((_) => throw http.ClientException('down')).fetchAccess(),
      failsWith(BusCheckinErrorKind.network),
    );
    await expectLater(
      clientWith((_) => json({'nope': 1}, 200)).fetchAccess(),
      failsWith(BusCheckinErrorKind.server),
    );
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
    expect(await client.fetchAccess(), isEmpty);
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
    await client.scan('wg 2027', busId: 'b/1', leg: 'home', code: 'abc');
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
    );
    expect(sent.single.url.path, endsWith('/wg-2027/tick'));
    expect(jsonDecode(sent.single.body), {
      'busId': 'b1',
      'leg': 'out',
      'participantId': 'p1',
      'undo': true,
    });

    expect(
      () => client.fetchBusList('s', 'b', 'sideways'),
      throwsArgumentError,
    );
    expect(
      () => client.scan('s', busId: 'b', leg: 'x', code: 'c'),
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
      client.fetchAccess().then<void>(
        (_) {},
        onError: (Object e) => failure = e,
      );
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
