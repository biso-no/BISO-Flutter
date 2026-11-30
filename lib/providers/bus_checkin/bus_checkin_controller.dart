import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/bus_checkin.dart';
import '../../data/services/bus_checkin_api_client.dart';
import '../../data/services/screen_presentation.dart' show keepScreenAwake;
import '../member_pass/member_pass_provider.dart' show memberPassClockProvider;
import '../member_pass/scan_display.dart' show ScanTone, maxScanCodeLength;
import '../member_pass/scan_gate.dart';
import '../member_pass/scanner_controller.dart' show scanHapticsProvider;
import 'bus_checkin_providers.dart';

/// What a scan at the bus door came to, as the helper reads it. The first
/// seven are the server's answers (B3); the rest are the app's own (B5).
enum BusCheckinMessage {
  ok,
  already,
  wrongBus,
  noBus,
  notOnList,
  invalidPass,
  expiredPass,
  noConnection,
  rateLimited,
  failed;

  ScanTone get tone => switch (this) {
    ok => ScanTone.green,
    already => ScanTone.amber,
    wrongBus || noBus || invalidPass => ScanTone.red,
    expiredPass => ScanTone.orange,
    notOnList || noConnection || rateLimited || failed => ScanTone.grey,
  };

  /// The server gave no answer, so the pass may be shown again at once.
  bool get unanswered =>
      this == noConnection || this == rateLimited || this == failed;

  static BusCheckinMessage of(ScanResult result) => switch (result) {
    ScanResult.ok => ok,
    ScanResult.already => already,
    ScanResult.wrongBus => wrongBus,
    ScanResult.noBus => noBus,
    ScanResult.notOnList => notOnList,
    ScanResult.invalidPass => invalidPass,
    ScanResult.expiredPass => expiredPass,
  };
}

enum BusCheckinCloseReason { noAccess, notReady }

/// How many of the bus's people are on board on this leg, as the server
/// last said.
class BusCheckinCount extends Equatable {
  const BusCheckinCount({required this.onBoard, required this.total});

  final int onBoard;
  final int total;

  @override
  List<Object?> get props => [onBoard, total];
}

/// What the scan screen shows over the camera.
sealed class BusCheckinDisplay extends Equatable {
  const BusCheckinDisplay();

  @override
  List<Object?> get props => [];
}

class BusCheckinIdle extends BusCheckinDisplay {
  const BusCheckinIdle();
}

class BusCheckinChecking extends BusCheckinDisplay {
  const BusCheckinChecking();
}

/// An answer over the whole screen. [answer] is the server's, when it gave
/// one.
class BusCheckinResult extends BusCheckinDisplay {
  const BusCheckinResult(this.message, {this.answer});

  final BusCheckinMessage message;
  final ScanAnswer? answer;

  ScanTone get tone => message.tone;

  @override
  List<Object?> get props => [message, answer];
}

/// Scanning is over: the helper lost access, or check-in isn't set up.
class BusCheckinClosed extends BusCheckinDisplay {
  const BusCheckinClosed(this.reason);

  final BusCheckinCloseReason reason;

  @override
  List<Object?> get props => [reason];
}

class BusCheckinScanState extends Equatable {
  const BusCheckinScanState({
    this.display = const BusCheckinIdle(),
    this.count,
  });

  final BusCheckinDisplay display;

  /// Null until the first answer.
  final BusCheckinCount? count;

  @override
  List<Object?> get props => [display, count];
}

/// Keeps the screen on (true) or lets it lock again (false). The bus scanner
/// holds it while open (R9b): a helper at the door can scan for ten minutes
/// without touching the phone, and a locked screen stops the camera. Not
/// used by the membership scanner. Tests override it.
final busCheckinKeepAwakeProvider = Provider<Future<void> Function(bool on)>(
  (ref) => keepScreenAwake,
);

final busCheckinControllerProvider =
    NotifierProvider.autoDispose<BusCheckinController, BusCheckinScanState>(
      BusCheckinController.new,
    );

/// Turns camera reads at the bus door into check-ins for the chosen bus and
/// leg (`busCheckinSelectionProvider`). Codes are held only for the request
/// and never logged.
class BusCheckinController extends Notifier<BusCheckinScanState> {
  static const resultDuration = Duration(seconds: 3);

  final ScanGate _gate = ScanGate();
  Timer? _dismissTimer;
  bool _disposed = false;

  /// The member whose answer is on screen: their [memberKey], never the
  /// code itself.
  String? _scanKey;

  /// The screen is going away: no more scans, and no clearing that would
  /// restart the camera on the way out.
  bool _leaving = false;

