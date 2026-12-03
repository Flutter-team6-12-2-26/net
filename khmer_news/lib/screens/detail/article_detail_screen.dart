import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/article.dart';
import '../../providers/bookmark_provider.dart';
import '../../providers/news_provider.dart';
import '../../widgets/news_card.dart';
import '../../widgets/youtube_embed_player.dart';

class ArticleDetailScreen extends StatefulWidget {
  final Article article;
  final bool autoPlayVideo;

  const ArticleDetailScreen({
    super.key,
    required this.article,
    this.autoPlayVideo = false,
  });

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  final _scrollController = ScrollController();
  double _fontSize = 16.5;
  double _scrollProgress = 0.0;
  late bool _isPlayingVideo;

  @override
  void initState() {
    super.initState();
    _isPlayingVideo = _youtubeId != null;
    _scrollController.addListener(_updateProgress);
  }

  void _updateProgress() {
    if (!_scrollController.hasClients) return;
    final max = _scrollController.position.maxScrollExtent;
    if (max <= 0) return;
    final next = (_scrollController.offset / max).clamp(0.0, 1.0);
    if ((next - _scrollProgress).abs() > 0.01) {
      setState(() => _scrollProgress = next);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  bool get _isVideo {
    final link = widget.article.link.toLowerCase();
    return link.contains('youtube.com') || link.contains('youtu.be');
  }

  String? get _youtubeId => extractYouTubeId(widget.article.link);

  String get _readingTimeText {
    final words = widget.article.description.trim().length;
    final minutes = (words / 350).ceil().clamp(1, 15);
    return 'អានប្រហែល $minutes នាទី';
  }

  Future<void> _openInBrowser() async {
    final uri = Uri.tryParse(widget.article.link);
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
      if (!launched && mounted) {
        await _copyLink();
      }
    } catch (_) {
      if (mounted) await _copyLink();
    }
  }

  Future<void> _share() async {
    try {
      await SharePlus.instance.share(
        ShareParams(text: '${widget.article.title}\n${widget.article.link}'),
      );
    } catch (_) {
      await _copyLink();
    }
  }

  Future<void> _copyLink() async {
    if (widget.article.link.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: widget.article.link));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('បានចម្លងតំណភ្ជាប់រួចរាល់')),
    );
  }

  void _showFontSettings() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'កំណត់ទំហំអក្សរ (${_fontSize.toStringAsFixed(0)})',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('តូច', style: TextStyle(fontSize: 13)),
                  Expanded(
                    child: Slider(
                      value: _fontSize,
                      min: 14,
                      max: 24,
                      divisions: 5,
                      onChanged: (val) {
                        setSheetState(() {});
                        setState(() => _fontSize = val);
                      },
                    ),
                  ),
                  const Text('ធំ', style: TextStyle(fontSize: 18)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final article = widget.article;
    final bookmarkProvider = context.watch<BookmarkProvider>();
    final isBookmarked = bookmarkProvider.isBookmarked(article.id);
    final newsProvider = context.watch<NewsProvider>();
    final Map<String, Article> merged = {};
    for (final item in [...newsProvider.articles, ...newsProvider.videos]) {
      merged[item.id] = item;
    }
    final related = merged.values
        .where(
          (a) =>
              a.id != article.id &&
              (a.category == article.category || a.source == article.source),
        )
        .take(5)
        .toList();

    final bgColor =
        isDark ? const Color(0xFF0E1117) : AppColors.lightBackground;
    final hairlineColor = isDark
        ? Colors.white.withValues(alpha: 0.07)
        : Colors.black.withValues(alpha: 0.06);
    final accentColor = isDark ? const Color(0xFF60A5FA) : AppColors.primary;

    if (_youtubeId != null) {
      return Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          toolbarHeight: 56,
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: bgColor,
          leading: IconButton(
            tooltip: 'ត្រឡប់',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                article.source,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              Text(
                'វីដេអូព័ត៌មាន',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: accentColor,
                  height: 1.2,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'ទំហំអក្សរ',
              icon: const Icon(Icons.text_fields_rounded),
              onPressed: _showFontSettings,
            ),
            IconButton(
              icon: Icon(
                isBookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                color: isBookmarked ? AppColors.secondary : null,
              ),
              onPressed: () {
                bookmarkProvider.toggleBookmark(article);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isBookmarked
                          ? AppStrings.bookmarkRemoved
                          : AppStrings.bookmarkSaved,
                    ),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.share_outlined),
              onPressed: _share,
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: YouTubeEmbedPlayer(videoId: _youtubeId!),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
                children: [
                  Text(
                    article.title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 19.5,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        width: 3,
                        height: 13,
                        decoration: BoxDecoration(
                          color: accentColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Flexible(
                        child: Text(
                          article.source,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: accentColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '• ${DateFormatter.formatFull(article.publishedAt)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Quick Action Strip
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _QuickActionPill(
                        icon: isBookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        label: isBookmarked ? 'បានរក្សាទុក' : 'រក្សាទុក',
                        isActive: isBookmarked,
                        activeColor: AppColors.secondary,
                        onTap: () {
                          bookmarkProvider.toggleBookmark(article);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isBookmarked
                                    ? AppStrings.bookmarkRemoved
                                    : AppStrings.bookmarkSaved,
                              ),
                            ),
                          );
                        },
                      ),
                      _QuickActionPill(
                        icon: Icons.copy_rounded,
                        label: 'ចម្លងតំណ',
                        onTap: _copyLink,
                      ),
                      _QuickActionPill(
                        icon: Icons.open_in_new_rounded,
                        label: 'បើក YouTube',
                        onTap: _openInBrowser,
                      ),
                    ],
                  ),
                  if (article.description.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      article.description,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontSize: _fontSize,
                        height: 1.75,
                      ),
                    ),
                  ],
                  if (related.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    Divider(height: 1, thickness: 1, color: hairlineColor),
                    const SizedBox(height: 16),
                    Row(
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
                          'វីដេអូ & អត្ថបទពាក់ព័ន្ធ',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...related.map(
                      (item) => NewsCard(
                        article: item,
                        onTap: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => ArticleDetailScreen(
                                article: item,
                                autoPlayVideo: true,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverAppBar(
                expandedHeight: article.imageUrl != null ? 280 : 110,
                pinned: true,
                stretch: true,
                backgroundColor: isDark
                    ? const Color(0xFF0E1117)
                    : AppColors.lightSurface,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: _CircleGlassButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
                actions: [
                  _CircleGlassButton(
                    icon: Icons.text_fields_rounded,
                    onTap: _showFontSettings,
                  ),
                  const SizedBox(width: 8),
                  _CircleGlassButton(
                    icon: isBookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    iconColor: isBookmarked ? AppColors.secondary : null,
                    onTap: () {
                      bookmarkProvider.toggleBookmark(article);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isBookmarked
                                ? AppStrings.bookmarkRemoved
                                : AppStrings.bookmarkSaved,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  _CircleGlassButton(
                    icon: Icons.share_outlined,
                    onTap: _share,
                  ),
                  const SizedBox(width: 12),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: _isPlayingVideo && _youtubeId != null
                      ? SafeArea(
                          bottom: false,
                          child: YouTubeEmbedPlayer(videoId: _youtubeId!),
                        )
                      : article.imageUrl != null
                          ? GestureDetector(
                              onTap: _youtubeId != null
                                  ? () =>
                                      setState(() => _isPlayingVideo = true)
                                  : null,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  CachedNetworkImage(
                                    imageUrl: article.imageUrl!,
                                    fit: BoxFit.cover,
                                    errorWidget: (_, _, _) => Container(
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.black.withValues(alpha: 0.35),
                                          Colors.transparent,
                                          Colors.black.withValues(alpha: 0.55),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (_youtubeId != null)
                                    Center(
                                      child: Container(
                                        width: 64,
                                        height: 64,
                                        decoration: BoxDecoration(
                                          color: Colors.black
                                              .withValues(alpha: 0.65),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white
                                                .withValues(alpha: 0.9),
                                            width: 2,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.play_arrow_rounded,
                                          color: Colors.white,
                                          size: 38,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            )
                          : Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.primary,
                                    AppColors.primaryLight,
                                  ],
                                ),
                              ),
                            ),
                ),
              ),
              SliverToBoxAdapter(
                child: Container(
                  transform: Matrix4.translationValues(0, -18, 0),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Source & Category Row (clean, box-free)
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor:
                                AppColors.primary.withValues(alpha: 0.14),
                            child: Text(
                              article.source.isNotEmpty
                                  ? article.source[0].toUpperCase()
                                  : 'K',
                              style: TextStyle(
                                color: isDark
                                    ? const Color(0xFF93C5FD)
                                    : AppColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  article.source,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '$_readingTimeText • ${DateFormatter.formatFull(article.publishedAt)}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: accentColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                article.category,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: accentColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      // Headline
                      Text(
                        article.title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          height: 1.45,
                        ),
                      ),

                      const SizedBox(height: 16),
                      Divider(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : AppColors.lightBorder,
                      ),
                      const SizedBox(height: 16),

                      // Body
                      Text(
                        article.description.isNotEmpty
                            ? article.description
                            : 'សូមចុចប៊ូតុងខាងក្រោមដើម្បីអានអត្ថបទពេញលេញ។',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontSize: _fontSize,
                          height: 1.8,
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Action Buttons
                      if (article.link.isNotEmpty)
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 48,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF2563EB),
                                      Color(0xFF1D4ED8),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF2563EB)
                                          .withValues(alpha: 0.30),
                                      blurRadius: 12,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  onPressed: () {
                                    if (_youtubeId != null &&
                                        !_isPlayingVideo) {
                                      setState(() => _isPlayingVideo = true);
                                    } else {
                                      _openInBrowser();
                                    }
                                  },
                                  icon: Icon(
                                    _isVideo
                                        ? Icons.play_circle_fill_rounded
                                        : Icons.open_in_new_rounded,
                                    size: 18,
                                  ),
                                  label: Text(
                                    _isVideo
                                        ? (_isPlayingVideo
                                            ? 'បើកក្នុង YouTube'
                                            : 'ចាក់វីដេអូឥឡូវនេះ')
                                        : AppStrings.readMore,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 48,
                              height: 48,
                              child: IconButton(
                                tooltip: 'ចម្លងតំណ',
                                onPressed: _copyLink,
                                style: IconButton.styleFrom(
                                  backgroundColor: isDark
                                      ? Colors.white.withValues(alpha: 0.08)
                                      : Colors.black.withValues(alpha: 0.05),
                                  foregroundColor: theme.colorScheme.onSurface,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                icon: const Icon(Icons.link_rounded, size: 20),
                              ),
                            ),
                          ],
                        ),

                      // Related Articles
                      if (related.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Divider(height: 1, thickness: 1, color: hairlineColor),
                        const SizedBox(height: 16),
                        Row(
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
                              'អត្ថបទពាក់ព័ន្ធផ្សេងទៀត',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ...related.map(
                          (item) => NewsCard(
                            article: item,
                            onTap: () {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ArticleDetailScreen(article: item),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Reading Progress Bar at very top
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: LinearProgressIndicator(
                value: _scrollProgress,
                minHeight: 2.5,
                backgroundColor: Colors.transparent,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.primaryLight,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleGlassButton extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final VoidCallback onTap;

  const _CircleGlassButton({
    required this.icon,
    this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.45),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(
            icon,
            size: 20,
            color: iconColor ?? Colors.white,
          ),
        ),
      ),
    );
  }
}

class _QuickActionPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final Color? activeColor;
  final VoidCallback onTap;

  const _QuickActionPill({
    required this.icon,
    required this.label,
    this.isActive = false,
    this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tint = isActive
        ? (activeColor ?? AppColors.primary)
        : theme.colorScheme.onSurface;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: isActive
                ? (activeColor ?? AppColors.primary).withValues(alpha: 0.14)
                : (isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : Colors.black.withValues(alpha: 0.05)),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: tint),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: tint,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
