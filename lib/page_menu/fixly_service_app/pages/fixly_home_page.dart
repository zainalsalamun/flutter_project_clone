import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/fixly_models.dart';

class FixlyHomePage extends StatelessWidget {
  const FixlyHomePage({
    super.key,
    required this.intro,
    required this.floatAnimation,
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.onBack,
  });

  final Animation<double> intro;
  final Animation<double> floatAnimation;
  final List<FixlyServiceCategory> categories;
  final int selectedCategory;
  final ValueChanged<int> onCategorySelected;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final active = categories[selectedCategory];
    return SafeArea(
      bottom: false,
      child: FadeTransition(
        opacity: CurvedAnimation(parent: intro, curve: Curves.easeOut),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.06),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: intro, curve: Curves.easeOutCubic)),
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 30),
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back_ios_new_rounded),
                    color: const Color(0xFF1F2937),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFF3F6FB),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.notifications_none_rounded),
                    color: const Color(0xFF1F2937),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFF3F6FB),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Hello, Zainal',
                style: TextStyle(
                  color: Color(0xFF9AA4B2),
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'What service do\nyou need today?',
                style: TextStyle(
                  color: Color(0xFF273142),
                  fontSize: 31,
                  height: 1.08,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 22),
              Container(
                height: 54,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F7FB),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.search_rounded, color: Color(0xFF9AA4B2)),
                    SizedBox(width: 10),
                    Text(
                      'Search home service',
                      style: TextStyle(
                        color: Color(0xFF9AA4B2),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 118,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: categories.length,
                  separatorBuilder:
                      (context, index) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    return _ServiceMenuCard(
                      category: categories[index],
                      isSelected: selectedCategory == index,
                      onTap: () => onCategorySelected(index),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 420),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.08, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: _FeaturedServicePanel(
                  key: ValueKey(active.title),
                  category: active,
                  animation: floatAnimation,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Popular jobs',
                style: TextStyle(
                  color: Color(0xFF273142),
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 14),
              for (final job in active.jobs)
                _JobTile(title: job, color: active.color, icon: active.icon),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServiceMenuCard extends StatelessWidget {
  const _ServiceMenuCard({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final FixlyServiceCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        width: isSelected ? 140 : 96,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? category.color : const Color(0xFFF4F7FB),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: category.color.withValues(alpha: isSelected ? 0.25 : 0),
              blurRadius: 20,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              category.icon,
              color: isSelected ? Colors.white : category.color,
              size: 28,
            ),
            const Spacer(),
            Text(
              category.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF273142),
                fontWeight: FontWeight.w900,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              category.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color:
                    isSelected
                        ? Colors.white.withValues(alpha: 0.74)
                        : const Color(0xFF9AA4B2),
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedServicePanel extends StatelessWidget {
  const _FeaturedServicePanel({
    super.key,
    required this.category,
    required this.animation,
  });

  final FixlyServiceCategory category;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: category.color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${category.title} service',
                  style: const TextStyle(
                    color: Color(0xFF273142),
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Verified pros available today near your area.',
                  style: TextStyle(
                    color: const Color(0xFF273142).withValues(alpha: 0.56),
                    height: 1.4,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: category.color,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'Book now',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          AnimatedBuilder(
            animation: animation,
            builder: (context, _) {
              final wave = math.sin(animation.value * math.pi);
              return Transform.translate(
                offset: Offset(0, -wave * 8),
                child: Container(
                  width: 86,
                  height: 86,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: category.color.withValues(alpha: 0.18),
                        blurRadius: 22,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Icon(category.icon, color: category.color, size: 42),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _JobTile extends StatelessWidget {
  const _JobTile({
    required this.title,
    required this.color,
    required this.icon,
  });

  final String title;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFD),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 23),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF273142),
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Color(0xFFC3CAD5),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}
