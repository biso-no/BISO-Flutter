import 'package:biso/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  test('the trip and its pages sit inside the tab shell', () {
    final shell = appRouter.configuration.routes.whereType<ShellRoute>().single;
    final trip = shell.routes.whereType<GoRoute>().singleWhere(
      (route) => route.path == '/big-events/:slug',
    );
    expect(trip.name, 'big-event');
    expect(trip.routes.whereType<GoRoute>().map((route) => route.path), [
      'programme',
      'updates',
      'info/:infoId',
    ]);

    final topLevel = appRouter.configuration.routes.whereType<GoRoute>().map(
      (route) => route.path,
    );
    expect(topLevel, isNot(contains('/big-events/:slug')));
  });
}
