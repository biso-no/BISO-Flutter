import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../data/models/big_event_view.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../biso/biso.dart';
import 'format.dart';

/// Text on navy, in both themes.
const _onDeep = Colors.white;

/// 390 pt at 3x.
const _imageCacheWidth = 1200;

/// How much of the photo shows above the text.
const _imageReveal = 150.0;

/// The top of the trip screen, full bleed under the header: the event's
/// photo under a navy scrim, or a navy panel. The dates, the name and the
/// place, then the line that matters now: the countdown, "Day 2 of 3",
/// "Going home" or "Thanks for coming!".
class BigEventHero extends StatelessWidget {
  const BigEventHero({super.key, required this.view});

  final BigEventView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final palette = BisoPalette.of(context);
    final event = view.event;
    final image = event.heroImageUrl?.trim() ?? '';
    final hasImage = image.isNotEmpty;
    final place = [
      ?event.placeName,
      ?event.placeAddress,
    ].where((part) => part.trim().isNotEmpty).join(', ');
    final top = MediaQuery.paddingOf(context).top + kBisoHeaderHeight;

    const radius = BorderRadius.vertical(bottom: Radius.circular(28));
    return DecoratedBox(
      // Above the panel. Only shows against dark paper, where the navy would
      // otherwise sink in, as on the benefits top card.
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: palette.deepEdge),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          // The text sets the height; the full width comes from the sliver.
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(child: ColoredBox(color: palette.deep)),
            if (hasImage) ...[
              Positioned.fill(
                child: CachedNetworkImage(
                  imageUrl: image,
                  fit: BoxFit.cover,
                  memCacheWidth: _imageCacheWidth,
                  errorWidget: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0, 0.45, 1],
                      colors: [
                        palette.deep.withValues(alpha: 0.35),
                        palette.deep.withValues(alpha: 0.55),
                        palette.deep.withValues(alpha: 0.94),
                      ],
                    ),
                  ),
                ),
              ),
            ] else
              const Positioned(right: -60, top: -40, child: _Rings()),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                top + (hasImage ? _imageReveal : 12),
                20,
                28,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bigEventDateRange(
                      event.startsAt,
                      event.endsAt,
                      l10n.localeName,
                    ),
                    style: text.titleSmall?.copyWith(
                      color: _onDeep.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Semantics(
                    header: true,
                    child: Text(
                      event.name,
                      style: text.displaySmall?.copyWith(
                        color: _onDeep,
                        fontWeight: FontWeight.w300,
                        height: 1.1,
                      ),
                    ),
                  ),
                  if (place.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Icon(
                              CupertinoIcons.location_solid,
                              size: 16,
                              color: _onDeep.withValues(alpha: 0.75),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              place,
                              style: text.bodyLarge?.copyWith(
                                color: _onDeep.withValues(alpha: 0.85),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (_HeadlineLine.of(view, l10n) case final line?) ...[
                    const SizedBox(height: 22),
                    line,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The big sky line on navy, for the phase.
class _HeadlineLine extends StatelessWidget {
  const _HeadlineLine.countdown(int this.count) : words = null;
  const _HeadlineLine.words(String this.words) : count = null;

  final int? count;
  final String? words;

  static Widget? of(BigEventView view, AppLocalizations l10n) {
    final phase = view.phase;
    return switch (phase.phase) {
      BigEventPhase.before => switch (phase.daysToGo) {
        final days? => _HeadlineLine.countdown(days),
        null => null,
      },
      BigEventPhase.during => switch (phase.day) {
        final day? when phase.days > 0 => _HeadlineLine.words(
          l10n.bigEventDayOf(day, phase.days),
        ),
        _ => null,
      },
      BigEventPhase.goingHome => _HeadlineLine.words(l10n.bigEventGoingHome),
      BigEventPhase.after => _HeadlineLine.words(l10n.bigEventThanks),
      BigEventPhase.hidden => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final palette = BisoPalette.of(context);
    final big = text.displaySmall?.copyWith(
      color: palette.sky,
      fontWeight: FontWeight.w300,
      height: 1.1,
    );
    final count = this.count;
    if (count == null) return Text(words!, style: big);

    // "10 days to go": the number large, the words beside it, wherever the
    // translation puts the number.
    final line = AppLocalizations.of(context)!.bigEventDaysToGo(count);
    final number = '$count';
    final at = count == 0 ? -1 : line.indexOf(number);
    if (at < 0) return Text(line, style: big);
    final wordStyle = text.titleLarge?.copyWith(color: _onDeep);
    return Text.rich(
      TextSpan(
        children: [
          if (at > 0) TextSpan(text: line.substring(0, at), style: wordStyle),
          TextSpan(
            text: number,
            style: text.displayLarge?.copyWith(
              color: palette.sky,
              fontWeight: FontWeight.w300,
              height: 1,
            ),
          ),
          TextSpan(text: line.substring(at + number.length), style: wordStyle),
        ],
      ),
    );
  }
}

/// Two sky rings, the navy panel's only decoration.
class _Rings extends StatelessWidget {
  const _Rings();

  @override
  Widget build(BuildContext context) {
    final sky = BisoPalette.of(context).sky;
    Widget ring(double size, double width, double alpha) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: sky.withValues(alpha: alpha),
          width: width,
        ),
      ),
    );
    return ExcludeSemantics(
      child: Stack(
        alignment: Alignment.center,
        children: [ring(260, 34, 0.12), ring(120, 2, 0.35)],
      ),
    );
  }
}
