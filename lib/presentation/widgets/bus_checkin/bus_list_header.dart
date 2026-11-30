import 'package:flutter/material.dart';

import '../../../generated/l10n/app_localizations.dart';
import '../../../core/theme/biso_colors.dart';

/// The top of the bus list: which bus, the big count, and how far along
/// boarding is.
class BusListHeader extends StatelessWidget {
  const BusListHeader({
    super.key,
    required this.subtitle,
    required this.onBoard,
    required this.total,
  });

  /// "Buss 2 · Ut · søn. 24. jan. 14:00".
  final String subtitle;
  final int onBoard;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = BisoPalette.of(context);
    final text = Theme.of(context).textTheme;
    final progress = total <= 0 ? 0.0 : (onBoard / total).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            subtitle,
            style: text.bodyMedium?.copyWith(color: palette.muted),
          ),
          const SizedBox(height: 4),
          Semantics(
            header: true,
            child: Text(
              l10n.busCheckinOnBoard(onBoard, total),
              style: text.headlineSmall?.copyWith(color: palette.ink),
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              color: palette.primary,
              backgroundColor: palette.surfaceRaised,
            ),
          ),
        ],
      ),
    );
  }
}
