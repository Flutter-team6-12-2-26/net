import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/news_outlets.dart';
import '../../core/constants/rss_sources.dart';
import '../../providers/auth_provider.dart';
import '../../providers/bookmark_provider.dart';
import '../../providers/news_provider.dart';
import '../../providers/theme_provider.dart';
import '../auth/login_screen.dart';
import '../auth/register_screen.dart';
import '../detail/outlet_detail_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final auth = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final newsProvider = context.watch<NewsProvider>();
    final bookmarkCount = context.watch<BookmarkProvider>().bookmarks.length;
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 60,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: isDark
            ? const Color(0xFF0E1117)
            : AppColors.lightBackground,
        title: const Text(
          AppStrings.profile,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.06)
                  : AppColors.lightSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : AppColors.lightBorder,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 4,
                  backgroundColor: newsProvider.isOffline
                      ? AppColors.warning
                      : AppColors.success,
                ),
                const SizedBox(width: 6),
                Text(
                  newsProvider.isOffline ? 'ក្រៅបណ្តាញ' : 'អនឡាញ',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          // 1. Modern Profile / Guest Header Card with subtle decorative circles
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark
                          ? [const Color(0xFF1D263B), const Color(0xFF121826)]
                          : [AppColors.primary, const Color(0xFF254EDB)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: isDark ? 0.08 : 0.15),
                    ),
                  ),
                  child: user != null
                      ? Row(
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: Colors.white.withValues(alpha: 0.2),
                              child: Text(
                                user.displayName.isNotEmpty
                                    ? user.displayName[0].toUpperCase()
                                    : 'U',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user.displayName,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    user.email,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.8),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                CircleAvatar(
                                  radius: 22,
                                  backgroundColor: Colors.white24,
                                  child: Icon(
                                    Icons.person_outline_rounded,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'សួស្តី! អ្នកកំពុងប្រើជាភ្ញៀវ',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              AppStrings.loginRequiredForBookmarks,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton.icon(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: AppColors.primary,
                                    ),
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => const LoginScreen(),
                                        ),
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.login_rounded,
                                      size: 18,
                                    ),
                                    label: const Text(AppStrings.login),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      side: BorderSide(
                                        color: Colors.white.withValues(alpha: 0.5),
                                      ),
                                    ),
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => const RegisterScreen(),
                                        ),
                                      );
                                    },
                                    child: const Text(AppStrings.register),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                ),
                Positioned(
                  right: -24,
                  top: -24,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 2. Activity Stats Row
          Row(
            children: [
              _StatCard(
                icon: Icons.article_outlined,
                value: '${newsProvider.articles.length}',
                label: 'ព័ត៌មានថ្មី',
              ),
              const SizedBox(width: 10),
              _StatCard(
                icon: Icons.bookmark_border_rounded,
                value: '$bookmarkCount',
                label: 'បានរក្សាទុក',
              ),
              const SizedBox(width: 10),
              _StatCard(
                icon: Icons.rss_feed_rounded,
                value: '${RssSources.sources.length}+',
                label: 'ប្រភពផ្លូវការ',
              ),
            ],
          ),

          const SizedBox(height: 18),

          // 3. Settings & New Features Card
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.07)
                    : AppColors.lightBorder,
              ),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const _StyledIconBadge(
                    icon: Icons.dark_mode_outlined,
                  ),
                  title: const Text(AppStrings.darkMode),
                  subtitle: Text(
                    themeProvider.isDarkMode ? 'បើកដំណើរការ' : 'បិទ',
                    style: theme.textTheme.bodySmall,
                  ),
                  value: themeProvider.isDarkMode,
                  onChanged: themeProvider.toggleTheme,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const _StyledIconBadge(
                    icon: Icons.support_agent_rounded,
                  ),
                  title: const Text('ទំនាក់ទំនងសារព័ត៌មាន'),
                  subtitle: Text('${NewsOutlets.all.length} ស្ថាប័នព័ត៌មានផ្លូវការ'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showOutletsDirectory(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const _StyledIconBadge(
                    icon: Icons.sync_rounded,
                  ),
                  title: const Text('ធ្វើបច្ចុប្បន្នភាពទិន្នន័យថ្មី'),
                  subtitle: const Text('ទាញយកព័ត៌មានថ្មីៗពីប្រភពទាំងអស់'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    await newsProvider.loadNews();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('បានធ្វើបច្ចុប្បន្នភាពព័ត៌មានរួចរាល់'),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const _StyledIconBadge(
                    icon: Icons.share_outlined,
                  ),
                  title: const Text('ចែករំលែកកម្មវិធី'),
                  subtitle: const Text('ណែនាំកម្មវិធីព័ត៌មានខ្មែរទៅកាន់មិត្តភក្តិ'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    SharePlus.instance.share(
                      ShareParams(
                        text:
                            '${AppStrings.appName} — ${AppStrings.appSubtitle}',
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const _StyledIconBadge(
                    icon: Icons.info_outline_rounded,
                  ),
                  title: const Text('អំពីកម្មវិធី'),
                  subtitle: const Text('ព័ត៌មានខ្មែរ កំណែ 1.0.0'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: AppStrings.appName,
                      applicationVersion: '1.0.0',
                      applicationIcon: const Icon(
                        Icons.newspaper_rounded,
                        size: 36,
                        color: AppColors.primary,
                      ),
                      children: const [
                        Text(
                          'កម្មវិធីអានព័ត៌មានខ្មែរ ដែលប្រមូលព័ត៌មានពី RSS, Telegram និង YouTube ដោយប្រើប្រាស់ Gemini AI សង្ខេប និងបកប្រែជាភាសាខ្មែរ។',
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),

          if (user != null) ...[
            const SizedBox(height: 12),
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: ListTile(
                leading: const _StyledIconBadge(
                  icon: Icons.logout_rounded,
                  iconColor: AppColors.error,
                ),
                title: const Text(
                  AppStrings.logout,
                  style: TextStyle(
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () async {
                  await auth.signOut();
                  if (context.mounted) {
                    context.read<BookmarkProvider>().bindUser(null);
                  }
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showOutletsDirectory(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(
            'ស្ថាប័នសារព័ត៌មានផ្លូវការ',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...NewsOutlets.all.map(
            (outlet) => ListTile(
              leading: CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                child: Text(
                  outlet.shortName,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
              title: Text(outlet.name),
              subtitle: Text(outlet.phone),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => OutletDetailScreen(outlet: outlet),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: theme.cardTheme.color ?? theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.07)
                : AppColors.lightBorder,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.07)
                    : AppColors.lightBackground,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : AppColors.lightBorder,
                ),
              ),
              child: Icon(icon, color: theme.colorScheme.onSurface, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StyledIconBadge extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;

  const _StyledIconBadge({required this.icon, this.iconColor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.07)
            : AppColors.lightBackground,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : AppColors.lightBorder,
        ),
      ),
      child: Icon(
        icon,
        color: iconColor ?? theme.colorScheme.onSurface,
        size: 20,
      ),
    );
  }
}
