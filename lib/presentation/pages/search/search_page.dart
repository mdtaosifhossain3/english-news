import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/display_format.dart';
import '../../../domain/entities/article.dart';
import '../../controllers/feed_controller.dart';
import '../../controllers/preferences_controller.dart';
import '../../navigation/app_nav.dart';
import '../../theme/app_palette.dart';
import '../../widgets/article_cards.dart';
import '../../widgets/common.dart';

/// Search across all loaded articles, with recent searches (Domoco search).
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _feed = Get.find<FeedController>();
  final _prefs = Get.find<PreferencesController>();
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';
  List<Article> _results = const [];

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () => _run(value));
  }

  void _run(String value) {
    if (!mounted) return;
    setState(() {
      _query = value.trim();
      _results = _feed.search(_query);
    });
  }

  void _submit(String value) {
    _prefs.addRecentSearch(value);
    _run(value);
  }

  void _useRecent(String q) {
    _controller
      ..text = q
      ..selection = TextSelection.collapsed(offset: q.length);
    _submit(q);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Gap.page,
                Gap.md,
                Gap.sm,
                Gap.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      onChanged: _onChanged,
                      onSubmitted: _submit,
                      decoration: InputDecoration(
                        hintText: 'Search news, topics or sources',
                        prefixIcon: const Icon(Icons.search_rounded, size: 20),
                        suffixIcon: _controller.text.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.close_rounded, size: 18),
                                onPressed: () {
                                  _controller.clear();
                                  _run('');
                                },
                              ),
                      ),
                    ),
                  ),
                  TextButton(onPressed: Get.back, child: const Text('Cancel')),
                ],
              ),
            ),
            Expanded(child: _query.isEmpty ? _recent(p) : _resultsList()),
          ],
        ),
      ),
    );
  }

  Widget _recent(AppPalette p) {
    return Obx(() {
      final recent = _prefs.recentSearches.toList();
      if (recent.isEmpty) {
        return const StateMessage(
          icon: Icons.manage_search_rounded,
          title: 'What are you looking for?',
          message: 'Searches headlines, summaries, tags and source names',
        );
      }
      return ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          SectionHeader(
            title: 'Recent',
            action: 'Clear',
            onAction: _prefs.clearRecentSearches,
          ),
          for (final q in recent)
            ListTile(
              dense: true,
              leading: Icon(Icons.history_rounded, color: p.inkFaint, size: 20),
              title: Text(q, maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: IconButton(
                icon: Icon(Icons.close_rounded, color: p.inkFaint, size: 18),
                onPressed: () => _prefs.removeRecentSearch(q),
              ),
              onTap: () => _useRecent(q),
            ),
        ],
      );
    });
  }

  Widget _resultsList() {
    if (_results.isEmpty) {
      return StateMessage(
        icon: Icons.search_off_rounded,
        title: 'No results for "$_query"',
        message: 'Try different words',
      );
    }
    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: _results.length + 1,
      itemBuilder: (_, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(
              Gap.page,
              Gap.sm,
              Gap.page,
              Gap.xs,
            ),
            child: Text(
              DisplayFormat.plural(_results.length, 'result', 'results'),
              style: context.text.labelMedium,
            ),
          );
        }
        final a = _results[i - 1];
        return CompactArticleTile(
          key: ValueKey(a.id),
          article: a,
          onTap: () {
            _prefs.addRecentSearch(_query);
            AppNav.openArticle(a);
          },
        );
      },
    );
  }
}
