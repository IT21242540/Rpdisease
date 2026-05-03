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

  static const double _wideBreakpoint = 560;

  @override
  Widget build(BuildContext context) {
    ScreenUtils.init(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final double width = getScreenWidth(context);
    final double height = getScreenHeight(context);
    final bool isCompact = width < 360 || height < 640;
    final double horizontalPadding = isCompact ? 16.0 : 20.0;
    final double sectionGap = isCompact ? 22.0 : 28.0;
    final double titleSize = isCompact ? 20.0 : 22.0;
    final double bodySize = isCompact ? 13.0 : 14.0;
    final double carouselH = (height * 0.21).clamp(128.0, 190.0);
    final bool useGrid = width >= _wideBreakpoint;

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: _HomeShell(
              horizontalPadding: horizontalPadding,
              sectionGap: sectionGap,
              isCompact: isCompact,
              bodySize: bodySize,
              onSearchTap: () => _showHomeSearchSheet(
                context,
                onNavigateToDisease: onNavigateToDisease,
                onNavigateToTab: onNavigateToTab,
              ),
              onProfileTap: () {
                HapticFeedback.lightImpact();
                onNavigateToTab?.call(3);
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _PrimaryCarePanel(
                    scheme: scheme,
                    theme: theme,
                    titleSize: titleSize,
                    bodySize: bodySize,
                    onPrimaryTap: () {
                      HapticFeedback.lightImpact();
                      onNavigateToDisease?.call();
                    },
                  ),
                  SizedBox(height: sectionGap),
                  _HomeSection(
                    title: 'Inspiration',
                    subtitle: 'Care tips and visuals',
                    child: _CarouselCard(
                      scheme: scheme,
                      height: carouselH,
                    ),
                  ),
                  SizedBox(height: sectionGap),
                  _HomeSection(
                    title: 'Services',
                    subtitle: 'Pick a workflow — each opens the checker tab',
                    action: TextButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        onNavigateToDisease?.call();
                      },
                      child: const Text('Open checker'),
                    ),
                    child: _ServicesBlock(
                      scheme: scheme,
                      isCompact: isCompact,
                      useGrid: useGrid,
                      onNavigateToDisease: onNavigateToDisease,
                    ),
                  ),
                  SizedBox(height: sectionGap),
                  _HomeSection(
                    title: 'My pets',
                    subtitle:
                        'Swipe a card, then continue to food or medicine from the checker.',
                    action: TextButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        onNavigateToTab?.call(2);
                      },
                      icon: Icon(Icons.history_rounded, size: 18, color: scheme.primary),
                      label: const Text('Activity'),
                      style: TextButton.styleFrom(
                        foregroundColor: scheme.primary,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                    child: _PetsPanel(scheme: scheme),
                  ),
                  SizedBox(height: sectionGap * 0.85),
                  _TipBanner(scheme: scheme, theme: theme),
                  SizedBox(height: MediaQuery.paddingOf(context).bottom + 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Outer padding + soft background treatment for the scrollable column.
class _HomeShell extends StatelessWidget {
  const _HomeShell({
    required this.horizontalPadding,
    required this.sectionGap,
    required this.isCompact,
    required this.bodySize,
    required this.onSearchTap,
    required this.onProfileTap,
    required this.child,
  });

  final double horizontalPadding;
  final double sectionGap;
  final bool isCompact;
  final double bodySize;
  final VoidCallback onSearchTap;
  final VoidCallback onProfileTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 200,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  scheme.primaryContainer.withOpacity(0.35),
                  scheme.surface.withOpacity(0),
                ],
              ), 
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.only(top: sectionGap * 0.15),
                  child: _HomeTopBar(
                    bodySize: bodySize,
                    isCompact: isCompact,
                    onSearchTap: onSearchTap,
                    onProfileTap: onProfileTap,
                  ),
                ),
              ),
              SizedBox(height: sectionGap * 0.85),
              child,
            ],
          ),
        ),
      ],
    );
  }
}

class _HomeTopBar extends StatelessWidget {
  const _HomeTopBar({
    required this.bodySize,
    required this.isCompact,
    required this.onSearchTap,
    required this.onProfileTap,
  });

  final double bodySize;
  final bool isCompact;
  final VoidCallback onSearchTap;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
                  const SizedBox(height: 4),
                  Text(
                    'Pet care assistant',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.55,
                      height: 1.05,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'One place for skin checks, food fit, and meds.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _ProfileAvatarButton(
              onTap: onProfileTap,
            ),
          ],
        ),
        SizedBox(height: isCompact ? 12 : 14),
        Row(
          children: [
            Expanded(
              child: _SearchPill(
                bodySize: bodySize,
                onTap: onSearchTap,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ProfileAvatarButton extends StatelessWidget {
  const _ProfileAvatarButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerHighest,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Icon(Icons.person_rounded, color: scheme.primary, size: 22),
        ),
      ),
    );
  }
}

