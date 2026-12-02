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

    final hairlineColor = isDark
        ? Colors.white.withValues(alpha: 0.07)
        : Colors.black.withValues(alpha: 0.06);
    final softSurface = isDark
        ? Colors.white.withValues(alpha: 0.04)
        : Colors.black.withValues(alpha: 0.03);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 58,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor:
            isDark ? const Color(0xFF0E1117) : AppColors.lightBackground,
        title: const Text(
          AppStrings.profile,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 22,
            letterSpacing: -0.3,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: newsProvider.isOffline
                        ? AppColors.warning
                        : AppColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  newsProvider.isOffline ? 'ក្រៅបណ្តាញ' : 'អនឡាញ',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(0, 6, 0, 100),
        children: [
          // 1. Clean Editorial Profile / Guest Section
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: softSurface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: user != null
                ? Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, Color(0xFF3B6EF6)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          user.displayName.isNotEmpty
                              ? user.displayName[0].toUpperCase()
                              : 'U',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.displayName,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user.email,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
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
                      Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(
                                alpha: isDark ? 0.16 : 0.10,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.person_outline_rounded,
                              size: 22,
                              color: isDark
                                  ? AppColors.primaryLight
                                  : AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'សួស្តី! អ្នកកំពុងប្រើជាភ្ញៀវ',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15.5,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  AppStrings.loginRequiredForBookmarks,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 42,
                              child: FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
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
                                  size: 17,
                                ),
                                label: const Text(
                                  AppStrings.login,
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: SizedBox(
                              height: 42,
                              child: TextButton(
                                style: TextButton.styleFrom(
                                  backgroundColor: isDark
                                      ? Colors.white.withValues(alpha: 0.08)
                                      : Colors.black.withValues(alpha: 0.05),
                                  foregroundColor: theme.colorScheme.onSurface,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const RegisterScreen(),
                                    ),
                                  );
                                },
                                child: const Text(
                                  AppStrings.register,
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),

          const SizedBox(height: 18),

          // 2. Clean 3-Column Stats Strip (no boxed borders)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                _StatItem(
                  value: '${newsProvider.articles.length}',
                  label: 'ព័ត៌មានថ្មី',
                ),
                Container(width: 1, height: 28, color: hairlineColor),
                _StatItem(
                  value: '$bookmarkCount',
                  label: 'បានរក្សាទុក',
                ),
                Container(width: 1, height: 28, color: hairlineColor),
                _StatItem(
                  value: '${RssSources.sources.length}+',
                  label: 'ប្រភពផ្លូវការ',
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),
          Divider(height: 1, thickness: 1, color: hairlineColor),

          // 3. Section Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
            child: Row(
              children: [
                Container(
                  width: 3,
                  height: 16,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'ការកំណត់ និងព័ត៌មាន',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          // 4. Clean Box-Free Settings List
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            secondary: const _SoftCircleIcon(icon: Icons.dark_mode_outlined),
            title: const Text(
              AppStrings.darkMode,
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
            ),
            subtitle: Text(
              themeProvider.isDarkMode ? 'បើកដំណើរការ' : 'បិទ',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            value: themeProvider.isDarkMode,
            onChanged: themeProvider.toggleTheme,
          ),
          Divider(height: 1, indent: 64, endIndent: 16, color: hairlineColor),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            leading: const _SoftCircleIcon(icon: Icons.support_agent_rounded),
            title: const Text(
              'ទំនាក់ទំនងសារព័ត៌មាន',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
            ),
            subtitle: Text(
              '${NewsOutlets.all.length} ស្ថាប័នព័ត៌មានផ្លូវការ',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            onTap: () => _showOutletsDirectory(context),
          ),
          Divider(height: 1, indent: 64, endIndent: 16, color: hairlineColor),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            leading: const _SoftCircleIcon(icon: Icons.sync_rounded),
            title: const Text(
              'ធ្វើបច្ចុប្បន្នភាពទិន្នន័យថ្មី',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
            ),
            subtitle: Text(
              'ទាញយកព័ត៌មានថ្មីៗពីប្រភពទាំងអស់',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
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
          Divider(height: 1, indent: 64, endIndent: 16, color: hairlineColor),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            leading: const _SoftCircleIcon(icon: Icons.share_outlined),
            title: const Text(
              'ចែករំលែកកម្មវិធី',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
            ),
            subtitle: Text(
              'ណែនាំកម្មវិធីព័ត៌មានខ្មែរទៅកាន់មិត្តភក្តិ',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            onTap: () {
              SharePlus.instance.share(
                ShareParams(
                  text: '${AppStrings.appName} — ${AppStrings.appSubtitle}',
                ),
              );
            },
          ),
          Divider(height: 1, indent: 64, endIndent: 16, color: hairlineColor),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            leading: const _SoftCircleIcon(icon: Icons.info_outline_rounded),
            title: const Text(
              'អំពីកម្មវិធី',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
            ),
            subtitle: Text(
              'ព័ត៌មានខ្មែរ កំណែ 1.0.0',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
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

          if (user != null) ...[
            Divider(height: 1, indent: 64, endIndent: 16, color: hairlineColor),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              leading: const _SoftCircleIcon(
                icon: Icons.logout_rounded,
                iconColor: AppColors.error,
              ),
              title: const Text(
                AppStrings.logout,
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w600,
                  fontSize: 14.5,
                ),
              ),
              onTap: () async {
                await auth.signOut();
                if (context.mounted) {
                  context.read<BookmarkProvider>().bindUser(null);
                }
              },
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

class _StatItem extends StatelessWidget {
  final String value;
  final String label;

  const _StatItem({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _SoftCircleIcon extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;

  const _SoftCircleIcon({required this.icon, this.iconColor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tint = iconColor ??
        (isDark ? Colors.white.withValues(alpha: 0.85) : AppColors.primary);

    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: iconColor != null
            ? iconColor!.withValues(alpha: 0.12)
            : (isDark
                ? Colors.white.withValues(alpha: 0.06)
                : AppColors.primary.withValues(alpha: 0.08)),
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        color: tint,
        size: 18,
      ),
    );
  }
}
