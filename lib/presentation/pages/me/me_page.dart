import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/app_info.dart';
import '../../../core/utils/display_format.dart';
import '../../controllers/feed_controller.dart';
import '../../controllers/library_controller.dart';
import '../../controllers/notification_controller.dart';
import '../../controllers/preferences_controller.dart';
import '../../navigation/app_nav.dart';
import '../../theme/app_palette.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/article_actions.dart';

/// Profile + menu (Domoco menu: History, Saved, Settings, Help).
class MePage extends StatelessWidget {
  const MePage({super.key});

  @override
  Widget build(BuildContext context) {
    final lib = Get.find<LibraryController>();
    final prefs = Get.find<PreferencesController>();
    final feed = Get.find<FeedController>();
    final p = context.palette;

    return ListView(
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + Gap.md,
        bottom: Gap.xxl,
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.page),
          child: Row(
            children: [
              const AppLogo(size: 56),
              const SizedBox(width: Gap.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppInfo.fullName, style: context.text.titleLarge),
                    Text(AppInfo.tagline, style: context.text.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Gap.xl),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.page),
          child: Obx(
            () => Row(
              children: [
                _StatCard(
                  value: DisplayFormat.number(prefs.followedIds.length),
                  label: 'Following',
                ),
                const SizedBox(width: Gap.sm),
                _StatCard(
                  value: DisplayFormat.number(lib.bookmarks.length),
                  label: 'Saved',
                ),
                const SizedBox(width: Gap.sm),
                _StatCard(
                  value: DisplayFormat.number(lib.history.length),
                  label: 'Read',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Gap.lg),
        _Group(
          children: [
            const _MenuTile(
              icon: Icons.mail_outline_rounded,
              label: 'Contact us',
              subtitle: 'Email: ${AppInfo.contactEmail}',
              onTap: AppNav.openContact,
            ),
            _MenuTile(
              icon: Icons.privacy_tip_outlined,
              label: 'Privacy policy',
              onTap: () => ArticleActions.openInBrowser(AppInfo.privacyUrl),
            ),
          ],
        ),
        const _Group(
          children: [
            _MenuTile(
              icon: Icons.history_rounded,
              label: 'Reading history',
              onTap: AppNav.openHistory,
            ),
            _MenuTile(
              icon: Icons.newspaper_rounded,
              label: 'News sources',
              onTap: AppNav.openManageSources,
            ),
          ],
        ),
        _Group(
          children: [
            Obx(() {
              final ctrl = Get.find<NotificationController>();
              return SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: Gap.lg),
                secondary: Icon(
                  Icons.notifications_active_outlined,
                  size: 22,
                  color: p.ink,
                ),
                title: Text(
                  'New-story notifications',
                  style: context.text.bodyMedium,
                ),
                subtitle: Text(
                  ctrl.enabled.value && !ctrl.permissionGranted.value
                      ? 'Blocked in phone settings'
                      : 'From sources you follow',
                  style: context.text.bodySmall,
                ),
                value: ctrl.active,
                onChanged: ctrl.setEnabled,
              );
            }),
            const _MenuTile(
              icon: Icons.inbox_outlined,
              label: 'Notification inbox',
              onTap: AppNav.openNotifications,
            ),
            // Compiled out of release builds.
            if (kDebugMode)
              _MenuTile(
                icon: Icons.bug_report_outlined,
                label: 'Debug: test notifications',
                onTap: () =>
                    Get.find<NotificationController>().debugTriggerCheck(),
              ),
          ],
        ),
        _Group(
          children: [
            _MenuTile(
              icon: Icons.dark_mode_outlined,
              label: 'Theme',
              trailing: Obx(
                () => Text(
                  _themeLabel(prefs.themeMode.value),
                  style: context.text.labelMedium,
                ),
              ),
              onTap: () => _pickTheme(context, prefs),
            ),
            _MenuTile(
              icon: Icons.format_size_rounded,
              label: 'Text size',
              trailing: Obx(
                () => Text(
                  '${(prefs.textScale.value * 100).round()}%',
                  style: context.text.labelMedium,
                ),
              ),
              onTap: () => _pickTextSize(context, prefs),
            ),
            _MenuTile(
              icon: Icons.refresh_rounded,
              label: 'Refresh all news',
              trailing: Obx(
                () => feed.isRefreshing.value
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const SizedBox.shrink(),
              ),
              onTap: feed.reload,
            ),
          ],
        ),
        _Group(
          children: [
            _MenuTile(
              icon: Icons.info_outline_rounded,
              label: 'About',
              onTap: () => showAboutDialog(
                context: context,
                applicationName: AppInfo.fullName,
                applicationVersion: AppInfo.version,
                applicationIcon: const AppLogo(size: 44),
                children: [
                  Text(
                    'News is collected from the public RSS feeds of ${feed.allSources.length} publishers. '
                    'All content belongs to its respective publishers.',
                  ),
                  const SizedBox(height: 12),
                  const Text('Contact: ${AppInfo.contactEmail}'),
                  const Text(AppInfo.website),
                ],
              ),
            ),
          ],
        ),
        Center(
          child: Text(
            'v${AppInfo.version}',
            style: context.text.labelSmall?.copyWith(color: p.inkFaint),
          ),
        ),
      ],
    );
  }

  static String _themeLabel(ThemeMode m) => switch (m) {
        ThemeMode.light => 'Light',
        ThemeMode.dark => 'Dark',
        ThemeMode.system => 'System',
      };

  void _pickTheme(BuildContext context, PreferencesController prefs) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Obx(
          () => RadioGroup<ThemeMode>(
            groupValue: prefs.themeMode.value,
            onChanged: (m) {
              if (m != null) prefs.setThemeMode(m);
              Navigator.pop(ctx);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final m in ThemeMode.values)
                  RadioListTile<ThemeMode>(
                    value: m,
                    title: Text(_themeLabel(m)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _pickTextSize(BuildContext context, PreferencesController prefs) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.xl),
          child: Obx(
            () => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Article text size', style: ctx.text.titleMedium),
                const SizedBox(height: Gap.md),
                Text(
                  'Read the latest news, comfortably.',
                  style: ctx.text.bodyLarge?.copyWith(
                    fontSize: 17 * prefs.textScale.value,
                  ),
                ),
                Slider(
                  value: prefs.textScale.value,
                  min: 0.85,
                  max: 1.4,
                  divisions: 11,
                  onChanged: prefs.setTextScale,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: Gap.md,
          horizontal: Gap.sm,
        ),
        decoration: BoxDecoration(
          color: context.palette.card,
          borderRadius: BorderRadius.circular(Radii.md),
        ),
        child: Column(
          children: [
            Text(value, style: context.text.titleLarge),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    // Material (not a colored Container) so ListTile ink ripples are visible.
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.md),
      child: Material(
        color: context.palette.card,
        borderRadius: BorderRadius.circular(Radii.lg),
        clipBehavior: Clip.antiAlias,
        child: Column(children: children),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
    this.subtitle,
  });
  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: Gap.lg),
      leading: Icon(icon, size: 22, color: p.ink),
      title: Text(label, style: context.text.bodyMedium),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!, style: context.text.bodySmall),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailing != null) trailing!,
          const SizedBox(width: 4),
          Icon(Icons.chevron_right_rounded, color: p.inkFaint),
        ],
      ),
      onTap: onTap,
    );
  }
}
