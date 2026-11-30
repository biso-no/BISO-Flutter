import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/navigation_utils.dart';
import '../../../data/models/big_event_view.dart';
import '../../../data/services/big_events_api_client.dart';
import '../../../providers/big_events/big_event_screen_providers.dart';
import '../../../providers/big_events/big_events_providers.dart';
import '../biso/biso.dart';
import 'states.dart';

/// The page frame of the trip's own pages (programme, updates, info): the
/// header with a way back, pull to refresh, the same states as the trip
/// screen when there is no trip to show, and the same line when the trip is
/// a saved one. They all read the trip screen's view (`bigEventViewProvider`),
/// so opening one fetches nothing.
class BigEventSubPage extends ConsumerWidget {
  const BigEventSubPage({
    super.key,
    required this.slug,
    required this.title,
    required this.builder,
  });

  final String slug;
  final String title;

  /// The page's content, as slivers, for a trip that can be shown.
  final List<Widget> Function(BuildContext context, BigEventView view) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> refresh() =>
        ref.read(bigEventViewProvider(slug).notifier).refresh();

    Widget page(List<Widget> slivers, {Future<void> Function()? onRefresh}) =>
        BisoPage(
          title: title,
          largeTitle: false,
          leading: BisoBackButton(
            onPressed: () =>
                NavigationUtils.safeGoBack(context, fallbackRoute: '/home'),
          ),
          onRefresh: onRefresh ?? refresh,
          slivers: slivers,
        );

    Widget state(Widget? body, {Future<void> Function()? onRefresh}) => page(
      body == null
          ? bigEventLoadingSlivers
          : [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: body),
              ),
            ],
      onRefresh: onRefresh,
    );

    final userId = ref.watch(bigEventsUserIdProvider);
    if (userId == null || userId.isEmpty) {
      return state(
        ref.watch(bigEventSessionPendingProvider)
            ? null
            : const BigEventSignInState(),
        onRefresh: () async {},
      );
    }
    // `when` with its defaults, as on the trip screen: a reload after an
    // account switch must read as loading, never as the old account's trip.
    final trip = ref.watch(bigEventViewProvider(slug));
    return trip.when(
      data: (data) {
        final view = data.view;
        if (view == null) {
          return state(switch (data.error) {
            BigEventsApiErrorKind.notParticipant =>
              const BigEventNotOnListState(),
            BigEventsApiErrorKind.notFound => const BigEventOverState(
              travel: true,
            ),
            _ => BisoErrorState(onRetry: refresh),
          });
        }
        if (view.phase.phase == BigEventPhase.hidden) {
          return state(BigEventOverState(travel: view.event.travel));
        }
        final savedAt = data.cachedAt;
        final now = ref.watch(bigEventsClockProvider)();
        return page([
          if (savedAt != null)
            SliverToBoxAdapter(
              child: BigEventStaleLine(
                savedAt: savedAt,
                updating: trip.isLoading || data.refreshing,
                onRetry: refresh,
              ),
            ),
          ...builder(context, bigEventViewAsOf(view, savedAt, now)),
        ]);
      },
      loading: () => state(null),
      error: (_, _) => state(BisoErrorState(onRetry: refresh)),
    );
  }
}