  @override
  BusCheckinScanState build() {
    ref.onDispose(() {
      _disposed = true;
      _dismissTimer?.cancel();
    });
    return const BusCheckinScanState();
  }

  Future<void> onDetected(String raw) async {
    if (_leaving || state.display is BusCheckinClosed) return;
    final code = raw.trim();
    if (code.isEmpty) return;
    final selection = ref.read(busCheckinSelectionProvider);
    if (selection == null) return;
    if (!_gate.admit(code, ref.read(memberPassClockProvider)())) return;
    _scanKey = memberKey(code);
    if (code.length > maxScanCodeLength) {
      _show(const BusCheckinResult(BusCheckinMessage.invalidPass));
      return;
    }
    _display(const BusCheckinChecking());
    final api = ref.read(busCheckinApiProvider);
    try {
      final answer = await api.scan(
        selection.slug,
        busId: selection.bus.id,
        leg: selection.leg.name,
        code: code,
        locale: ref.read(busCheckinLocaleProvider),
      );
      if (_disposed) return;
      if (answer.result == ScanResult.expiredPass) {
        // The holder reopens the pass for a fresh code: hold only this one.
        _gate.holdCodeOnly(code, ref.read(memberPassClockProvider)());
      }
      _show(
        BusCheckinResult(BusCheckinMessage.of(answer.result), answer: answer),
        count: BusCheckinCount(onBoard: answer.onBoard, total: answer.total),
      );
    } on BusCheckinException catch (error) {
      if (!_disposed) _fail(error.kind);
    } catch (_) {
      if (!_disposed) _fail(null);
    }
  }

  /// The bus list's latest counts, so the top bar agrees with ticks made
  /// there when the helper comes back to the camera.
  void setCount(BusCheckinCount count) {
    if (_disposed || state.count == count) return;
    state = BusCheckinScanState(display: state.display, count: count);
  }

  /// The bus list's count when the scanner opens, so "47/50" shows before
  /// the first scan. A count from an answer is newer, so it is kept.
  void seedCount(BusCheckinCount count) {
    if (_disposed || state.count != null) return;
    state = BusCheckinScanState(display: state.display, count: count);
  }

  /// The helper is leaving (Close, Change bus, or back to the buses).
  void leave() {
    _leaving = true;
    _dismissTimer?.cancel();
    _dismissTimer = null;
  }

  void dismiss() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    final display = state.display;
    if (display is! BusCheckinResult) return;
    final key = _scanKey;
    _scanKey = null;
    if (display.message.unanswered && key != null) {
      // "Try again" must work for this pass. Everyone answered keeps their
      // 20 s.
      _gate.forget(key);
    } else {
      _gate.finish();
    }
    _display(const BusCheckinIdle());
  }

  void _fail(BusCheckinErrorKind? kind) {
    switch (kind) {
      case BusCheckinErrorKind.noAccess || BusCheckinErrorKind.notFound:
        _close(BusCheckinCloseReason.noAccess);
        _recheckAccess();
      case BusCheckinErrorKind.notConfigured:
        _close(BusCheckinCloseReason.notReady);
      case BusCheckinErrorKind.unauthorized:
        // B5: a token the server still refuses after a fresh one. Ask
        // again through access; never sign out over it.
        _recheckAccess();
        _show(const BusCheckinResult(BusCheckinMessage.failed));
      case BusCheckinErrorKind.network:
        _show(const BusCheckinResult(BusCheckinMessage.noConnection));
      case BusCheckinErrorKind.rateLimited:
        _show(const BusCheckinResult(BusCheckinMessage.rateLimited));
      case BusCheckinErrorKind.invalid:
        // The body was refused, so what the camera read was not a pass.
        _show(const BusCheckinResult(BusCheckinMessage.invalidPass));
      case BusCheckinErrorKind.notOnBus || BusCheckinErrorKind.server || null:
        _show(const BusCheckinResult(BusCheckinMessage.failed));
    }
  }

  void _recheckAccess() => unawaited(
    ref.read(busCheckinAccessProvider.notifier).ensureFresh(force: true),
  );

  void _display(BusCheckinDisplay display) =>
      state = BusCheckinScanState(display: display, count: state.count);

  void _show(BusCheckinResult result, {BusCheckinCount? count}) {
    state = BusCheckinScanState(display: result, count: count ?? state.count);
    ref.read(scanHapticsProvider)(result.tone);
    _dismissTimer?.cancel();
    _dismissTimer = _leaving ? null : Timer(resultDuration, dismiss);
  }

  /// Stops for good: the gate stays busy, so nothing more is scanned.
  void _close(BusCheckinCloseReason reason) {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    _display(BusCheckinClosed(reason));
    ref.read(scanHapticsProvider)(ScanTone.red);
  }
}
