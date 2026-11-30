import 'package:biso/data/services/deep_link_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('biso big-event link opens the trip', () {
    expect(
      routeForDeepLink(Uri.parse('biso://big-event?slug=winter-games-2027')),
      '/big-events/winter-games-2027',
    );
    expect(
      routeForDeepLink(Uri.parse('biso://big-event?id=winter-games-2027')),
      '/big-events/winter-games-2027',
    );
  });

  test('app universal link opens the trip', () {
    for (final url in [
      'https://biso.no/app/big-events/winter-games-2027',
      'https://www.biso.no/app/big-events/winter-games-2027',
      'https://biso.no/big-events/winter-games-2027',
    ]) {
      expect(routeForDeepLink(Uri.parse(url)), '/big-events/winter-games-2027');
    }
  });

  test('an empty slug goes home', () {
    expect(bigEventRouteFor(null), '/home');
    expect(bigEventRouteFor('  '), '/home');
    expect(routeForDeepLink(Uri.parse('biso://big-event')), '/home');
    expect(
      routeForDeepLink(Uri.parse('https://biso.no/app/big-events')),
      '/home',
    );
  });

  test('an odd slug is encoded', () {
    expect(bigEventRouteFor('a/b c'), '/big-events/a%2Fb%20c');
  });
}
