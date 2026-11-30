import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/utils/navigation_utils.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../../widgets/big_events/sub_page.dart';
import '../../widgets/biso/biso.dart';
import '../../widgets/premium/premium_html_renderer.dart';

/// One practical info page: its title, then the organizer's HTML (already
/// sanitized by the server). Links open outside the app.
class BigEventInfoScreen extends StatelessWidget {
  const BigEventInfoScreen({
    super.key,
    required this.slug,
    required this.infoId,
  });

  final String slug;
  final String infoId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final palette = BisoPalette.of(context);
    return BigEventSubPage(
      slug: slug,
      title: l10n.bigEventInfo,
      builder: (context, view) {
        final page = view.info.where((p) => p.id == infoId).firstOrNull;
        if (page == null) {
          return [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: BisoEmptyState(
                  icon: CupertinoIcons.doc_text_search,
                  title: l10n.bigEventInfoNotFound,
                  action: FilledButton(
                    onPressed: () => NavigationUtils.safeGoBack(
                      context,
                      fallbackRoute: '/home',
                    ),
                    child: Text(l10n.backMessage),
                  ),
                ),
              ),
            ),
          ];
        }
        return [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            sliver: SliverList.list(
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    page.title,
                    style: text.headlineSmall?.copyWith(color: palette.ink),
                  ),
                ),
                const SizedBox(height: 12),
                PremiumHtmlRenderer.full(htmlContent: page.html),
              ],
            ),
          ),
        ];
      },
    );
  }
}
