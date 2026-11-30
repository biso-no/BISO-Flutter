import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/navigation_utils.dart';
import '../../../data/models/bus_checkin.dart';
import '../../../data/services/scanner_camera.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../../../providers/bus_checkin/bus_checkin_controller.dart';
import '../../../providers/bus_checkin/bus_checkin_providers.dart';
import '../../../providers/bus_checkin/bus_list_provider.dart';
import '../../widgets/bus_checkin/checkin_result_overlay.dart';
import '../../widgets/bus_checkin/scan_states.dart';
import '../../widgets/bus_checkin/scan_top_bar.dart';
import '../../widgets/member_pass/pass_colors.dart';
import 'bus_checkin_route.dart';

/// Scans member passes at the door of the chosen bus (B3). The camera fills
/// the screen and each answer covers it. Losing access closes it (B5).
class BusCheckinScannerScreen extends ConsumerStatefulWidget {
  const BusCheckinScannerScreen({super.key});

  @override
  ConsumerState<BusCheckinScannerScreen> createState() =>
      _BusCheckinScannerScreenState();
}

class _BusCheckinScannerScreenState
    extends ConsumerState<BusCheckinScannerScreen> {
  /// The bus shown until the helper has left, after "Change bus" forgot it.
  BusCheckinSelection? _shown;
  bool _leaving = false;
  bool _sentBack = false;

  /// Keeps the screen on while the scanner is open (R9b), so auto-lock never
  /// stops the camera at the door.
  late final Future<void> Function(bool on) _keepAwake = ref.read(
    busCheckinKeepAwakeProvider,
  );
  bool _awake = false;

  @override
  void initState() {
    super.initState();
    _setAwake(true);
  }

  @override
  void dispose() {
    _setAwake(false);
    super.dispose();
  }

  void _setAwake(bool on) {
    if (_awake == on) return;
    _awake = on;
    unawaited(_keepAwake(on));
  }

  /// From here on camera reads check no one in, and the screen may lock.
  void _leave() {
    _leaving = true;
    _setAwake(false);
    ref.read(busCheckinControllerProvider.notifier).leave();
  }

  void _close() {
    _leave();
    context.go('/explore');
  }

  void _changeBus() {
    if (_leaving) return;
    _leave();
    unawaited(ref.read(busCheckinChoiceProvider.notifier).clear());
    NavigationUtils.safeGoBack(context, fallbackRoute: busCheckinPath);
  }

  /// The bus is no longer one this helper has (or never was): choose again.
  void _backToBuses() {
    if (_sentBack || _leaving) return;
    _sentBack = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _leave();
      NavigationUtils.safeGoBack(context, fallbackRoute: busCheckinPath);
    });
  }

  @override
  Widget build(BuildContext context) {
    final closed = ref.watch(
      busCheckinControllerProvider.select(
        (scan) => switch (scan.display) {
          BusCheckinClosed(:final reason) => reason,
          _ => null,
        },
      ),
    );
    if (closed != null) {
      return BusCheckinClosedPage(reason: closed, onClose: _close);
    }

    final selection = ref.watch(busCheckinSelectionProvider);
    if (!_leaving && selection != null) _shown = selection;
    final shown = _leaving ? _shown : selection;
    if (shown != null) {
      return _ScannerView(
        selection: shown,
        onClose: _close,
        onChangeBus: _changeBus,
      );
    }

    final access = ref.watch(busCheckinAccessProvider).value;
    final choice = ref.watch(busCheckinChoiceProvider);
    if (_leaving || access == null || !choice.hasValue) {
      return BusCheckinWaiting(onClose: _close);
    }
    switch (access) {
      case BusCheckinDenied():
        return BusCheckinClosedPage(
          reason: BusCheckinCloseReason.noAccess,
          onClose: _close,
        );
      case BusCheckinNotConfigured():
        return BusCheckinClosedPage(
          reason: BusCheckinCloseReason.notReady,
          onClose: _close,
        );
      // Signed out or not checkable: the gate says so and offers a way on.
      case BusCheckinGranted() ||
          BusCheckinSignedOut() ||
          BusCheckinCheckFailed():
        _backToBuses();
        return BusCheckinWaiting(onClose: _close);
    }
  }
}

/// The camera, the top bar and the answers. Owns the camera: it is stopped
/// while an answer shows, while the bus list is open and while the app is in
/// the background, and disposed with this view.
class _ScannerView extends ConsumerStatefulWidget {
  const _ScannerView({
    required this.selection,
    required this.onClose,
    required this.onChangeBus,
  });

  final BusCheckinSelection selection;
  final VoidCallback onClose;
  final VoidCallback onChangeBus;

  @override
  ConsumerState<_ScannerView> createState() => _ScannerViewState();
}

