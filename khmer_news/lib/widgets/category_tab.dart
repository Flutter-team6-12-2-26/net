import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class CategoryTab extends StatefulWidget {
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onSelected;

  const CategoryTab({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
  });

  @override
  State<CategoryTab> createState() => _CategoryTabState();
}

class _CategoryTabState extends State<CategoryTab> {
  late final List<GlobalKey> _chipKeys;

  @override
  void initState() {
    super.initState();
    _chipKeys = List.generate(widget.categories.length, (_) => GlobalKey());
  }

  @override
  void didUpdateWidget(covariant CategoryTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedCategory != widget.selectedCategory) {
      _scrollToSelected();
    }
  }

  void _scrollToSelected() {
    final index = widget.categories.indexOf(widget.selectedCategory);
    if (index < 0 || index >= _chipKeys.length) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _chipKeys[index].currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          alignment: 0.5,
        );
      }
    });
  }

  IconData _iconFor(String category) {
    return switch (category) {
      'ទាំងអស់' => Icons.auto_awesome_rounded,
      'វីដេអូ' => Icons.play_circle_outline_rounded,
      'ជាតិ' => Icons.account_balance_outlined,
      'សេដ្ឋកិច្ច' => Icons.business_center_outlined,
      'ទីផ្សារ' => Icons.candlestick_chart_outlined,
      'បច្ចេកវិទ្យា' => Icons.memory_rounded,
      'កីឡា' => Icons.sports_soccer_rounded,
      'អន្តរជាតិ' => Icons.public_rounded,
      _ => Icons.tag_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeColor = isDark ? const Color(0xFF60A5FA) : AppColors.primary;

    return Container(
      height: 50,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.06)
                : AppColors.lightBorder,
          ),
        ),
      ),
      child: ShaderMask(
        shaderCallback: (bounds) => const LinearGradient(
          colors: [Colors.white, Colors.white, Colors.transparent],
          stops: [0.0, 0.92, 1.0],
        ).createShader(bounds),
        blendMode: BlendMode.dstIn,
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 0, 28, 0),
          scrollDirection: Axis.horizontal,
          itemCount: widget.categories.length,
          separatorBuilder: (_, _) => const SizedBox(width: 22),
          itemBuilder: (context, index) {
            final category = widget.categories[index];
            final isSelected = category == widget.selectedCategory;

            return GestureDetector(
              key: _chipKeys[index],
              behavior: HitTestBehavior.opaque,
              onTap: () => widget.onSelected(category),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedScale(
                        scale: isSelected ? 1.12 : 1.0,
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          _iconFor(category),
                          size: 16,
                          color: isSelected
                              ? activeColor
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        category,
                        style: TextStyle(
                          fontSize: isSelected ? 13.5 : 13,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected
                              ? theme.colorScheme.onSurface
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                    margin: const EdgeInsets.only(bottom: 3),
                    height: 3,
                    width: isSelected ? 32 : 0,
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? LinearGradient(
                              colors: [activeColor, AppColors.primaryLight],
                            )
                          : null,
                      borderRadius: BorderRadius.circular(3),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: activeColor.withValues(alpha: 0.65),
                                blurRadius: 8,
                              ),
                            ]
                          : null,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
