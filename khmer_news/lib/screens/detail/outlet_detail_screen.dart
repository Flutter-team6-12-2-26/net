import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/news_outlets.dart';
import '../../models/article.dart';
import '../../providers/news_provider.dart';
import '../../widgets/news_card.dart';
import 'article_detail_screen.dart';

class OutletDetailScreen extends StatelessWidget {
  final NewsOutlet outlet;

  const OutletDetailScreen({super.key, required this.outlet});

  Future<void> _launch(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final isWebLink = uri.scheme == 'http' || uri.scheme == 'https';
    try {
      final launched = await launchUrl(
        uri,
        mode: isWebLink
            ? LaunchMode.platformDefault
            : LaunchMode.externalApplication,
        webOnlyWindowName: isWebLink ? '_blank' : null,
      );
      if (!launched && context.mounted) {
        await _copyText(context, url, 'តំណភ្ជាប់');
      }
    } catch (_) {
      if (context.mounted) {
        await _copyText(context, url, 'តំណភ្ជាប់');
      }
    }
  }

  Future<void> _copyText(BuildContext context, String text, String label) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('បានចម្លង $label ($text)')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final newsProvider = context.watch<NewsProvider>();

    final Map<String, Article> merged = {};
    for (final item in [...newsProvider.articles, ...newsProvider.videos]) {
      merged[item.id] = item;
    }

    final outletArticles = merged.values.where((article) {
      final src = article.source.toLowerCase();
      return outlet.matchKeywords.any((kw) => src.contains(kw.toLowerCase()));
    }).toList()
      ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));

    final bgColor =
        isDark ? const Color(0xFF0E1117) : AppColors.lightBackground;
    final hairlineColor = isDark
        ? Colors.white.withValues(alpha: 0.07)
        : Colors.black.withValues(alpha: 0.06);
    final accentColor = isDark ? const Color(0xFF60A5FA) : AppColors.primary;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        toolbarHeight: 58,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: bgColor,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Flexible(
                  child: Text(
                    outlet.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18.5,
                      letterSpacing: -0.2,
                      height: 1.15,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.verified_rounded, size: 16, color: accentColor),
              ],
            ),
            Text(
              outlet.category,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: accentColor,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 36),
        children: [
          // 1. Sleek Header Banner
          Container(
            margin: const EdgeInsets.fromLTRB(16, 6, 16, 14),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  outlet.accentColor,
                  outlet.accentColor.withValues(alpha: 0.80),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.14),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: CachedNetworkImage(
                        imageUrl: outlet.logoUrl,
                        fit: BoxFit.contain,
                        errorWidget: (_, _, _) => Center(
                          child: Text(
                            outlet.shortName,
                            style: TextStyle(
                              color: outlet.accentColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            outlet.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${outlet.category} • ស្ថាប័នផ្លូវការ',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.88),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  outlet.description,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          // 2. Contact Info Section (Clean Box-Free List matching ProfileScreen)
          const _SectionHeader(title: 'ព័ត៌មានទំនាក់ទំនងសារព័ត៌មាន'),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            leading: const _SoftCircleIcon(icon: Icons.phone_outlined),
            title: const Text(
              'លេខទូរស័ព្ទទំនាក់ទំនង',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
            ),
            subtitle: Text(
              outlet.phone,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'ចម្លងលេខ',
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  onPressed: () =>
                      _copyText(context, outlet.phone, 'លេខទូរស័ព្ទ'),
                ),
                IconButton(
                  tooltip: 'ហៅទូរស័ព្ទ',
                  icon: Icon(Icons.call_rounded, size: 19, color: accentColor),
                  onPressed: () => _launch(
                    context,
                    'tel:${outlet.phone.replaceAll(' ', '')}',
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, indent: 64, endIndent: 16, color: hairlineColor),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            leading: const _SoftCircleIcon(icon: Icons.email_outlined),
            title: const Text(
              'អ៊ីមែល',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
            ),
            subtitle: Text(
              outlet.email,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'ចម្លងអ៊ីមែល',
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  onPressed: () =>
                      _copyText(context, outlet.email, 'អ៊ីមែល'),
                ),
                Icon(
                  Icons.open_in_new_rounded,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
            onTap: () => _launch(context, 'mailto:${outlet.email}'),
          ),
          Divider(height: 1, indent: 64, endIndent: 16, color: hairlineColor),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            leading: const _SoftCircleIcon(icon: Icons.language_rounded),
            title: const Text(
              'គេហទំព័រផ្លូវការ',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
            ),
            subtitle: Text(
              outlet.website,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            trailing: Icon(
              Icons.open_in_new_rounded,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            onTap: () => _launch(context, outlet.website),
          ),
          if (outlet.telegram != null) ...[
            Divider(height: 1, indent: 64, endIndent: 16, color: hairlineColor),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              leading: const _SoftCircleIcon(icon: Icons.send_rounded),
              title: const Text(
                'ឆានែល Telegram',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
              ),
              subtitle: Text(
                outlet.telegram!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              trailing: Icon(
                Icons.open_in_new_rounded,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              onTap: () => _launch(context, outlet.telegram!),
            ),
          ],
          if (outlet.youtube != null) ...[
            Divider(height: 1, indent: 64, endIndent: 16, color: hairlineColor),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              leading: const _SoftCircleIcon(icon: Icons.smart_display_outlined),
              title: const Text(
                'ឆានែល YouTube',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
              ),
              subtitle: Text(
                outlet.youtube!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              trailing: Icon(
                Icons.open_in_new_rounded,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              onTap: () => _launch(context, outlet.youtube!),
            ),
          ],

          const SizedBox(height: 12),
          Divider(height: 1, thickness: 1, color: hairlineColor),

          // 3. Outlet's Articles & Videos
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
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
                Expanded(
                  child: Text(
                    'អត្ថបទពី ${outlet.name}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${outletArticles.length} អត្ថបទ',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (outletArticles.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'មិនទាន់មានអត្ថបទថ្មីពី ${outlet.name} នៅក្នុងបញ្ជីបច្ចុប្បន្នទេ',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            ...outletArticles.map(
              (article) => NewsCard(
                article: article,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ArticleDetailScreen(article: article),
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
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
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

class _SoftCircleIcon extends StatelessWidget {
  final IconData icon;

  const _SoftCircleIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tint =
        isDark ? Colors.white.withValues(alpha: 0.88) : AppColors.primary;

    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.06)
            : AppColors.primary.withValues(alpha: 0.08),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: tint, size: 18),
    );
  }
}