class _ScannerViewState extends ConsumerState<_ScannerView>
    with WidgetsBindingObserver {
  late final ScannerCamera _camera = ref.read(scannerCameraFactoryProvider)();

  /// `MobileScanner` starts its camera as it attaches.
  bool _running = true;
  bool _foreground = _isForeground(WidgetsBinding.instance.lifecycleState);
  bool _listOpen = false;

  /// Fetches the bus list once, for the count before the first scan.
  ProviderSubscription<AsyncValue<BusList>>? _seed;
  bool _seeded = false;

  static bool _isForeground(AppLifecycleState? state) =>
      state == null || state == AppLifecycleState.resumed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final selection = widget.selection;
    final seed = ref.listenManual(
      busListProvider((
        slug: selection.slug,
        busId: selection.bus.id,
        leg: selection.leg.name,
      )),
      (_, next) => _seedCount(next),
      fireImmediately: true,
    );
    if (_seeded) {
      seed.close();
    } else {
      _seed = seed;
    }
  }

  /// Seeds the count from the first list that loads (R6), then lets the
  /// list go: answers and the list screen keep the count from there. A list
  /// that fails leaves the count to the answers.
  void _seedCount(AsyncValue<BusList> next) {
    if (_seeded) return;
    final list = next.value;
    if (list == null && !next.hasError) return;
    _seeded = true;
    if (list != null) {
      ref
          .read(busCheckinControllerProvider.notifier)
          .seedCount(BusCheckinCount(onBoard: list.onBoard, total: list.total));
    }
    _seed?.close();
    _seed = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _seed?.close();
    unawaited(_guarded(_camera.dispose()));
    super.dispose();
  }

  /// Runs the camera only when the helper can be scanning. Passing our own
  /// controller to `MobileScanner` opts out of its lifecycle handling, so
  /// this does it. Stopped, not paused: `stop()` does nothing on a paused
  /// camera, so a pause would keep the session while backgrounded.
  void _sync() {
    final display = ref.read(busCheckinControllerProvider).display;
    final run =
        _foreground &&
        !_listOpen &&
        (display is BusCheckinIdle || display is BusCheckinChecking);
    if (run == _running) return;
    _running = run;
    unawaited(_guarded(run ? _camera.resume() : _camera.stop()));
  }

  /// `MobileScannerController` can throw from any start or stop (still
  /// starting, no permission, disposed); the next event retries.
  Future<void> _guarded(Future<void> action) => action.catchError((_) {});

  Future<void> _openList() async {
    _listOpen = true;
    _sync();
    await context.push<void>(busCheckinListPath);
    if (!mounted) return;
    _listOpen = false;
    _sync();
  }

  /// "Open list" on a not-on-the-list answer: the list, as the top bar's
  /// List opens it, with the answer cleared behind it.
  void _openListFromAnswer() {
    unawaited(_openList());
    ref.read(busCheckinControllerProvider.notifier).dismiss();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = ref.read(busCheckinControllerProvider.notifier);
    ref.listen(
      busCheckinControllerProvider.select((scan) => scan.display),
      (_, _) => _sync(),
    );
    final scan = ref.watch(busCheckinControllerProvider);
    final display = scan.display;
    final leg = switch (widget.selection.leg) {
      BusCheckinLeg.out => l10n.busCheckinLegOut,
      BusCheckinLeg.home => l10n.busCheckinLegHome,
    };

    return Scaffold(
      backgroundColor: PassColors.scannerBackground,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _camera.preview(
            onCode: (code) {
              if (!_listOpen) unawaited(controller.onDetected(code));
            },
            onError: (context) => _Message(text: l10n.scannerCameraError),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: BusCheckinTopBar(
              busName: widget.selection.bus.name,
              leg: leg,
              count: scan.count,
              // A scan on its way is shown before the helper moves on.
              busy: display is BusCheckinChecking,
              onClose: widget.onClose,
              onList: () => unawaited(_openList()),
              onChangeBus: widget.onChangeBus,
            ),
          ),
          if (display is BusCheckinIdle)
            Positioned(
              left: 24,
              right: 24,
              bottom: 48,
              child: SafeArea(child: _Message(text: l10n.scannerPointCamera)),
            ),
          if (display is BusCheckinChecking)
            Center(
              child: Semantics(
                label: l10n.scannerChecking,
                child: const CupertinoActivityIndicator(
                  radius: 18,
                  color: PassColors.cardInk,
                ),
              ),
            ),
          if (display is BusCheckinResult)
            Positioned.fill(
              child: CheckinResultOverlay(
                result: display,
                busName: widget.selection.bus.name,
                onTap: controller.dismiss,
                onOpenList: _openListFromAnswer,
              ),
            ),
        ],
      ),
    );
  }
}

/// White text on the camera, such as the hint at the bottom.
class _Message extends StatelessWidget {
  const _Message({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(color: PassColors.cardInk),
    ),
  );
}