class _PrimaryCarePanel extends StatelessWidget {
  const _PrimaryCarePanel({
    required this.scheme,
    required this.theme,
    required this.titleSize,
    required this.bodySize,
    required this.onPrimaryTap,
  });

  final ColorScheme scheme;
  final ThemeData theme;
  final double titleSize;
  final double bodySize;
  final VoidCallback onPrimaryTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primaryContainer.withOpacity(0.7),
            scheme.secondaryContainer.withOpacity(0.4),
            scheme.surfaceContainerHighest,
          ],
        ),
        border: Border.all(color: scheme.outline.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withOpacity(0.07),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: scheme.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome_rounded, size: 16, color: scheme.primary),
                    const SizedBox(width: 6),
                    Text(
                      'Smart check',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Dog skin disease diagnosis',
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: titleSize,
              fontWeight: FontWeight.w800,
              height: 1.15,
              letterSpacing: -0.45,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add a clear photo and symptoms. Then open food or medicine help from the same flow.',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: bodySize,
              color: scheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onPrimaryTap,
            icon: const Icon(Icons.play_arrow_rounded, size: 22),
            label: const Text('Start skin check'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeSection extends StatelessWidget {
  const _HomeSection({
    required this.title,
    this.subtitle,
    this.action,
    required this.child,
  });

  final String title;
  final String? subtitle;
  final Widget? action;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 4,
              height: 22,
              margin: const EdgeInsets.only(top: 2, right: 10),
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.35,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (action != null) action!,
          ],
        ),
        const SizedBox(height: 14),
        child,
      ],
    );
  }
}

class _CarouselCard extends StatelessWidget {
  const _CarouselCard({
    required this.scheme,
    required this.height,
  });

  final ColorScheme scheme;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: scheme.surfaceContainerHighest,
      elevation: 0,
      shadowColor: scheme.shadow.withOpacity(0.1),
      borderRadius: BorderRadius.circular(22),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: CustomCarouselSlider(height: height),
        ),
      ),
    );
  }
}

class _ServicesBlock extends StatelessWidget {
  const _ServicesBlock({
    required this.scheme,
    required this.isCompact,
    required this.useGrid,
    required this.onNavigateToDisease,
  });

  final ColorScheme scheme;
  final bool isCompact;
  final bool useGrid;
  final OnNavigateToDisease? onNavigateToDisease;

  List<_CategoryItem> get _items => [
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

  @override
  Widget build(BuildContext context) {
    if (useGrid) {
      const gap = 12.0;
      return LayoutBuilder(
        builder: (context, constraints) {
          final cellW = (constraints.maxWidth - gap * 2) / 3;
          final narrowCard = cellW < 92;
          final rowHeight = narrowCard ? 132.0 : 128.0;
          return SizedBox(
            height: rowHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < _items.length; i++) ...[
                  if (i > 0) const SizedBox(width: gap),
                  Expanded(
                    child: _CategoryCard(
                      item: _items[i],
                      width: double.infinity,
                      height: rowHeight,
                      isCompact: isCompact,
                      narrowCard: narrowCard,
                      scheme: scheme,
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 10.0;
        final cardWidth = (constraints.maxWidth - gap * 2) / 3;
        final narrowCard = cardWidth < 92;
        final cardHeight = narrowCard ? 132.0 : (isCompact ? 120.0 : 128.0);
        return SizedBox(
          height: cardHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: _items.length,
            separatorBuilder: (_, __) => const SizedBox(width: gap),
            itemBuilder: (context, index) {
              return _CategoryCard(
                item: _items[index],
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
}

class _PetsPanel extends StatelessWidget {
  const _PetsPanel({required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(6, 14, 6, 18),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withOpacity(0.92),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: scheme.outline.withOpacity(0.08)),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: const DogSwipeScreen(),
    );
  }
}

class _TipBanner extends StatelessWidget {
  const _TipBanner({
    required this.scheme,
    required this.theme,
  });

  final ColorScheme scheme;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer.withOpacity(0.35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outline.withOpacity(0.06)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.tips_and_updates_rounded, color: scheme.tertiary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Tip: hold the phone steady and fill the frame with the affected area for clearer results.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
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
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(Icons.search_rounded, size: 22, color: scheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Search shortcuts & tools',
                  style: TextStyle(
                    fontSize: bodySize,
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(Icons.keyboard_arrow_up_rounded, color: scheme.outline, size: 22),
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
