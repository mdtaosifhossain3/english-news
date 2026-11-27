import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/library_controller.dart';
import '../../navigation/app_nav.dart';
import '../../widgets/article_cards.dart';
import '../../widgets/common.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final lib = Get.find<LibraryController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reading history'),
        actions: [
          Obx(
            () => lib.history.isEmpty
                ? const SizedBox.shrink()
                : TextButton(
                    onPressed: () => _confirmClear(context, lib),
                    child: const Text('Clear'),
                  ),
          ),
        ],
      ),
      body: Obx(() {
        final items = lib.history.toList();
        if (items.isEmpty) {
          return const StateMessage(
            icon: Icons.history_rounded,
            title: 'No history yet',
            message: 'Stories you read will appear here',
          );
        }
        return ListView.builder(
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom + 16,
          ),
          itemCount: items.length,
          itemBuilder: (_, i) => CompactArticleTile(
            key: ValueKey(items[i].id),
            article: items[i],
            onTap: () => AppNav.openArticle(items[i]),
          ),
        );
      }),
    );
  }

  Future<void> _confirmClear(
    BuildContext context,
    LibraryController lib,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear reading history?'),
        content: const Text('Your entire reading history will be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (ok == true) lib.clearHistory();
  }
}
