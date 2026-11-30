import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/navigation_utils.dart';
import '../../../data/services/scanner_camera.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../../../providers/bus_checkin/bus_checkin_controller.dart';
import '../../../providers/bus_checkin/bus_checkin_providers.dart';
import '../../widgets/biso/biso.dart';
import '../../widgets/bus_checkin/checkin_result_overlay.dart';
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

  void _close() {
    _leaving = true;
    context.go('/explore');
  }

  void _changeBus() {
    if (_leaving) return;
    _leaving = true;
    unawaited(ref.read(busCheckinChoiceProvider.notifier).clear());
    NavigationUtils.safeGoBack(context, fallbackRoute: busCheckinPath);
  }

  /// The bus is no longer one this helper has (or never was): choose again.
  void _backToBuses() {
    if (_sentBack || _leaving) return;
    _sentBack = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _leaving = true;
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
    if (closed != null) return _ClosedPage(reason: closed, onClose: _close);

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
      return _Waiting(onClose: _close);
    }
    switch (access) {
      case BusCheckinDenied():
        return _ClosedPage(
          reason: BusCheckinCloseReason.noAccess,
          onClose: _close,
        );
      case BusCheckinNotConfigured():
        return _ClosedPage(
          reason: BusCheckinCloseReason.notReady,
          onClose: _close,
        );
      // Signed out or not checkable: the gate says so and offers a way on.
      case BusCheckinGranted() ||
          BusCheckinSignedOut() ||
          BusCheckinCheckFailed():
        _backToBuses();
        return _Waiting(onClose: _close);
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

  static bool _isForeground(AppLifecycleState? state) =>
      state == null || state == AppLifecycleState.resumed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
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
              title: '${widget.selection.bus.name} · $leg',
              count: scan.count,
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
            const Center(
              child: CupertinoActivityIndicator(
                radius: 18,
                color: PassColors.cardInk,
              ),
            ),
          if (display is BusCheckinResult)
            Positioned.fill(
              child: CheckinResultOverlay(
                result: display,
                busName: widget.selection.bus.name,
                onTap: controller.dismiss,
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

/// While access and the chosen bus load, or while leaving.
class _Waiting extends StatelessWidget {
  const _Waiting({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: PassColors.scannerBackground,
    body: SafeArea(
      child: Stack(
        children: [
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: onClose,
            icon: const Icon(CupertinoIcons.xmark, color: PassColors.cardInk),
          ),
          const Center(
            child: CupertinoActivityIndicator(
              radius: 18,
              color: PassColors.cardInk,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Scanning has ended (B5). The camera is gone; only leaving is left.
class _ClosedPage extends StatelessWidget {
  const _ClosedPage({required this.reason, required this.onClose});

  final BusCheckinCloseReason reason;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final noAccess = reason == BusCheckinCloseReason.noAccess;
    return BisoPage(
      title: l10n.busCheckinTitle,
      largeTitle: false,
      leading: BisoBackButton(onPressed: onClose),
      body: Center(
        child: BisoEmptyState(
          icon: noAccess
              ? CupertinoIcons.lock
              : CupertinoIcons.exclamationmark_triangle,
          title: noAccess ? l10n.busCheckinAccessLost : l10n.busCheckinNotReady,
          action: FilledButton(
            onPressed: onClose,
            child: Text(MaterialLocalizations.of(context).closeButtonLabel),
          ),
        ),
      ),
    );
  }
}
