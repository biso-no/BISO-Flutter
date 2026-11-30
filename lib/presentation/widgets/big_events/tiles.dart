import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../data/models/big_event_view.dart';
import '../../../data/services/deep_link_service.dart' show bigEventRouteFor;
import '../../../generated/l10n/app_localizations.dart';
import '../biso/biso.dart';
import 'card.dart';

/// Above this text scale the tiles become rows.
const _rowsAbove = 1.3;

const _gap = 10.0;
const _tilePadding = EdgeInsets.fromLTRB(14, 14, 12, 14);
final _space = RegExp(r'\s+');

typedef _Tile = ({IconData icon, String label, VoidCallback onTap});

/// Programme · Practical info · Updates: the trip's own pages. A tile shows
/// only when its page has something in it.
class BigEventTiles extends StatelessWidget {
  const BigEventTiles({super.key, required this.slug, required this.view});

  final String slug;
  final BigEventView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final base = bigEventRouteFor(slug);
    void open(String path) => unawaited(context.push('$base/$path'));
    final tiles = <_Tile>[
      if (view.programme.isNotEmpty)
        (
          icon: CupertinoIcons.calendar,
          label: l10n.bigEventProgramme,
          onTap: () => open('programme'),
        ),
      if (view.info.isNotEmpty)
        (
          icon: CupertinoIcons.info_circle,
          label: l10n.bigEventInfo,
          onTap: () => _openInfo(context, view.info, open),
        ),
      if (view.updates.isNotEmpty)
        (
          icon: CupertinoIcons.bell,
          label: l10n.bigEventUpdates,
          onTap: () => open('updates'),
        ),
    ];
    if (tiles.isEmpty) return const SizedBox.shrink();

    final scaler = MediaQuery.textScalerOf(context);
    final style = _TileButton.labelStyle(context);
    final rows = BisoListGroup(
      children: [
        for (final tile in tiles)
          BisoListRow(
            leading: BigEventGlyph(icon: tile.icon, size: 32),
            title: tile.label,
            onTap: tile.onTap,
          ),
      ],
    );
    if (scaler.scale(10) > 10 * _rowsAbove) return rows;

    // Two columns, as in the approved mockup, while every word of every
    // label fits a tile's width; a label never breaks inside a word.
    return LayoutBuilder(
      builder: (context, constraints) {
        final labelWidth =
            (constraints.maxWidth - _gap) / 2 - _tilePadding.horizontal;
        final fits = tiles.every(
          (tile) => _wordsFit(tile.label, style, scaler, labelWidth, context),
        );
        if (!fits) return rows;
        return Column(
          children: [
            for (var i = 0; i < tiles.length; i += 2) ...[
              if (i > 0) const SizedBox(height: _gap),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _TileButton(tile: tiles[i])),
                    const SizedBox(width: _gap),
                    Expanded(
                      child: i + 1 < tiles.length
                          ? _TileButton(tile: tiles[i + 1])
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  static bool _wordsFit(
    String label,
    TextStyle? style,
    TextScaler scaler,
    double width,
    BuildContext context,
  ) {
    for (final word in label.trim().split(_space)) {
      final painter = TextPainter(
        text: TextSpan(text: word, style: style),
        textScaler: scaler,
        textDirection: Directionality.of(context),
        maxLines: 1,
      )..layout();
      final fits = painter.width <= width;
      painter.dispose();
      if (!fits) return false;
    }
    return true;
  }

  /// One page opens at once; several are listed in a sheet first.
  static void _openInfo(
    BuildContext context,
    List<BigEventInfoPage> pages,
    void Function(String path) open,
  ) {
    String pathOf(BigEventInfoPage page) =>
        'info/${Uri.encodeComponent(page.id)}';
    if (pages.length == 1) {
      open(pathOf(pages.single));
      return;
    }
    unawaited(
      showBisoSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (sheet) => _InfoSheet(
          pages: pages,
          onOpen: (page) {
            Navigator.of(sheet).pop();
            open(pathOf(page));
          },
        ),
      ),
    );
  }
}

class _TileButton extends StatelessWidget {
  const _TileButton({required this.tile});

  final _Tile tile;

  static TextStyle? labelStyle(BuildContext context) =>
      Theme.of(context).textTheme.titleSmall
          ?.copyWith(color: BisoPalette.of(context).ink);

  @override
  Widget build(BuildContext context) {
    final palette = BisoPalette.of(context);
    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: tile.onTap,
        child: Padding(
          padding: _tilePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BigEventGlyph(icon: tile.icon, size: 34),
              const SizedBox(height: 12),
              Semantics(
                button: true,
                child: Text(tile.label, style: labelStyle(context)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The practical info pages, to pick one.
class _InfoSheet extends StatelessWidget {
  const _InfoSheet({required this.pages, required this.onOpen});

  final List<BigEventInfoPage> pages;
  final void Function(BigEventInfoPage page) onOpen;

  @override
  Widget build(BuildContext context) {
    final palette = BisoPalette.of(context);
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                child: Semantics(
                  header: true,
                  child: Text(
                    AppLocalizations.of(context)!.bigEventInfo,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(color: palette.ink),
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: palette.hairline),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: BisoListGroup(
                  children: [
                    for (final page in pages)
                      BisoListRow(
                        leading: const BigEventGlyph(
                          icon: CupertinoIcons.doc_text,
                          size: 32,
                        ),
                        title: page.title,
                        onTap: () => onOpen(page),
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
