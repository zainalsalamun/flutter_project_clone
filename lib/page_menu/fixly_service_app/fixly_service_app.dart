import 'package:flutter/material.dart';

import 'models/fixly_models.dart';
import 'pages/fixly_home_page.dart';
import 'pages/fixly_onboarding_page.dart';

class FixlyServiceApp extends StatefulWidget {
  const FixlyServiceApp({super.key});

  @override
  State<FixlyServiceApp> createState() => _FixlyServiceAppState();
}

class _FixlyServiceAppState extends State<FixlyServiceApp>
    with TickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _floatController;
  late final AnimationController _homeController;

  int _pageIndex = 0;
  int _selectedCategory = 0;
  bool _showHome = false;

  final List<FixlyServiceIntro> _intros = const [
    FixlyServiceIntro(
      titleTop: 'Home Services',
      titleAccent: 'Made Simple',
      subtitle: 'Book trusted professionals for everything your home needs.',
      icon: Icons.home_repair_service_rounded,
      accent: Color(0xFF2F6BFF),
    ),
    FixlyServiceIntro(
      titleTop: 'Fast Repairs',
      titleAccent: 'Near You',
      subtitle: 'Find electricians, plumbers, painters, and cleaners quickly.',
      icon: Icons.handyman_rounded,
      accent: Color(0xFFFFB703),
    ),
    FixlyServiceIntro(
      titleTop: 'Track Every Job',
      titleAccent: 'With Ease',
      subtitle: 'Manage bookings, arrival time, and payment from one place.',
      icon: Icons.fact_check_rounded,
      accent: Color(0xFF18C7A6),
    ),
  ];

  final List<FixlyServiceCategory> _categories = const [
    FixlyServiceCategory(
      title: 'Cleaning',
      subtitle: 'Deep home care',
      icon: Icons.cleaning_services_rounded,
      color: Color(0xFF18C7A6),
      jobs: ['House cleaning', 'Sofa wash', 'Kitchen care'],
    ),
    FixlyServiceCategory(
      title: 'Repair',
      subtitle: 'Quick fixes',
      icon: Icons.construction_rounded,
      color: Color(0xFFFFB703),
      jobs: ['AC service', 'Pipe leak', 'Door repair'],
    ),
    FixlyServiceCategory(
      title: 'Electric',
      subtitle: 'Safe wiring',
      icon: Icons.electrical_services_rounded,
      color: Color(0xFF2F6BFF),
      jobs: ['Lamp install', 'Socket repair', 'Panel check'],
    ),
    FixlyServiceCategory(
      title: 'Painting',
      subtitle: 'Fresh rooms',
      icon: Icons.format_paint_rounded,
      color: Color(0xFFFF6B6B),
      jobs: ['Wall paint', 'Texture', 'Waterproofing'],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _homeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _floatController.dispose();
    _homeController.dispose();
    super.dispose();
  }

  void _goHome() {
    setState(() => _showHome = true);
    _homeController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 520),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child:
            _showHome
                ? FixlyHomePage(
                  key: const ValueKey('home'),
                  intro: _homeController,
                  floatAnimation: _floatController,
                  categories: _categories,
                  selectedCategory: _selectedCategory,
                  onCategorySelected:
                      (index) => setState(() => _selectedCategory = index),
                  onBack: () => Navigator.pop(context),
                )
                : FixlyOnboardingPage(
                  key: const ValueKey('onboarding'),
                  pageController: _pageController,
                  floatAnimation: _floatController,
                  intros: _intros,
                  pageIndex: _pageIndex,
                  onPageChanged: (index) => setState(() => _pageIndex = index),
                  onSkip: _goHome,
                  onNext: () {
                    if (_pageIndex == _intros.length - 1) {
                      _goHome();
                    } else {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOutCubic,
                      );
                    }
                  },
                ),
      ),
    );
  }
}
