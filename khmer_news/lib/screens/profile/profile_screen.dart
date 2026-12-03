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

    final bgColor =
        isDark ? const Color(0xFF0E1117) : AppColors.lightBackground;
    final hairlineColor = isDark
        ? Colors.white.withValues(alpha: 0.07)
        : Colors.black.withValues(alpha: 0.06);
    final profileSurface = isDark
        ? const Color(0xFF151C28)
        : Colors.white;
    final accentColor = isDark ? AppColors.primaryLight : AppColors.primary;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        toolbarHeight: 58,
        titleSpacing: 16,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: bgColor,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? const [Color(0xFF2563EB), Color(0xFF1E40AF)]
                      : const [AppColors.primary, Color(0xFF1D4ED8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: Colors.white.withValues(alpha: isDark ? 0.16 : 0.22),
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2563EB).withValues(alpha: 0.24),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.manage_accounts_rounded,
                color: Colors.white,
                size: 19,
              ),
            ),
            const SizedBox(width: 11),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'គណនី និងការកំណត់',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 19.5,
                    letterSpacing: -0.3,
                    height: 1.15,
                  ),
                ),
                Text(
                  'គ្រប់គ្រងគណនី និងព័ត៌មាន',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: accentColor,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ],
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
        padding: const EdgeInsets.fromLTRB(0, 6, 0, 104),
        children: [
          // 1. Sleek Profile Banner matching app editorial palette
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: profileSurface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: hairlineColor),
              boxShadow: isDark
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: user != null
                ? Row(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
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
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Positioned(
                            right: -1,
                            bottom: -1,
                            child: Container(
                              width: 19,
                              height: 19,
                              decoration: BoxDecoration(
                                color: profileSurface,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.verified_rounded,
                                size: 14,
                                color: accentColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    user.displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF59E0B)
                                        .withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text(
                                    '★ សមាជិក',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFFFBBF24),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user.email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'អ្នកអានព័ត៌មានខ្មែរ • សមកាលកម្មទិន្នន័យ',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: accentColor,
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
                              color: accentColor,
                              size: 22,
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
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  AppStrings.loginRequiredForBookmarks,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 40,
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
                                icon: const Icon(Icons.login_rounded, size: 17),
                                label: const Text(
                                  AppStrings.login,
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: SizedBox(
                              height: 40,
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
                                      builder: (_) => const LoginScreen(
                                        initialRegisterMode: true,
                                      ),
                                    ),
                                  );
                                },
                                child: const Text(
                                  AppStrings.register,
                                  style: TextStyle(fontWeight: FontWeight.w700),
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

          // 2. Clean 4-Column Stats Strip (no heavy boxes)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                _StatColumn(
                  value: '${newsProvider.articles.length}',
                  label: 'ព័ត៌មានថ្មី',
                ),
                Container(width: 1, height: 26, color: hairlineColor),
                _StatColumn(
                  value: '$bookmarkCount',
                  label: 'រក្សាទុក',
                ),
                Container(width: 1, height: 26, color: hairlineColor),
                _StatColumn(
                  value: '${RssSources.sources.length}+',
                  label: 'ប្រភព',
                ),
                Container(width: 1, height: 26, color: hairlineColor),
                _StatColumn(
                  value: '${NewsOutlets.all.length}',
                  label: 'ស្ថាប័ន',
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          Divider(height: 1, thickness: 1, color: hairlineColor),

          // 3. Section 1: ការអាន និងទិន្នន័យ
          const _SectionHeader(title: 'ការអាន និងទិន្នន័យ'),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            secondary: const _SoftCircleIcon(icon: Icons.dark_mode_rounded),
            title: const Text(
              AppStrings.darkMode,
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
            ),
            subtitle: Text(
              themeProvider.isDarkMode ? 'បើកដំណើរការទម្រង់ងងឹត' : 'បិទ',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            value: themeProvider.isDarkMode,
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.primary,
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
              'បញ្ជីទំនាក់ទំនងស្ថាប័នផ្លូវការ',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${NewsOutlets.all.length} ស្ថាប័ន',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: accentColor,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(
                  Icons.chevron_right_rounded,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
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

          const SizedBox(height: 8),
          Divider(height: 1, thickness: 1, color: hairlineColor),

          // 4. Section 2: បទពិសោធន៍ប្រើប្រាស់
          const _SectionHeader(title: 'បទពិសោធន៍ប្រើប្រាស់'),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            leading: const _SoftCircleIcon(icon: Icons.share_rounded),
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
              subtitle: Text(
                'ចាកចេញពីគណនីបច្ចុប្បន្ន',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.error,
              ),
              onTap: () async {
                await auth.signOut();
                if (!context.mounted) return;
                context.read<BookmarkProvider>().bindUser(null);
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (_) => const LoginScreen(isGate: true),
                  ),
                  (_) => false,
                );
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

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 15,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String value;
  final String label;

  const _StatColumn({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tint = iconColor ??
        (isDark ? Colors.white.withValues(alpha: 0.88) : AppColors.primary);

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
      child: Icon(icon, color: tint, size: 18),
    );
  }
}
