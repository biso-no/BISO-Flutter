import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../generated/l10n/app_localizations.dart';
import '../../../providers/bus_checkin/bus_checkin_controller.dart';
import '../member_pass/pass_colors.dart';

/// The sentence a scan answer reads as. [busName] is the bus being worked.
String checkinResultText(
  AppLocalizations l10n,
  BusCheckinResult result,
  String busName,
) {
  final name = result.answer?.name ?? '';
  return switch (result.message) {
    BusCheckinMessage.ok => l10n.busCheckinOk(name, busName),
    BusCheckinMessage.already => l10n.busCheckinAlready(name),
    BusCheckinMessage.wrongBus => l10n.busCheckinWrongBus(
      name,
      result.answer?.busName ?? '',
    ),
    BusCheckinMessage.noBus => l10n.busCheckinNoBus(name),
    BusCheckinMessage.notOnList => l10n.busCheckinNotOnList,
    BusCheckinMessage.invalidPass => l10n.busCheckinInvalidPass,
    BusCheckinMessage.expiredPass => l10n.busCheckinExpiredPass,
    BusCheckinMessage.noConnection => l10n.busCheckinNoConnection,
    BusCheckinMessage.rateLimited => l10n.busCheckinRateLimited,
    BusCheckinMessage.failed => l10n.busCheckinScanFailed,
  };
}

/// A scan answer over the whole screen in its tone, so the helper at the
/// bus door reads it at a glance. Screen readers announce it as it appears
/// and reach nothing beneath it.
class CheckinResultOverlay extends StatelessWidget {
  /// The sentence is already large; past this its longest words ("Medlems-
  /// beviset", "deltakerlisten") would break mid-word on a phone.
  static const maxSentenceScale = 1.3;

  const CheckinResultOverlay({
    super.key,
    required this.result,
    required this.busName,
    required this.onTap,
  });

  final BusCheckinResult result;
  final String busName;
  final VoidCallback onTap;

  static IconData _icon(BusCheckinMessage message) => switch (message) {
    BusCheckinMessage.ok => CupertinoIcons.checkmark_circle_fill,
    BusCheckinMessage.already =>
      CupertinoIcons.person_crop_circle_fill_badge_checkmark,
    BusCheckinMessage.wrongBus ||
    BusCheckinMessage.noBus ||
    BusCheckinMessage.invalidPass => CupertinoIcons.xmark_circle_fill,
    BusCheckinMessage.expiredPass =>
      CupertinoIcons.arrow_counterclockwise_circle_fill,
    BusCheckinMessage.notOnList =>
      CupertinoIcons.person_crop_circle_fill_badge_xmark,
    BusCheckinMessage.noConnection => CupertinoIcons.wifi_slash,
    BusCheckinMessage.rateLimited => CupertinoIcons.hourglass,
    BusCheckinMessage.failed => CupertinoIcons.exclamationmark_circle_fill,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final background = PassColors.scanTone(result.tone);
    final ink = PassColors.inkOn(background);
    final sentence = checkinResultText(l10n, result, busName);

    return BlockSemantics(
      child: Semantics(
        container: true,
        liveRegion: true,
        label: sentence,
        hint: l10n.scannerTapToContinue,
        onTap: onTap,
        child: ExcludeSemantics(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: ColoredBox(
              color: background,
              child: SafeArea(
                // Scrolls only when large text needs more than the screen.
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (constraints.maxHeight - 48).clamp(
                          0,
                          double.infinity,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(_icon(result.message), size: 112, color: ink),
                          const SizedBox(height: 24),
                          MediaQuery.withClampedTextScaling(
                            maxScaleFactor: maxSentenceScale,
                            child: Text(
                              sentence,
                              textAlign: TextAlign.center,
                              style: text.headlineLarge?.copyWith(
                                color: ink,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                          ),
                          const SizedBox(height: 32),
                          Text(
                            l10n.scannerTapToContinue,
                            textAlign: TextAlign.center,
                            style: text.bodyLarge?.copyWith(color: ink),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
