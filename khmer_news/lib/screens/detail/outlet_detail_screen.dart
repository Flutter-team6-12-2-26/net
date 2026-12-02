import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/news_outlets.dart';
import '../../providers/news_provider.dart';
import '../../widgets/news_card.dart';
import 'article_detail_screen.dart';

class OutletDetailScreen extends StatelessWidget {
  final NewsOutlet outlet;

  const OutletDetailScreen({super.key, required this.outlet});

  Future<void> _launch(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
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
    final allArticles = context.watch<NewsProvider>().articles;

    final outletArticles = allArticles.where((article) {
      final src = article.source.toLowerCase();
      return outlet.matchKeywords.any((kw) => src.contains(kw.toLowerCase()));
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text(outlet.name)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          // Header Banner
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  outlet.accentColor,
                  outlet.accentColor.withValues(alpha: 0.78),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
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
                              fontSize: 14,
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
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            outlet.category,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 13,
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
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          // Contact Info Card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'ព័ត៌មានទំនាក់ទំនងសារព័ត៌មាន',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : AppColors.lightBorder,
              ),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: const Text('លេខទូរស័ព្ទទំនាក់ទំនង'),
                  subtitle: Text(outlet.phone),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'ចម្លងលេខ',
                        icon: const Icon(Icons.copy_rounded, size: 19),
                        onPressed: () =>
                            _copyText(context, outlet.phone, 'លេខទូរស័ព្ទ'),
                      ),
                      IconButton(
                        tooltip: 'ហៅទូរស័ព្ទ',
                        icon: const Icon(Icons.call_rounded, size: 20),
                        onPressed: () =>
                            _launch('tel:${outlet.phone.replaceAll(' ', '')}'),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text('អ៊ីមែល'),
                  subtitle: Text(outlet.email),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () => _launch('mailto:${outlet.email}'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language_rounded),
                  title: const Text('គេហទំព័រផ្លូវការ'),
                  subtitle: Text(outlet.website),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () => _launch(outlet.website),
                ),
                if (outlet.telegram != null) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.send_rounded),
                    title: const Text('ឆានែល Telegram'),
                    subtitle: Text(outlet.telegram!),
                    trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                    onTap: () => _launch(outlet.telegram!),
                  ),
                ],
                if (outlet.youtube != null) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.smart_display_outlined),
                    title: const Text('ឆានែល YouTube'),
                    subtitle: Text(outlet.youtube!),
                    trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                    onTap: () => _launch(outlet.youtube!),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Outlet's Articles
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'អត្ថបទពី ${outlet.name} (${outletArticles.length})',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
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
