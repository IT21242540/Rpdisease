// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rpskindisease/constants/colors.dart';
import 'package:rpskindisease/mixin/responsive-layout-mixin.dart';
import 'package:rpskindisease/screen/HomeScreen/CarousalSlider.dart';
import 'package:rpskindisease/widgets/ScreenWidgets/dogswipewidget.dart';
import 'package:rpskindisease/utils/spacers/screen_size_calculator.dart';

/// Optional callback to navigate to the Disease tab (e.g. from category tap).
typedef OnNavigateToDisease = void Function();

/// Jump to a main tab: 0 Home, 1 Disease, 2 History, 3 Profile.
typedef OnNavigateToTab = void Function(int index);

String _timeBasedGreeting() {
  final h = DateTime.now().hour;
  if (h < 12) return 'Good morning';
  if (h < 17) return 'Good afternoon';
  return 'Good evening';
}

class HomeScreenPage extends StatelessWidget with ResponsiveLayoutMixin {
  const HomeScreenPage({
    super.key,
    this.onNavigateToDisease,
    this.onNavigateToTab,
  });

  final OnNavigateToDisease? onNavigateToDisease;
  final OnNavigateToTab? onNavigateToTab;

  @override
  Widget build(BuildContext context) {
    ScreenUtils.init(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final double width = getScreenWidth(context);
    final double height = getScreenHeight(context);
    final bool isCompact = width < 360 || height < 640;
    final double horizontalPadding = isCompact ? 16.0 : 20.0;
    final double sectionSpacing = isCompact ? 20.0 : 24.0;
    final double titleSize = isCompact ? 20.0 : 22.0;
    final double bodySize = isCompact ? 13.0 : 14.0;

    final double carouselH = (height * 0.22).clamp(132.0, 198.0);

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: _HeaderBanner(
              horizontalPadding: horizontalPadding,
              sectionSpacing: sectionSpacing,
              isCompact: isCompact,
              bodySize: bodySize,
              onSearchTap: () => _showHomeSearchSheet(
                context,
                onNavigateToDisease: onNavigateToDisease,
                onNavigateToTab: onNavigateToTab,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeroCard(
                    context,
                    scheme,
                    theme,
                    titleSize,
                    bodySize,
                  ),
                  SizedBox(height: sectionSpacing),
                  _buildCarouselSection(context, scheme, carouselH),
                  SizedBox(height: sectionSpacing),
                  _buildSectionTitle(context, theme, 'Quick actions', isCompact ? 16 : 17),
                  const SizedBox(height: 12),
                  _buildCategoriesRow(
                    context,
                    scheme,
                    isCompact,
                    onNavigateToDisease,
                  ),
                  SizedBox(height: sectionSpacing),
                  _buildPetsSection(
                    context,
                    theme,
                    scheme,
                    isCompact,
                    bodySize,
                  ),
                  SizedBox(height: sectionSpacing * 1.5),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard(
    BuildContext context,
    ColorScheme scheme,
    ThemeData theme,
    double titleSize,
    double bodySize,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primaryContainer.withOpacity(0.65),
            scheme.secondaryContainer.withOpacity(0.35),
            scheme.surfaceContainerHighest,
          ],
        ),
        border: Border.all(color: scheme.outline.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.spa_rounded, color: scheme.primary, size: 22),
              const SizedBox(width: 8),
              Text(
                'Skin health screening',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Dog skin disease diagnosis',
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: titleSize,
              fontWeight: FontWeight.w800,
              height: 1.2,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Upload a photo, note symptoms, then explore food fit and care tips — guided by ML.',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: bodySize,
              color: scheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCarouselSection(
    BuildContext context,
    ColorScheme scheme,
    double carouselHeight,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Highlights',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 10),
        Material(
          color: scheme.surfaceContainerHighest,
          elevation: 0,
          shadowColor: scheme.shadow.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: carouselHeight,
              width: double.infinity,
              child: CustomCarouselSlider(height: carouselHeight),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(
    BuildContext context,
    ThemeData theme,
    String text,
    double fontSize,
  ) {
    return Text(
      text,
      style: theme.textTheme.titleMedium?.copyWith(
        fontSize: fontSize.toDouble(),
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
      ),
    );
  }

  Widget _buildCategoriesRow(
    BuildContext context,
    ColorScheme scheme,
    bool isCompact,
    OnNavigateToDisease? onNavigateToDisease,
  ) {
    final items = <_CategoryItem>[
      _CategoryItem(
        title: 'Skin diagnosis',
        subtitle: 'Photo + symptoms',
        icon: Icons.medical_information_rounded,
        color: paleColor3,
        onTap: onNavigateToDisease,
      ),
      _CategoryItem(
        title: 'Food analysis',
        subtitle: 'Allergy-aware',
        icon: Icons.restaurant_rounded,
        color: paleColor1,
        onTap: onNavigateToDisease,
      ),
      _CategoryItem(
        title: 'Medicine',
        subtitle: 'Care suggestions',
        icon: Icons.medication_rounded,
        color: paleColor4,
        onTap: onNavigateToDisease,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 10.0;
        final cardWidth = (constraints.maxWidth - gap * 2) / 3;
        // Narrow cards need more vertical room for two text lines + icon row.
        final bool narrowCard = cardWidth < 92;
        final double cardHeight = narrowCard
            ? 132.0
            : (isCompact ? 120.0 : 128.0);
        return SizedBox(
          height: cardHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: gap),
            itemBuilder: (context, index) {
              return _CategoryCard(
                item: items[index],
                width: cardWidth,
                height: cardHeight,
                isCompact: isCompact,
                narrowCard: narrowCard,
                scheme: scheme,
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildPetsSection(
    BuildContext context,
    ThemeData theme,
    ColorScheme scheme,
    bool isCompact,
    double bodySize,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'My pets',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: isCompact ? 16 : 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () {
                HapticFeedback.lightImpact();
                onNavigateToTab?.call(2);
              },
              icon: Icon(
                Icons.history_rounded,
                size: 18,
                color: scheme.primary,
              ),
              label: Text(
                'Activity',
                style: TextStyle(
                  fontSize: bodySize,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: TextButton.styleFrom(
                foregroundColor: scheme.primary,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Swipe cards to pick a dog for food or medicine flows.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest.withOpacity(0.85),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: scheme.outline.withOpacity(0.08)),
          ),
          child: const DogSwipeScreen(),
        ),
      ],
    );
  }
}

/// Top-of-screen area with greeting, title, and search control.
class _HeaderBanner extends StatelessWidget {
  const _HeaderBanner({
    required this.horizontalPadding,
    required this.sectionSpacing,
    required this.isCompact,
    required this.bodySize,
    required this.onSearchTap,
    required this.child,
  });

  final double horizontalPadding;
  final double sectionSpacing;
  final bool isCompact;
  final double bodySize;
  final VoidCallback onSearchTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 168,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  scheme.primaryContainer.withOpacity(0.4),
                  scheme.surface.withOpacity(0),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: sectionSpacing * 0.35),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _timeBasedGreeting(),
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Pet care assistant',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.6,
                                  height: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _SearchPill(
                          bodySize: bodySize,
                          onTap: onSearchTap,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: sectionSpacing),
              child,
            ],
          ),
        ),
      ],
    );
  }
}

class _SearchPill extends StatelessWidget {
  const _SearchPill({
    required this.bodySize,
    required this.onTap,
  });

  final double bodySize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.search_rounded, size: 22, color: scheme.primary),
              const SizedBox(width: 8),
              Text(
                'Search',
                style: TextStyle(
                  fontSize: bodySize,
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _showHomeSearchSheet(
  BuildContext context, {
  OnNavigateToDisease? onNavigateToDisease,
  OnNavigateToTab? onNavigateToTab,
}) {
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      final bottomInset = MediaQuery.paddingOf(ctx).bottom;
      return Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 8,
          bottom: 24 + bottomInset,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Find your way',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Jump to a feature or use the bar below anytime.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              autofocus: false,
              decoration: InputDecoration(
                hintText: 'Search tools and tips (coming soon)',
                prefixIcon: Icon(Icons.search_rounded, color: scheme.primary),
              ).applyDefaults(theme.inputDecorationTheme),
              onSubmitted: (_) => Navigator.pop(ctx),
            ),
            const SizedBox(height: 20),
            Text(
              'Shortcuts',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            _SearchShortcutTile(
              icon: Icons.medical_information_rounded,
              label: 'Skin check & diagnosis',
              onTap: () {
                Navigator.pop(ctx);
                onNavigateToDisease?.call();
              },
            ),
            _SearchShortcutTile(
              icon: Icons.restaurant_rounded,
              label: 'Food & allergy flow',
              onTap: () {
                Navigator.pop(ctx);
                onNavigateToDisease?.call();
              },
            ),
            _SearchShortcutTile(
              icon: Icons.medication_rounded,
              label: 'Medicine suggestions',
              onTap: () {
                Navigator.pop(ctx);
                onNavigateToDisease?.call();
              },
            ),
            _SearchShortcutTile(
              icon: Icons.history_rounded,
              label: 'Prediction history',
              onTap: () {
                Navigator.pop(ctx);
                onNavigateToTab?.call(2);
              },
            ),
            _SearchShortcutTile(
              icon: Icons.person_rounded,
              label: 'Profile & account',
              onTap: () {
                Navigator.pop(ctx);
                onNavigateToTab?.call(3);
              },
            ),
          ],
        ),
      );
    },
  );
}

