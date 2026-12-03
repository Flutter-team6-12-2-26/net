import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/news_outlets.dart';
import '../../core/constants/rss_sources.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/article.dart';
import '../../providers/bookmark_provider.dart';
import '../../providers/news_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/category_tab.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_shimmer.dart';
import '../../widgets/news_card.dart';
import '../videos/videos_screen.dart';
import '../bookmark/bookmark_screen.dart';
import '../detail/article_detail_screen.dart';
import '../detail/outlet_detail_screen.dart';
import '../profile/profile_screen.dart';
import '../search/search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final bookmarkCount = context.watch<BookmarkProvider>().bookmarks.length;
    final pages = [
      const _NewsFeedTab(),
      VideosScreen(),
      const SearchScreen(),
      const BookmarkScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: _ModernFloatingNavBar(
        currentIndex: _currentIndex,
        bookmarkCount: bookmarkCount,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}

class _ModernFloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final int bookmarkCount;
  final ValueChanged<int> onTap;

  const _ModernFloatingNavBar({
    required this.currentIndex,
    required this.bookmarkCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    const mainTabs = [
      (
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        tooltip: AppStrings.home,
      ),
      (
        icon: Icons.smart_display_outlined,
        activeIcon: Icons.smart_display_rounded,
        tooltip: 'វីដេអូ',
      ),
      (
        icon: Icons.search_rounded,
        activeIcon: Icons.search_rounded,
        tooltip: AppStrings.search,
      ),
      (
        icon: Icons.bookmark_border_rounded,
        activeIcon: Icons.bookmark_rounded,
        tooltip: AppStrings.bookmarks,
      ),
    ];

    final glassColor = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.black.withValues(alpha: 0.08);
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.22)
        : Colors.black.withValues(alpha: 0.12);
    final iconColor = isDark ? Colors.white : AppColors.lightTextPrimary;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Left: Liquid Glass Pill with 4 main icons
            ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: glassColor,
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(color: borderColor, width: 1.1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(mainTabs.length, (index) {
                      final tab = mainTabs[index];
                      final isSelected = index == currentIndex;
                      final showBadge = index == 3 && bookmarkCount > 0;

                      return Tooltip(
                        message: tab.tooltip,
                        child: GestureDetector(
                          onTap: () => onTap(index),
                          behavior: HitTestBehavior.opaque,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            width: 54,
                            height: 46,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? (isDark
                                      ? Colors.white.withValues(alpha: 0.22)
                                      : Colors.white.withValues(alpha: 0.90))
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(26),
                              border: isSelected
                                  ? Border.all(
                                      color: Colors.white.withValues(
                                        alpha: isDark ? 0.24 : 0.6,
                                      ),
                                    )
                                  : null,
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                AnimatedScale(
                                  scale: isSelected ? 1.1 : 1.0,
                                  duration: const Duration(milliseconds: 200),
                                  child: Icon(
                                    isSelected ? tab.activeIcon : tab.icon,
                                    size: 22,
                                    color: isSelected
                                        ? iconColor
                                        : iconColor.withValues(alpha: 0.72),
                                  ),
                                ),
                                if (showBadge)
                                  Positioned(
                                    right: 9,
                                    top: 7,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.secondary,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '$bookmarkCount',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),

            // Right: Standalone Liquid Glass Circle Button (Profile / Account)
            Tooltip(
              message: AppStrings.profile,
              child: GestureDetector(
                onTap: () => onTap(4),
                child: ClipOval(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: currentIndex == 4
                          ? (isDark
                              ? Colors.white.withValues(alpha: 0.26)
                              : Colors.white.withValues(alpha: 0.90))
                          : glassColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: borderColor, width: 1.1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Icon(
                      currentIndex == 4
                          ? Icons.person_rounded
                          : Icons.person_outline_rounded,
                      size: 24,
                      color: iconColor,
                    ),
                  ),
                ),
              ),
            ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NewsFeedTab extends StatefulWidget {
  const _NewsFeedTab();

  @override
  State<_NewsFeedTab> createState() => _NewsFeedTabState();
}

class _NewsFeedTabState extends State<_NewsFeedTab> {
  final _scrollController = ScrollController();
  bool _showScrollTop = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final shouldShow = _scrollController.offset > 420;
    if (shouldShow != _showScrollTop) {
      setState(() => _showScrollTop = shouldShow);
    }
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final newsProvider = context.watch<NewsProvider>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final todayText = DateFormatter.formatFull(DateTime.now()).split('•').first.trim();

    return Scaffold(
      floatingActionButton: _showScrollTop
          ? Padding(
              padding: const EdgeInsets.only(bottom: 74),
              child: FloatingActionButton.small(
                heroTag: 'scroll_top_btn',
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                onPressed: _scrollToTop,
                child: const Icon(Icons.keyboard_arrow_up_rounded),
              ),
            )
          : null,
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
            const _KhmerNewsLogo(),
            const SizedBox(width: 11),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  AppStrings.appName,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 19.5,
                    letterSpacing: -0.3,
                    height: 1.15,
                  ),
                ),
                Text(
                  'ព័ត៌មានទាន់ហេតុការណ៍',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? const Color(0xFF60A5FA)
                        : AppColors.primary,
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
                  decoration: BoxDecoration(
                    color: newsProvider.isOffline
                        ? AppColors.warning
                        : AppColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  todayText,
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
          CategoryTab(
            categories: RssSources.categories,
            selectedCategory: newsProvider.selectedCategory,
            onSelected: (category) =>
                newsProvider.loadNews(category: category),
          ),
          if (newsProvider.articles.isNotEmpty &&
              (newsProvider.selectedCategory == 'ទាំងអស់' ||
                  newsProvider.selectedCategory == 'អន្តរជាតិ'))
            _BreakingTicker(
              articles: newsProvider.articles,
              onTapArticle: (article) {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ArticleDetailScreen(article: article),
                  ),
                );
              },
            ),
          if (newsProvider.isOffline)
            MaterialBanner(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              leading: const Icon(Icons.cloud_off_rounded, size: 20),
              content: const Text(
                'កំពុងប្រើប្រាស់ក្រៅបណ្តាញ',
                style: TextStyle(fontSize: 13),
              ),
              actions: [
                TextButton(
                  onPressed: () => newsProvider.loadNews(),
                  child: const Text('សាកល្បង'),
                ),
              ],
            ),
          Expanded(
            child: _buildFeedBody(context, newsProvider),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedBody(BuildContext context, NewsProvider newsProvider) {
    if (newsProvider.isLoading && newsProvider.articles.isEmpty) {
      return const LoadingShimmer();
    }

    if (newsProvider.errorMessage != null && newsProvider.articles.isEmpty) {
      return ErrorView(
        message: newsProvider.errorMessage!,
        onRetry: () => newsProvider.loadNews(),
      );
    }

    return RefreshIndicator(
      onRefresh: () => newsProvider.loadNews(),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.only(top: 6, bottom: 96),
        itemCount: newsProvider.articles.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return newsProvider.selectedCategory == 'ទីផ្សារ'
                ? const _MarketTickerStrip()
                : _StoriesStrip(articles: newsProvider.articles);
          }
          final article = newsProvider.articles[index - 1];
          return NewsCard(
            article: article,
            isFeatured: index == 1,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ArticleDetailScreen(article: article),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _StoriesStrip extends StatelessWidget {
  final List<Article> articles;

  const _StoriesStrip({required this.articles});

  @override
  Widget build(BuildContext context) {
    final outlets = NewsOutlets.all;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SizedBox(
      height: 54,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
        scrollDirection: Axis.horizontal,
        itemCount: outlets.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final outlet = outlets[index];

          return GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => OutletDetailScreen(outlet: outlet),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.fromLTRB(5, 5, 12, 5),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.10)
                      : AppColors.lightBorder,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    padding: const EdgeInsets.all(2.5),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: outlet.logoUrl,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                        errorWidget: (_, _, _) => Center(
                          child: Text(
                            outlet.shortName,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    outlet.name,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.verified_rounded,
                    size: 13,
                    color: isDark
                        ? const Color(0xFF60A5FA)
                        : AppColors.primary,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _KhmerNewsLogo extends StatelessWidget {
  const _KhmerNewsLogo();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      clipBehavior: Clip.none,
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
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2563EB)
                    .withValues(alpha: isDark ? 0.28 : 0.22),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: CustomPaint(
            painter: _LogoPainter(),
          ),
        ),
        Positioned(
          right: -2,
          top: -2,
          child: Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              color: AppColors.secondary,
              shape: BoxShape.circle,
              border: Border.all(
                color: isDark
                    ? const Color(0xFF0E1117)
                    : AppColors.lightBackground,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final white = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final softWhite = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    // Clean modern editorial card / folded ribbon mark
    // Top-left square block (headline photo)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.22, h * 0.25, w * 0.24, h * 0.24),
        const Radius.circular(3.5),
      ),
      white,
    );

    // Top-right two crisp headline bars
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.52, h * 0.26, w * 0.26, h * 0.085),
        const Radius.circular(2.5),
      ),
      white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.52, h * 0.39, w * 0.20, h * 0.085),
        const Radius.circular(2.5),
      ),
      softWhite,
    );

    // Bottom two full-width editorial lines
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.22, h * 0.57, w * 0.56, h * 0.085),
        const Radius.circular(2.5),
      ),
      white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.22, h * 0.70, w * 0.38, h * 0.085),
        const Radius.circular(2.5),
      ),
      softWhite,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BreakingTicker extends StatefulWidget {
  final List<Article> articles;
  final ValueChanged<Article> onTapArticle;

  const _BreakingTicker({
    required this.articles,
    required this.onTapArticle,
  });

  @override
  State<_BreakingTicker> createState() => _BreakingTickerState();
}

class _BreakingTickerState extends State<_BreakingTicker> {
  final _scrollController = ScrollController();
  Timer? _timer;

  List<Article> get _worldArticles {
    final world = widget.articles
        .where((a) => a.category == 'អន្តរជាតិ')
        .toList();
    return world.isNotEmpty ? world : widget.articles;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startMarquee());
  }

  void _startMarquee() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 35), (_) {
      if (!_scrollController.hasClients) return;
      final maxScroll = _scrollController.position.maxScrollExtent;
      if (maxScroll <= 0) return;
      final next = _scrollController.offset + 1.2;
      if (next >= maxScroll) {
        _scrollController.jumpTo(0);
      } else {
        _scrollController.jumpTo(next);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final items = _worldArticles.take(6).toList();
    final accentColor = isDark ? const Color(0xFF60A5FA) : AppColors.primary;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.06)
                : AppColors.lightBorder,
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: accentColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: accentColor.withValues(alpha: 0.6),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
          const SizedBox(width: 7),
          Text(
            'ពិភពលោក',
            style: TextStyle(
              color: accentColor,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 10),
            width: 1,
            height: 12,
            color: isDark
                ? Colors.white.withValues(alpha: 0.14)
                : AppColors.lightBorder,
          ),
          Expanded(
            child: ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [
                  Colors.transparent,
                  Colors.white,
                  Colors.white,
                  Colors.transparent,
                ],
                stops: [0.0, 0.04, 0.96, 1.0],
              ).createShader(bounds),
              blendMode: BlendMode.dstIn,
              child: SizedBox(
                height: 20,
                child: ListView.separated(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length * 2,
                  separatorBuilder: (_, _) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Center(
                      child: Container(
                        width: 3.5,
                        height: 3.5,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.onSurfaceVariant
                              .withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  itemBuilder: (context, index) {
                    final article = items[index % items.length];
                    return GestureDetector(
                      onTap: () => widget.onTapArticle(article),
                      child: Center(
                        child: Text(
                          article.title,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MarketTickerStrip extends StatefulWidget {
  const _MarketTickerStrip();

  @override
  State<_MarketTickerStrip> createState() => _MarketTickerStripState();
}

class _MarketTickerStripState extends State<_MarketTickerStrip> {
  Timer? _refreshTimer;
  DateTime _lastUpdated = DateTime.now();

  List<Map<String, dynamic>> _quotes = const [
    {'symbol': 'BTC/USD', 'price': '\$96,500', 'change': 2.15},
    {'symbol': 'ETH/USD', 'price': '\$3,620', 'change': 1.40},
    {'symbol': 'មាស (XAU)', 'price': '\$2,650', 'change': 0.45},
    {'symbol': 'USD/KHR', 'price': '4,050 ៛', 'change': 0.0},
  ];

  @override
  void initState() {
    super.initState();
    _loadMarket();
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _loadMarket(),
    );
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadMarket() async {
    try {
      final resp = await http
          .get(Uri.parse('https://net-tgrv.onrender.com/market'))
          .timeout(const Duration(seconds: 6));
      if (resp.statusCode == 200 && mounted) {
        final list = jsonDecode(utf8.decode(resp.bodyBytes)) as List<dynamic>;
        if (list.length >= 3) {
          setState(() {
            _quotes = list.cast<Map<String, dynamic>>();
            _lastUpdated = DateTime.now();
          });
          return;
        }
      }
    } catch (_) {}

    // Direct CoinGecko fallback (CORS-enabled)
    try {
      final cg = await http
          .get(
            Uri.parse(
              'https://api.coingecko.com/api/v3/simple/price'
              '?ids=bitcoin,ethereum,pax-gold&vs_currencies=usd&include_24hr_change=true',
            ),
          )
          .timeout(const Duration(seconds: 5));
      if (cg.statusCode == 200 && mounted) {
        final data = jsonDecode(cg.body) as Map<String, dynamic>;
        final updated = <Map<String, dynamic>>[];
        for (final entry in [
          ('bitcoin', 'BTC/USD'),
          ('ethereum', 'ETH/USD'),
          ('pax-gold', 'មាស (XAU)'),
        ]) {
          final item = data[entry.$1] as Map<String, dynamic>?;
          if (item != null) {
            updated.add({
              'symbol': entry.$2,
              'price': '\$${(item['usd'] as num).toStringAsFixed(2)}',
              'change': ((item['usd_24h_change'] as num?) ?? 0).toDouble(),
            });
          }
        }
        updated.add({'symbol': 'USD/KHR', 'price': '4,050 ៛', 'change': 0.0});
        if (updated.isNotEmpty) {
          setState(() {
            _quotes = updated;
            _lastUpdated = DateTime.now();
          });
        }
      }
    } catch (_) {}
  }

  bool _isSessionOpen(int startHour, int endHour, int currentHour) {
    if (startHour < endHour) {
      return currentHour >= startHour && currentHour < endHour;
    }
    return currentHour >= startHour || currentHour < endHour;
  }

  void _showSessionsSheet(
    BuildContext context,
    List<({String name, String hours, bool open})> sessions,
    bool isHighVolatility,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'ម៉ោងទីផ្សារពិភពលោក (ICT)',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (isHighVolatility)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'ឡើងចុះខ្លាំង',
                      style: TextStyle(
                        color: AppColors.warning,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            ...sessions.map(
              (s) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: s.open
                      ? AppColors.success.withValues(alpha: 0.10)
                      : (isDark
                          ? Colors.white.withValues(alpha: 0.04)
                          : AppColors.lightBackground),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: s.open
                        ? AppColors.success.withValues(alpha: 0.35)
                        : (isDark
                            ? Colors.white.withValues(alpha: 0.07)
                            : AppColors.lightBorder),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 4.5,
                      backgroundColor: s.open
                          ? AppColors.success
                          : theme.colorScheme.onSurfaceVariant
                              .withValues(alpha: 0.4),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      s.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    Text(
                      s.hours,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'ម៉ោងព័ត៌មានសេដ្ឋកិច្ចសំខាន់ៗ: 19:30 / 20:30 (CPI, NFP) • 01:00 / 02:00 (FOMC)',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 11.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final hour = DateTime.now().hour;
    final hh = _lastUpdated.hour.toString().padLeft(2, '0');
    final mm = _lastUpdated.minute.toString().padLeft(2, '0');

    final sessions = [
      (name: 'Sydney', hours: '04:00 - 13:00', open: _isSessionOpen(4, 13, hour)),
      (name: 'Tokyo', hours: '07:00 - 16:00', open: _isSessionOpen(7, 16, hour)),
      (name: 'London', hours: '14:00 - 23:00', open: _isSessionOpen(14, 23, hour)),
      (name: 'New York', hours: '19:00 - 04:00', open: _isSessionOpen(19, 4, hour)),
    ];
    final activeSession = sessions.where((s) => s.open).firstOrNull;
    final isHighVolatility = hour >= 19 && hour < 23;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 3.5,
                backgroundColor: AppColors.secondary,
              ),
              const SizedBox(width: 6),
              Text(
                'LIVE • $hh:$mm',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () =>
                    _showSessionsSheet(context, sessions, isHighVolatility),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.06)
                        : AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.09)
                          : AppColors.lightBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 3.5,
                        backgroundColor: activeSession != null
                            ? AppColors.success
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        activeSession != null
                            ? '${activeSession.name} កំពុងបើក'
                            : 'ម៉ោងទីផ្សារ',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(Icons.chevron_right_rounded, size: 15),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 118,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
            scrollDirection: Axis.horizontal,
            itemCount: _quotes.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final q = _quotes[index];
              final change = (q['change'] as num?)?.toDouble() ?? 0.0;
              final isUp = change >= 0;
              final changeColor = change == 0
                  ? const Color(0xFF60A5FA)
                  : (isUp ? AppColors.success : AppColors.error);

              return Container(
                width: 158,
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? [
                            const Color(0xFF171C28),
                            const Color(0xFF10141D),
                          ]
                        : [
                            Colors.white,
                            const Color(0xFFF8FAFC),
                          ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.09)
                        : AppColors.lightBorder,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            q['symbol']?.toString() ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (change != 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: changeColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${isUp ? '+' : '-'}${change.abs().toStringAsFixed(1)}%',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: changeColor,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      q['price']?.toString() ?? '',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      height: 26,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _SparklinePainter(
                          color: changeColor,
                          isUp: isUp,
                          seed: index,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final Color color;
  final bool isUp;
  final int seed;

  const _SparklinePainter({
    required this.color,
    required this.isUp,
    required this.seed,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final points = isUp
        ? [0.75, 0.65, 0.72, 0.48, 0.54, 0.32, 0.38, 0.14]
        : [0.22, 0.30, 0.25, 0.52, 0.45, 0.68, 0.62, 0.85];

    if (seed.isOdd) {
      points[2] = (points[2] - 0.1).clamp(0.1, 0.9);
      points[5] = (points[5] + 0.08).clamp(0.1, 0.9);
    }

    final linePath = Path();
    final fillPath = Path();
    final stepX = size.width / (points.length - 1);

    for (var i = 0; i < points.length; i++) {
      final x = i * stepX;
      final y = points[i] * size.height;
      if (i == 0) {
        linePath.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        final prevX = (i - 1) * stepX;
        final prevY = points[i - 1] * size.height;
        final midX = (prevX + x) / 2;
        linePath.cubicTo(midX, prevY, midX, y, x, y);
        fillPath.cubicTo(midX, prevY, midX, y, x, y);
      }
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0.28),
          color.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(linePath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.isUp != isUp;
}

