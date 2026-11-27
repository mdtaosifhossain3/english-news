import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/feed_controller.dart';
import '../../controllers/preferences_controller.dart';
import '../../navigation/app_nav.dart';
import '../../theme/app_palette.dart';
import '../../widgets/article_cards.dart';
import '../../widgets/common.dart';
import '../../widgets/feed_states.dart';
import '../../widgets/source_avatar.dart';

/// Feed from followed portals, with a source filter strip (Domoco "Following").
class FollowingPage extends StatefulWidget {
  const FollowingPage({super.key});

  @override
  State<FollowingPage> createState() => _FollowingPageState();
}

class _FollowingPageState extends State<FollowingPage> {
  final _feed = Get.find<FeedController>();
  final _prefs = Get.find<PreferencesController>();
  String? _only; // filter to one source

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return RefreshIndicator(
      onRefresh: _feed.reload,
      color: p.ink,
      child: Obx(() {
        final followed = _prefs.followedIds.toSet();
        if (_only != null && !followed.contains(_only)) _only = null;
        final sources =
            _feed.allSources.where((s) => followed.contains(s.id)).toList();
        final items = _feed.fromSources(_only != null ? {_only!} : followed);

        return CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const SliverAppBar(
              pinned: true,
              title: Text('Following'),
              actions: [
                IconButton(
                  tooltip: 'Search',
                  onPressed: AppNav.openSearch,
                  icon: Icon(Icons.search_rounded),
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 96,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: Gap.page - 6),
                  children: [
                    _StripItem(
                      label: 'Add',
                      onTap: AppNav.openManageSources,
                      child: CircleAvatar(
                        radius: 25,
                        backgroundColor: p.accent,
                        child: Icon(
                          Icons.add_rounded,
                          color: p.onAccent,
                          size: 26,
                        ),
                      ),
                    ),
                    for (final s in sources)
                      _StripItem(
                        label: s.displayName,
                        selected: _only == s.id,
                        onTap: () =>
                            setState(() => _only = _only == s.id ? null : s.id),
                        onLongPress: () => AppNav.openSource(s.id),
                        child: SourceAvatar(source: s, size: 50),
                      ),
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(child: RefreshProgress()),
            if (sources.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: StateMessage(
                  icon: Icons.dynamic_feed_outlined,
                  title: 'You’re not following any sources',
                  message:
                      'Follow the publishers you like and their stories will show up here',
                  actionLabel: 'Choose sources',
                  onAction: AppNav.openManageSources,
                ),
              )
            else if (items.isEmpty &&
                (_feed.isRefreshing.value || _feed.articles.isEmpty))
              FeedEmptyOrError(controller: _feed)
            else if (items.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: StateMessage(
                  icon: Icons.cloud_off_rounded,
                  title: 'Couldn’t load stories from your sources',
                  actionLabel: 'Try again',
                  onAction: _feed.reload,
                ),
              )
            else
              SliverList.builder(
                itemCount: items.length,
                itemBuilder: (_, i) => StoryCard(
                  key: ValueKey(items[i].id),
                  article: items[i],
                  onTap: () => AppNav.openArticle(items[i]),
                  onSourceTap: () => AppNav.openSource(items[i].sourceId),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: Gap.xxl)),
          ],
        );
      }),
    );
  }
}

class _StripItem extends StatelessWidget {
  const _StripItem({
    required this.label,
    required this.child,
    required this.onTap,
    this.onLongPress,
    this.selected = false,
  });

  final String label;
  final Widget child;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      width: 70,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(Radii.sm),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? p.accent : Colors.transparent,
                  width: 2,
                ),
              ),
              child: child,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelSmall?.copyWith(
                color: selected ? p.ink : p.inkSoft,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
