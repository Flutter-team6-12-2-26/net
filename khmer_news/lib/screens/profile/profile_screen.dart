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

    final bgColor = isDark ? const Color(0xFF0E1117) : const Color(0xFFF1F5FA);
    final cardColor = isDark ? const Color(0xFF161C28) : Colors.white;
    final cardBorder = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.white.withValues(alpha: 0.9);
    final shadowColor = isDark
        ? Colors.black.withValues(alpha: 0.32)
        : const Color(0xFF1E3A8A).withValues(alpha: 0.07);
    final dividerColor = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.black.withValues(alpha: 0.05);

    BoxDecoration softCardDecoration({double radius = 22}) => BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: cardBorder, width: 1),
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        );

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        toolbarHeight: 68,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: bgColor,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ការកំណត់ (Settings)',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 20,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              'គ្រប់គ្រងគណនី និងព័ត៌មានខ្មែរ',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 11.5,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: softCardDecoration(radius: 20),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  newsProvider.isOffline
                      ? Icons.cloud_off_rounded
                      : Icons.verified_rounded,
                  size: 14,
                  color: newsProvider.isOffline
                      ? AppColors.warning
                      : AppColors.primary,
                ),
                const SizedBox(width: 5),
                Text(
                  newsProvider.isOffline ? 'ក្រៅបណ្តាញ' : 'អនឡាញ',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 104),
        children: [
          // 1. Profile / Guest Card (matching image 1)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: softCardDecoration(radius: 22),
            child: user != null
                ? Row(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF1D4ED8), Color(0xFF1E3A8A)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.primary.withValues(alpha: 0.25),
                                width: 3,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              user.displayName.isNotEmpty
                                  ? user.displayName[0].toUpperCase()
                                  : 'U',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Positioned(
                            right: -2,
                            bottom: -2,
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: cardColor,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: shadowColor,
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.verified_rounded,
                                size: 13,
                                color: AppColors.primary,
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
                                        .withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text(
                                    '★ សមាជិក',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFFD97706),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              user.email,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'អ្នកអានព័ត៌មានខ្មែរ • សមកាលកម្មទិន្នន័យ',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? AppColors.primaryLight
                                    : AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      Row(
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 54,
                                height: 54,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF1D4ED8),
                                      Color(0xFF1E3A8A),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.person_rounded,
                                  color: Colors.white,
                                  size: 26,
                                ),
                              ),
                              Positioned(
                                right: -2,
                                bottom: -2,
                                child: Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: cardColor,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: shadowColor,
                                        blurRadius: 6,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.edit_rounded,
                                    size: 11,
                                    color: AppColors.primary,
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
                                    Text(
                                      'អ្នកប្រើជាភ្ញៀវ',
                                      style:
                                          theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary
                                            .withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        'GUEST',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: isDark
                                              ? AppColors.primaryLight
                                              : AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  AppStrings.loginRequiredForBookmarks,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    height: 1.35,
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
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: isDark
                                      ? Colors.white
                                      : AppColors.primary,
                                  side: BorderSide(
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.16)
                                        : AppColors.primary
                                            .withValues(alpha: 0.35),
                                  ),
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

          const SizedBox(height: 14),

          // 2. 4 Mini Stat Cards (matching image 1)
          Row(
            children: [
              _MiniStatCard(
                icon: Icons.article_rounded,
                iconColor: const Color(0xFF2563EB),
                value: '${newsProvider.articles.length}',
                label: 'ព័ត៌មានថ្មី',
                subLabel: 'សរុប',
                decoration: softCardDecoration(radius: 18),
              ),
              const SizedBox(width: 8),
              _MiniStatCard(
                icon: Icons.bookmark_rounded,
                iconColor: const Color(0xFF10B981),
                value: '$bookmarkCount',
                label: 'រក្សាទុក',
                subLabel: 'អត្ថបទ',
                decoration: softCardDecoration(radius: 18),
              ),
              const SizedBox(width: 8),
              _MiniStatCard(
                icon: Icons.rss_feed_rounded,
                iconColor: const Color(0xFFF59E0B),
                value: '${RssSources.sources.length}+',
                label: 'ប្រភព',
                subLabel: 'ផ្លូវការ',
                decoration: softCardDecoration(radius: 18),
              ),
              const SizedBox(width: 8),
              _MiniStatCard(
                icon: Icons.newspaper_rounded,
                iconColor: const Color(0xFF8B5CF6),
                value: '${NewsOutlets.all.length}',
                label: 'ស្ថាប័ន',
                subLabel: 'សារព័ត៌មាន',
                decoration: softCardDecoration(radius: 18),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // 3. Section 1: ការអាន និងទិន្នន័យ
          _SectionLabel(
            emoji: '📰',
            title: 'ការអាន និងទិន្នន័យ (News & Sync)',
          ),
          const SizedBox(height: 10),
          Container(
            decoration: softCardDecoration(radius: 22),
            child: Column(
              children: [
                _SettingsSwitchRow(
                  icon: Icons.dark_mode_rounded,
                  title: AppStrings.darkMode,
                  subtitle: themeProvider.isDarkMode
                      ? 'បើកដំណើរការទម្រង់ងងឹត'
                      : 'ប្រើទម្រង់ភ្លឺ (Light Mode)',
                  value: themeProvider.isDarkMode,
                  onChanged: themeProvider.toggleTheme,
                ),
                Divider(height: 1, indent: 64, endIndent: 16, color: dividerColor),
                _SettingsActionRow(
                  icon: Icons.support_agent_rounded,
                  title: 'ទំនាក់ទំនងសារព័ត៌មាន',
                  subtitle: 'បញ្ជីទំនាក់ទំនងស្ថាប័នផ្លូវការ',
                  badgeText: '${NewsOutlets.all.length} ស្ថាប័ន',
                  onTap: () => _showOutletsDirectory(context),
                ),
                Divider(height: 1, indent: 64, endIndent: 16, color: dividerColor),
                _SettingsActionRow(
                  icon: Icons.sync_rounded,
                  title: 'ធ្វើបច្ចុប្បន្នភាពទិន្នន័យថ្មី',
                  subtitle: 'ទាញយកព័ត៌មានថ្មីៗពីប្រភពទាំងអស់',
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
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 4. Section 2: បទពិសោធន៍ប្រើប្រាស់ (Preferences)
          _SectionLabel(
            emoji: '⚙️',
            title: 'បទពិសោធន៍ប្រើប្រាស់ (Preferences)',
          ),
          const SizedBox(height: 10),
          Container(
            decoration: softCardDecoration(radius: 22),
            child: Column(
              children: [
                _SettingsActionRow(
                  icon: Icons.share_rounded,
                  title: 'ចែករំលែកកម្មវិធី',
                  subtitle: 'ណែនាំកម្មវិធីព័ត៌មានខ្មែរទៅកាន់មិត្តភក្តិ',
                  onTap: () {
                    SharePlus.instance.share(
                      ShareParams(
                        text:
                            '${AppStrings.appName} — ${AppStrings.appSubtitle}',
                      ),
                    );
                  },
                ),
                Divider(height: 1, indent: 64, endIndent: 16, color: dividerColor),
                _SettingsActionRow(
                  icon: Icons.info_outline_rounded,
                  title: 'អំពីកម្មវិធី',
                  subtitle: 'ព័ត៌មានខ្មែរ កំណែ 1.0.0',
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
                  Divider(
                    height: 1,
                    indent: 64,
                    endIndent: 16,
                    color: dividerColor,
                  ),
                  _SettingsActionRow(
                    icon: Icons.logout_rounded,
                    iconColor: AppColors.error,
                    title: AppStrings.logout,
                    titleColor: AppColors.error,
                    subtitle: 'ចាកចេញពីគណនីបច្ចុប្បន្ន',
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
          ),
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

class _SectionLabel extends StatelessWidget {
  final String emoji;
  final String title;

  const _SectionLabel({required this.emoji, required this.title});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Text(
            title,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.primaryLight : const Color(0xFF1E3A8A),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  final String subLabel;
  final BoxDecoration decoration;

  const _MiniStatCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    required this.subLabel,
    required this.decoration,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: decoration,
        child: Column(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 15),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                fontSize: 15.5,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
            Text(
              subLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 9.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSwitchRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitchRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          _SoftIconOrb(icon: icon),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor:
                isDark ? AppColors.primary : const Color(0xFF1E3A8A),
          ),
        ],
      ),
    );
  }
}

class _SettingsActionRow extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String title;
  final Color? titleColor;
  final String subtitle;
  final String? badgeText;
  final VoidCallback onTap;

  const _SettingsActionRow({
    required this.icon,
    this.iconColor,
    required this.title,
    this.titleColor,
    required this.subtitle,
    this.badgeText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            _SoftIconOrb(icon: icon, iconColor: iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: titleColor,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            if (badgeText != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : const Color(0xFFEEF3FA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      badgeText!,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.primaryLight
                            : const Color(0xFF1E3A8A),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: isDark
                          ? AppColors.primaryLight
                          : const Color(0xFF1E3A8A),
                    ),
                  ],
                ),
              )
            else
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurfaceVariant,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}

class _SoftIconOrb extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;

  const _SoftIconOrb({required this.icon, this.iconColor});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tint = iconColor ??
        (isDark ? AppColors.primaryLight : const Color(0xFF1E3A8A));

    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: iconColor != null
            ? iconColor!.withValues(alpha: 0.12)
            : (isDark
                ? Colors.white.withValues(alpha: 0.07)
                : const Color(0xFFEEF3FA)),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: tint, size: 18),
    );
  }
}
