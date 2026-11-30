import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../generated/l10n/app_localizations.dart';
import '../../../providers/bus_checkin/bus_checkin_controller.dart';
import '../member_pass/pass_colors.dart';

/// The scan screen's top bar on the camera: close, "Buss 2 · Ut", the
/// on-board count once the server has sent one, and the ways to the bus
/// list and back to the buses.
class BusCheckinTopBar extends StatelessWidget {
  const BusCheckinTopBar({
    super.key,
    required this.title,
    required this.count,
    required this.onClose,
    required this.onList,
    required this.onChangeBus,
  });

  final String title;
  final BusCheckinCount? count;
  final VoidCallback onClose;
  final VoidCallback onList;
  final VoidCallback onChangeBus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final count = this.count;
    final button = TextButton.styleFrom(
      foregroundColor: PassColors.cardInk,
      side: const BorderSide(color: PassColors.cardMuted),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    );
    return ColoredBox(
      color: PassColors.scannerBackground.withValues(alpha: 0.6),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .closeButtonTooltip,
                    onPressed: onClose,
                    icon: const Icon(
                      CupertinoIcons.xmark,
                      color: PassColors.cardInk,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleLarge?.copyWith(
                        color: PassColors.cardInk,
                      ),
                    ),
                  ),
                  if (count != null) ...[
                    const SizedBox(width: 12),
                    Semantics(
                      label: l10n.busCheckinOnBoard(count.onBoard, count.total),
                      excludeSemantics: true,
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          color: PassColors.cardInk,
                          borderRadius: BorderRadius.all(Radius.circular(999)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          child: Text(
                            '${count.onBoard}/${count.total}',
                            style: text.titleMedium?.copyWith(
                              color: PassColors.inkOn(PassColors.cardInk),
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 4),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    TextButton.icon(
                      style: button,
                      onPressed: onList,
                      icon: const Icon(CupertinoIcons.list_bullet, size: 18),
                      label: Text(l10n.busCheckinList),
                    ),
                    TextButton.icon(
                      style: button,
                      onPressed: onChangeBus,
                      icon: const Icon(
                        CupertinoIcons.arrow_2_squarepath,
                        size: 18,
                      ),
                      label: Text(l10n.busCheckinChangeBus),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