class _SearchShortcutTile extends StatelessWidget {
  const _SearchShortcutTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: scheme.primaryContainer.withOpacity(0.6),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: scheme.primary, size: 22),
      ),
      title: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      trailing: Icon(Icons.chevron_right_rounded, color: scheme.outline),
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
    );
  }
}

class _CategoryItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final OnNavigateToDisease? onTap;

  _CategoryItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.onTap,
  });
}

class _CategoryCard extends StatelessWidget {
  final _CategoryItem item;
  final double width;
  final double height;
  final bool isCompact;
  final bool narrowCard;
  final ColorScheme scheme;

  const _CategoryCard({
    required this.item,
    required this.width,
    required this.height,
    required this.isCompact,
    required this.narrowCard,
    required this.scheme,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: item.color.withOpacity(0.88),
      borderRadius: BorderRadius.circular(16),
      elevation: 0,
      shadowColor: Colors.black26,
      child: InkWell(
        onTap: item.onTap != null
            ? () {
                HapticFeedback.lightImpact();
                item.onTap!();
              }
            : null,
        borderRadius: BorderRadius.circular(16),
        splashColor: scheme.primary.withOpacity(0.12),
        child: Ink(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withOpacity(0.65),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(isCompact ? 10 : 11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.85),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        item.icon,
                        size: isCompact ? 20 : 22,
                        color: primaryBlackColor,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                      color: primaryBlackColor.withOpacity(0.45),
                    ),
                  ],
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: TextStyle(
                            fontSize: isCompact ? 11.5 : 12.5,
                            fontWeight: FontWeight.w800,
                            color: primaryBlackColor,
                            height: 1.05,
                          ),
                          maxLines: narrowCard ? 1 : 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: narrowCard ? 2 : 3),
                        Text(
                          item.subtitle,
                          style: TextStyle(
                            fontSize: isCompact ? 10.5 : 11.5,
                            fontWeight: FontWeight.w500,
                            color: primaryGreyColor,
                            height: 1.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
