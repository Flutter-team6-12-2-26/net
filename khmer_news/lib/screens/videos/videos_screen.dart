import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/article.dart';
import '../../providers/bookmark_provider.dart';
import '../../providers/news_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/loading_shimmer.dart';
import '../detail/article_detail_screen.dart';

class VideosScreen extends StatefulWidget {
  const VideosScreen({super.key});

  @override
  State<VideosScreen> createState() => _VideosScreenState();
}

class _VideosScreenState extends State<VideosScreen> {
  static const List<({String label, String keyword})> _channels = [
    (label: 'ទាំងអស់', keyword: ''),
    (label: 'Fresh News', keyword: 'fresh'),
    (label: 'PNN', keyword: 'pnn'),
    (label: 'កម្ពុជាថ្មី', keyword: 'kampuchea'),
    (label: 'VOA ខ្មែរ', keyword: 'voa'),
    (label: 'RFA ខ្មែរ', keyword: 'rfa'),
    (label: 'BTV', keyword: 'btv'),
    (label: 'BBC', keyword: 'bbc'),
  ];

  int _selectedChannelIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<NewsProvider>().loadVideos();
    });
  }

  List<Article> _filterVideos(List<Article> allVideos) {
    final keyword = _channels[_selectedChannelIndex].keyword;
    if (keyword.isEmpty) return allVideos;

    return allVideos.where((a) {
      final text = '${a.source} ${a.title}'.toLowerCase();
      return text.contains(keyword);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final newsProvider = context.watch<NewsProvider>();
    final videos = _filterVideos(newsProvider.videos);
    final todayText = DateFormatter.formatFull(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 58,
        titleSpacing: 16,
        backgroundColor: isDark
            ? const Color(0xFF0E1117)
            : AppColors.lightBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.secondary, Color(0xFFD91E48)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: Colors.white.withValues(alpha: isDark ? 0.16 : 0.22),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.secondary.withValues(alpha: 0.26),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 21,
              ),
            ),
            const SizedBox(width: 11),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'វីដេអូព័ត៌មាន',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 19.5,
                    letterSpacing: -0.3,
                    height: 1.15,
                  ),
                ),
                Text(
                  'ផ្សាយផ្ទាល់ • YouTube',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? const Color(0xFFFF6B81)
                        : AppColors.secondary,
                    height: 1.2,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AppColors.secondary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${videos.length} វីដេអូ',
                  style: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Channel Filter Strip (Minimal Editorial Underline)
          Container(
            height: 44,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.07)
                      : Colors.black.withValues(alpha: 0.06),
                ),
              ),
            ),
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _channels.length,
              separatorBuilder: (_, _) => const SizedBox(width: 22),
              itemBuilder: (context, index) {
                final channel = _channels[index];
                final isSelected = index == _selectedChannelIndex;
                final activeColor =
                    isDark ? const Color(0xFF60A5FA) : AppColors.primary;

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _selectedChannelIndex = index),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: Text(
                          channel.label,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected
                                ? (isDark ? Colors.white : AppColors.primary)
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        height: 2.5,
                        width: isSelected ? 26 : 0,
                        decoration: BoxDecoration(
                          color: activeColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // Live Status Row (Clean, box-free)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 3.5,
                  backgroundColor: AppColors.secondary,
                ),
                const SizedBox(width: 7),
                const Text(
                  'ផ្សាយផ្ទាល់ • YouTube',
                  style: TextStyle(
                    color: AppColors.secondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  todayText,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          // Video List
          Expanded(
            child: newsProvider.isLoading && videos.isEmpty
                ? const LoadingShimmer()
                : videos.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.smart_display_outlined,
                              size: 52,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 12),
                            const Text('មិនទាន់មានវីដេអូក្នុងឆានែលនេះទេ'),
                            const SizedBox(height: 12),
                            FilledButton.icon(
                              onPressed: newsProvider.loadVideos,
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('ទាញយកវីដេអូ'),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: newsProvider.loadVideos,
                        child: ListView.builder(
                          padding: const EdgeInsets.only(top: 4, bottom: 96),
                          itemCount: videos.length,
                          itemBuilder: (context, index) {
                            final article = videos[index];
                            return _ModernVideoCard(
                              article: article,
                              isLatest: index == 0,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ArticleDetailScreen(
                                      article: article,
                                      autoPlayVideo: true,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _ModernVideoCard extends StatelessWidget {
  final Article article;
  final bool isLatest;
  final VoidCallback onTap;

  const _ModernVideoCard({
    required this.article,
    required this.isLatest,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bookmarkProvider = context.watch<BookmarkProvider>();
    final isBookmarked = bookmarkProvider.isBookmarked(article.id);
    final accentColor = isDark ? const Color(0xFF8AB0FF) : AppColors.primary;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : AppColors.lightBorder,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: article.imageUrl != null
                      ? CachedNetworkImage(
                          imageUrl: article.imageUrl!,
                          fit: BoxFit.cover,
                          placeholder: (_, _) => Container(
                            color: theme.colorScheme.surfaceContainerHighest,
                          ),
                          errorWidget: (_, _, _) => Container(
                            color: AppColors.primary,
                            child: const Icon(
                              Icons.play_circle_outline_rounded,
                              color: Colors.white,
                              size: 48,
                            ),
                          ),
                        )
                      : Container(
                          color: AppColors.primary,
                          child: const Icon(
                            Icons.play_circle_outline_rounded,
                            color: Colors.white,
                            size: 48,
                          ),
                        ),
                ),
                if (isLatest)
                  const Positioned(
                    top: 14,
                    left: 16,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 3.5,
                          backgroundColor: AppColors.secondary,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'ថ្មីបំផុត',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            shadows: [
                              Shadow(color: Colors.black87, blurRadius: 8),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                Positioned(
                  bottom: 12,
                  right: 12,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.72),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.85),
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.source,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: accentColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    article.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 14,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        DateFormatter.formatRelative(article.publishedAt),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.share_outlined, size: 19),
                        onPressed: () {
                          SharePlus.instance.share(
                            ShareParams(
                              text: '${article.title}\n${article.link}',
                            ),
                          );
                        },
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          size: 20,
                          color: isBookmarked ? AppColors.secondary : null,
                        ),
                        onPressed: () =>
                            bookmarkProvider.toggleBookmark(article),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
