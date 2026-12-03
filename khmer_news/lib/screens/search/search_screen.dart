import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/rss_sources.dart';
import '../../providers/news_provider.dart';
import '../../widgets/news_card.dart';
import '../detail/article_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';
  String _selectedCategory = 'ទាំងអស់';
  final List<String> _recentSearches = [];

  static const List<String> _trendingTopics = [
    'កម្ពុជា',
    'សេដ្ឋកិច្ច',
    'ទីផ្សារ',
    'បច្ចេកវិទ្យា',
    'AI',
    'កីឡា',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applyQuery(String value) {
    final trimmed = value.trim();
    _controller.text = trimmed;
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: trimmed.length),
    );
    setState(() {
      _query = trimmed;
      if (trimmed.isNotEmpty) {
        _recentSearches.remove(trimmed);
        _recentSearches.insert(0, trimmed);
        if (_recentSearches.length > 6) {
          _recentSearches.removeLast();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeColor = isDark ? const Color(0xFF60A5FA) : AppColors.primary;

    var results = context.watch<NewsProvider>().searchArticles(_query);
    if (_selectedCategory == 'វីដេអូ') {
      results = results.where((a) {
        final link = a.link.toLowerCase();
        return link.contains('youtube.com') ||
            link.contains('youtu.be') ||
            a.source.toLowerCase().contains('youtube');
      }).toList();
    } else if (_selectedCategory != 'ទាំងអស់') {
      results = results
          .where((a) => a.category == _selectedCategory)
          .toList();
    }

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 58,
        titleSpacing: 16,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: isDark
            ? const Color(0xFF0E1117)
            : AppColors.lightBackground,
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
                Icons.search_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 11),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  AppStrings.search,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 19.5,
                    letterSpacing: -0.3,
                    height: 1.15,
                  ),
                ),
                Text(
                  'ស្វែងរកព័ត៌មាន និងវីដេអូ',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: activeColor,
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
                    color: activeColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${results.length} អត្ថបទ',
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sleek Search Input (soft surface, no heavy border)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Container(
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF161D2B)
                    : const Color(0xFFEEF3FA),
                borderRadius: BorderRadius.circular(14),
              ),
              child: TextField(
                controller: _controller,
                textInputAction: TextInputAction.search,
                onSubmitted: _applyQuery,
                decoration: InputDecoration(
                  hintText: AppStrings.searchHint,
                  hintStyle: TextStyle(
                    fontSize: 13.5,
                    color: theme.colorScheme.onSurfaceVariant
                        .withValues(alpha: 0.75),
                  ),
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: activeColor,
                  ),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, size: 19),
                          onPressed: () {
                            _controller.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
          ),

          // Clean Underline Category Tabs (no boxes)
          Container(
            height: 40,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : AppColors.lightBorder,
                ),
              ),
            ),
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: RssSources.categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 20),
              itemBuilder: (context, index) {
                final cat = RssSources.categories[index];
                final isSelected = cat == _selectedCategory;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _selectedCategory = cat),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        cat,
                        style: TextStyle(
                          fontSize: isSelected ? 13.5 : 13,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected
                              ? theme.colorScheme.onSurface
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 7),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.only(bottom: 2),
                        height: 2.5,
                        width: isSelected ? 24 : 0,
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

          // Clean Hashtag Trending Strip (box-free)
          SizedBox(
            height: 38,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              scrollDirection: Axis.horizontal,
              itemCount: _trendingTopics.length,
              separatorBuilder: (_, _) => const SizedBox(width: 16),
              itemBuilder: (context, index) {
                final topic = _trendingTopics[index];
                final isActive = _query == topic;
                return GestureDetector(
                  onTap: () => _applyQuery(isActive ? '' : topic),
                  child: Text(
                    '#$topic',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight:
                          isActive ? FontWeight.w700 : FontWeight.w500,
                      color: isActive
                          ? activeColor
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              },
            ),
          ),

          if (_recentSearches.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
              child: Wrap(
                spacing: 12,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'ថ្មីៗ:',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  ..._recentSearches.map(
                    (recent) => GestureDetector(
                      onTap: () => _applyQuery(recent),
                      child: Text(
                        recent,
                        style: TextStyle(
                          fontSize: 12,
                          color: activeColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _recentSearches.clear()),
                    child: Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),

          // Results List
          Expanded(
            child: results.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 52,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 10),
                        const Text(AppStrings.noSearchResults),
                        if (_query.isNotEmpty || _selectedCategory != 'ទាំងអស់')
                          TextButton(
                            onPressed: () {
                              _controller.clear();
                              setState(() {
                                _query = '';
                                _selectedCategory = 'ទាំងអស់';
                              });
                            },
                            child: const Text('បង្ហាញទាំងអស់វិញ'),
                          ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 4, bottom: 96),
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final article = results[index];
                      return NewsCard(
                        article: article,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  ArticleDetailScreen(article: article),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
