import 'dart:async';
import 'dart:convert';

import 'package:biso/data/services/big_events_api_client.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response json(Object body, int status) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

Map<String, dynamic> viewJson() => {
  'event': {
    'slug': 'wg-2027',
    'name': 'WG 2027',
    'startsAt': '2027-01-24T10:00:00.000Z',
    'endsAt': '2027-01-27T15:00:00.000Z',
    'travel': true,
  },
  'phase': {'phase': 'before', 'day': null, 'days': 4, 'daysToGo': 10},
  'me': {'firstName': 'Ada', 'connected': true, 'membershipValid': null},
};

Matcher failsWith(BigEventsApiErrorKind kind, {int? status}) => throwsA(
  isA<BigEventsApiException>()
      .having((e) => e.kind, 'kind', kind)
      .having((e) => e.statusCode, 'statusCode', status ?? anything),
);

void main() {
  late List<http.Request> sent;

  BigEventsApiClient clientWith(
    http.Response Function(http.Request request) respond, {
    Future<String?> Function()? jwt,
    void Function()? invalidate,
  }) {
    sent = [];
    return BigEventsApiClient(
      httpClient: MockClient((request) async {
        sent.add(request);
        return respond(request);
      }),
      jwtProvider: jwt ?? () async => 'jwt-1',
      invalidateJwt: invalidate ?? () {},
    );
  }

  test('sends the token and the locale', () async {
    final client = clientWith((_) => json({'view': viewJson()}, 200));
    final view = await client.fetchView('wg 2027/x', locale: 'no');
    expect(view.event.name, 'WG 2027');
    expect(sent.single.method, 'GET');
    expect(sent.single.headers['Authorization'], 'Bearer jwt-1');
    expect(
      sent.single.url.toString(),
      'https://api.biso.no/api/big-events/wg%202027%2Fx?locale=no',
    );

    await client.fetchView('s', locale: 'sv');
    expect(sent.last.url.queryParameters['locale'], 'en');

    final list = clientWith(
      (_) => json({
        'events': [
          {
            'slug': 's',
            'name': 'N',
            'phase': 'before',
            'startsAt': '2027-01-24T10:00:00.000Z',
            'endsAt': '2027-01-27T10:00:00.000Z',
            'daysToGo': 3,
          },
        ],
      }, 200),
    );
    final mine = await list.fetchMine(locale: 'no');
    expect(
      sent.single.url.toString(),
      'https://api.biso.no/api/big-events?locale=no',
    );
    expect(sent.single.headers['Authorization'], 'Bearer jwt-1');
    expect(mine.single.daysToGo, 3);

    await list.fetchMine(locale: 'sv');
    expect(sent.last.url.queryParameters['locale'], 'en');
  });

  test('401 retries once with a fresh token and never signs out', () async {
    var invalidated = 0;
    var issued = 0;
    final client = clientWith(
      (request) => request.headers['Authorization'] == 'Bearer jwt-1'
          ? json({'error': 'unauthorized'}, 401)
          : json({'view': viewJson()}, 200),
      jwt: () async => 'jwt-${++issued}',
      invalidate: () => invalidated++,
    );
    await client.fetchView('s', locale: 'en');
    expect(sent, hasLength(2));
    expect(invalidated, 1);
    expect(sent.last.headers['Authorization'], 'Bearer jwt-2');

    final stuck = clientWith(
      (_) => json({'error': 'unauthorized'}, 401),
      invalidate: () => invalidated++,
    );
    await expectLater(
      stuck.fetchView('s', locale: 'en'),
      failsWith(BigEventsApiErrorKind.unauthorized, status: 401),
    );
    expect(sent, hasLength(2));
  });

  test('maps 403 not_participant, 404 not_found, 404 without a token to '
      'notDeployed, timeouts to network', () async {
    await expectLater(
      clientWith((_) => json({'error': 'not_participant'}, 403))
          .fetchView('s', locale: 'en'),
      failsWith(BigEventsApiErrorKind.notParticipant, status: 403),
    );
    await expectLater(
      clientWith((_) => json({'error': 'not_found'}, 404))
          .fetchView('s', locale: 'en'),
      failsWith(BigEventsApiErrorKind.notFound, status: 404),
    );
    await expectLater(
      clientWith((_) => http.Response('<html>nope</html>', 404))
          .fetchMine(locale: 'en'),
      failsWith(BigEventsApiErrorKind.notDeployed, status: 404),
    );
    await expectLater(
      clientWith((_) => json({'error': 'unexpected_error'}, 500))
          .fetchMine(locale: 'en'),
      failsWith(BigEventsApiErrorKind.server, status: 500),
    );
    await expectLater(
      clientWith((_) => http.Response('not json', 200)).fetchMine(locale: 'en'),
      failsWith(BigEventsApiErrorKind.server),
    );
    await expectLater(
      clientWith((_) => throw TimeoutException('slow')).fetchMine(locale: 'en'),
      failsWith(BigEventsApiErrorKind.network),
    );
    await expectLater(
      clientWith((_) => throw http.ClientException('down'))
          .fetchMine(locale: 'en'),
      failsWith(BigEventsApiErrorKind.network),
    );
  });

  test('a token that does not come within 8 s is a network failure', () {
    fakeAsync((async) {
      final client = clientWith(
        (_) => json({'view': viewJson()}, 200),
        jwt: () => Completer<String?>().future,
      );
      Object? failure;
      client
          .fetchView('wg-2027', locale: 'no')
          .then<void>((_) {}, onError: (Object e) => failure = e);

      async.elapse(const Duration(seconds: 7));
      expect(failure, isNull);
      async.elapse(const Duration(seconds: 1));
      expect(
        failure,
        isA<BigEventsApiException>().having(
          (e) => e.kind,
          'kind',
          BigEventsApiErrorKind.network,
        ),
      );
      expect(sent, isEmpty);
    });
  });
}
