import 'package:flutter/material.dart';

import '../biso/biso.dart';

/// The card every block of the trip screen sits on, and the small pieces the
/// cards share.

enum BigEventCardTone {
  plain,

  /// The one card that matters most right now, such as the bus home.
  emphasis,

  /// An important update.
  alert,
}

const _radius = 20.0;

/// A surface card with a small capitalised label under a navy glyph, like a
/// boarding pass. [child] is padded; [rows] run edge to edge, for list rows
/// that bring their own padding and highlight.
class BigEventCard extends StatelessWidget {
  const BigEventCard({
    super.key,
    required this.label,
    required this.icon,
    this.child,
    this.rows,
    this.trailing,
    this.tone = BigEventCardTone.plain,
  }) : assert((child == null) != (rows == null), 'Give a child or rows.');

  final String label;
  final IconData icon;
  final Widget? child;
  final List<Widget>? rows;

  /// Beside the label, such as a count.
  final Widget? trailing;
  final BigEventCardTone tone;

  @override
  Widget build(BuildContext context) {
    final palette = BisoPalette.of(context);
    final alert = tone == BigEventCardTone.alert;
    final side = switch (tone) {
      BigEventCardTone.plain => BorderSide.none,
      BigEventCardTone.emphasis => BorderSide(color: palette.ink, width: 2),
      BigEventCardTone.alert => BorderSide(
        color: palette.error.withValues(alpha: 0.35),
      ),
    };
    final rows = this.rows;
    return Material(
      color: alert
          ? Color.alphaBlend(
              palette.error.withValues(alpha: 0.07),
              palette.surface,
            )
          : palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius),
        side: side,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              children: [
                BigEventGlyph(icon: icon, alert: alert),
                const SizedBox(width: 10),
                Expanded(
                  child: BigEventLabel(
                    label,
                    color: alert ? palette.error : null,
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 8), trailing!],
              ],
            ),
          ),
          if (rows != null)
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < rows.length; i++) ...[
                    if (i > 0) const BisoRowDivider(indent: 56),
                    rows[i],
                  ],
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: child,
            ),
        ],
      ),
    );
  }
}

/// A card's small capitalised label. Read out as written, as a heading.
class BigEventLabel extends StatelessWidget {
  const BigEventLabel(this.label, {super.key, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = BisoPalette.of(context);
    return Semantics(
      header: true,
      label: label,
      child: ExcludeSemantics(
        child: Text(
          label.toUpperCase(),
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: color ?? palette.muted,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
        ),
      ),
    );
  }
}

/// A sky glyph on a navy square: the trip's own mark, on every card and
/// tile. Red with a white glyph for an important update.
class BigEventGlyph extends StatelessWidget {
  const BigEventGlyph({
    super.key,
    required this.icon,
    this.alert = false,
    this.size = 30,
  });

  final IconData icon;
  final bool alert;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = BisoPalette.of(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: alert ? palette.error : palette.deep,
          borderRadius: BorderRadius.circular(size * 0.3),
        ),
        child: Icon(
          icon,
          size: size * 0.57,
          color: alert ? Colors.white : palette.sky,
        ),
      ),
    );
  }
}

/// A secondary pill with an icon: a phone number to call, an address to
/// write to, a map to open.
class BigEventPill extends StatelessWidget {
  const BigEventPill({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(44, 40),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      textStyle: Theme.of(context).textTheme.titleSmall,
    ),
    onPressed: onPressed,
    icon: Icon(icon, size: 16),
    label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
  );
}

/// A line of muted detail under a card's title.
class BigEventMeta extends StatelessWidget {
  const BigEventMeta(this.text, {super.key, this.top = 2});

  final String text;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: top),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: BisoPalette.of(context).muted),
    ),
  );
}
