import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/display_format.dart';
import '../../controllers/library_controller.dart';
import '../../navigation/app_nav.dart';
import '../../theme/app_palette.dart';
import '../../widgets/article_cards.dart';
import '../../widgets/common.dart';

/// Saved articles; swipe to remove with undo. Works offline.
class SavedPage extends StatelessWidget {
  const SavedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final lib = Get.find<LibraryController>();
    final p = context.palette;
    return Obx(() {
      final items = lib.bookmarks.toList();
      return CustomScrollView(
        slivers: [
          const SliverAppBar(
            pinned: true,
            title: Text('Saved'),
            actions: [
              IconButton(
                tooltip: 'History',
                onPressed: AppNav.openHistory,
                icon: Icon(Icons.history_rounded),
              ),
            ],
          ),
          if (lib.loading.value)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else if (items.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: StateMessage(
                icon: Icons.bookmark_border_rounded,
                title: 'Nothing saved yet',
                message:
                    'Tap the bookmark on any story to save it here and read it offline',
              ),
            )
          else ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  Gap.page,
                  0,
                  Gap.page,
                  Gap.sm,
                ),
                child: Text(
                  '${DisplayFormat.plural(items.length, 'story', 'stories')} • swipe left to remove',
                  style: context.text.labelMedium,
                ),
              ),
            ),
            SliverList.builder(
              itemCount: items.length,
              itemBuilder: (_, i) {
                final a = items[i];
                return Dismissible(
                  key: ValueKey('saved-${a.id}'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: Gap.xxl),
                    color: p.danger.withValues(alpha: 0.12),
                    child: Icon(Icons.delete_outline_rounded, color: p.danger),
                  ),
                  onDismissed: (_) => lib.toggleBookmark(a),
                  child: CompactArticleTile(
                    article: a,
                    onTap: () => AppNav.openArticle(a),
                  ),
                );
              },
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: Gap.xxl)),
        ],
      );
    });
  }
}
