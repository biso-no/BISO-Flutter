import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/navigation_utils.dart';
import '../../../data/models/bus_checkin.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../../../providers/bus_checkin/bus_checkin_providers.dart';
import '../../widgets/big_events/format.dart';
import '../../widgets/biso/biso.dart';
import 'bus_checkin_route.dart';

/// The helper picks the event (skipped when there is only one), the leg and
/// the bus (B2). The choice is remembered, and the scanner opens.
class BusCheckinChooseScreen extends ConsumerStatefulWidget {
  const BusCheckinChooseScreen({super.key, required this.events});

  /// The events the helper may check people in on; never empty.
  final List<BusCheckinEvent> events;

  @override
  ConsumerState<BusCheckinChooseScreen> createState() =>
      _BusCheckinChooseScreenState();
}

class _BusCheckinChooseScreenState
    extends ConsumerState<BusCheckinChooseScreen> {
  /// The event picked from several.
  String? _slug;

  /// The helper's switch; null follows the day (home on the home day).
  BusCheckinLeg? _leg;

  bool _opening = false;

  bool get _several => widget.events.length > 1;

  /// The event whose buses show, or null while several wait for a pick.
  BusCheckinEvent? get _event {
    if (!_several) return widget.events.single;
    for (final event in widget.events) {
      if (event.slug == _slug) return event;
    }
    return null;
  }

  void _pick(String? slug) => setState(() {
    _slug = slug;
    _leg = null;
  });

  void _back() {
    if (_several && _event != null) {
      _pick(null);
    } else {
      NavigationUtils.safeGoBack(context, fallbackRoute: '/explore');
    }
  }

  Future<void> _choose(
    BusCheckinEvent event,
    BusCheckinBus bus,
    BusCheckinLeg leg,
  ) async {
    if (_opening) return;
    _opening = true;
    await ref
        .read(busCheckinChoiceProvider.notifier)
        .choose(slug: event.slug, busId: bus.id, leg: leg);
    if (!mounted) return;
    await context.push<void>(busCheckinScanPath);
    _opening = false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final event = _event;
    final now = ref.watch(busCheckinClockProvider)();

    return PopScope(
      canPop: !_several || event == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _pick(null);
      },
      child: BisoPage(
        title: l10n.busCheckinTitle,
        leading: BisoBackButton(onPressed: _back),
        slivers: event == null
            ? [SliverToBoxAdapter(child: _events(l10n))]
            : _buses(
                l10n,
                event,
                _leg ?? defaultBusCheckinLeg(event.buses, now),
              ),
      ),
    );
  }

  Widget _events(AppLocalizations l10n) => BisoSection(
    title: l10n.busCheckinChooseEvent,
    child: BisoListGroup(
      children: [
        for (final event in widget.events)
          BisoListRow(
            leading: const BisoIconTile(
              icon: CupertinoIcons.ticket,
              accent: BisoAccent.blue,
            ),
            title: event.name,
            subtitle: l10n.busCheckinBusCount(event.buses.length),
            onTap: () => _pick(event.slug),
          ),
      ],
    ),
  );

  List<Widget> _buses(
    AppLocalizations l10n,
    BusCheckinEvent event,
    BusCheckinLeg leg,
  ) {
    final palette = BisoPalette.of(context);
    final text = Theme.of(context).textTheme;
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Text(
            event.name,
            style: text.bodyLarge?.copyWith(color: palette.muted),
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: BisoSection(
          title: l10n.busCheckinLeg,
          child: _LegPicker(
            leg: leg,
            onChanged: (value) => setState(() => _leg = value),
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: BisoSection(
          title: l10n.busCheckinChooseBus,
          child: BisoListGroup(
            children: [
              for (final bus in event.buses)
                BisoListRow(
                  leading: const BisoIconTile(
                    icon: CupertinoIcons.bus,
                    accent: BisoAccent.blue,
                  ),
                  title: bus.name,
                  subtitle: _departures(l10n, bus),
                  onTap: () => _choose(event, bus, leg),
                ),
            ],
          ),
        ),
      ),
    ];
  }

  /// When [bus] leaves on each leg, in Oslo time, one leg a line.
  String? _departures(AppLocalizations l10n, BusCheckinBus bus) {
    final out = bus.outDepartsAt;
    final home = bus.homeDepartsAt;
    final lines = [
      if (out != null)
        l10n.busCheckinDepartsOut(bigEventDayAndTime(out, l10n.localeName)),
      if (home != null)
        l10n.busCheckinDepartsHome(bigEventDayAndTime(home, l10n.localeName)),
    ];
    return lines.isEmpty ? null : lines.join('\n');
  }
}

/// "Out" or "Home", side by side; the chosen one filled, as the RSVP
/// buttons are.
class _LegPicker extends StatelessWidget {
  const _LegPicker({required this.leg, required this.onChanged});

  final BusCheckinLeg leg;
  final ValueChanged<BusCheckinLeg> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        for (final option in BusCheckinLeg.values) ...[
          if (option != BusCheckinLeg.values.first) const SizedBox(width: 12),
          Expanded(
            child: _LegButton(
              label: switch (option) {
                BusCheckinLeg.out => l10n.busCheckinLegOut,
                BusCheckinLeg.home => l10n.busCheckinLegHome,
              },
              selected: option == leg,
              onPressed: () => onChanged(option),
            ),
          ),
        ],
      ],
    );
  }
}

class _LegButton extends StatelessWidget {
  const _LegButton({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = BisoPalette.of(context);
    final child = Text(label, textAlign: TextAlign.center);
    return MergeSemantics(
      child: Semantics(
        selected: selected,
        inMutuallyExclusiveGroup: true,
        child: selected
            ? FilledButton(onPressed: onPressed, child: child)
            : OutlinedButton(
                onPressed: onPressed,
                style: OutlinedButton.styleFrom(
                  backgroundColor: palette.surface,
                  foregroundColor: palette.primary,
                  side: BorderSide(color: palette.primary, width: 1.5),
                ),
                child: child,
              ),
      ),
    );
  }
}
