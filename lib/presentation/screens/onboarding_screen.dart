// lib/presentation/screens/onboarding_screen.dart
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  late AnimationController _iconAnimController;
  late AnimationController _bgAnimController;
  late Animation<double> _iconScaleAnim;
  late Animation<double> _iconRotateAnim;
  late Animation<double> _bgAnim;

  final List<_OnboardingPageData> _pages = const [
    _OnboardingPageData(
      title: 'Welcome to\nKitchen Whirl',
      description:
          'Organize your recipes, track your cooking attempts, and keep everything in one beautiful place.',
      icon: Icons.restaurant_menu_rounded,
      accentColor: Color(0xFFFF6B35),
      bgColor: Color(0xFFFFF3EE),
      decorIcon1: Icons.egg_alt_rounded,
      decorIcon2: Icons.local_fire_department_rounded,
      decorIcon3: Icons.rice_bowl_rounded,
    ),
    _OnboardingPageData(
      title: 'Find the\nPerfect Recipe',
      description:
          'Use categories, difficulty, equipment, and time filters to quickly discover exactly what you want to cook.',
      icon: Icons.tune_rounded,
      accentColor: Color(0xFF2ECC71),
      bgColor: Color(0xFFEEFBF4),
      decorIcon1: Icons.search_rounded,
      decorIcon2: Icons.label_rounded,
      decorIcon3: Icons.timer_rounded,
    ),
    _OnboardingPageData(
      title: 'Favorites &\nShopping Lists',
      description:
          'Bookmark your favorite recipes and generate shopping lists from selected dishes in seconds.',
      icon: Icons.favorite_rounded,
      accentColor: Color(0xFFE74C3C),
      bgColor: Color(0xFFFEECEA),
      decorIcon1: Icons.bookmark_rounded,
      decorIcon2: Icons.shopping_cart_rounded,
      decorIcon3: Icons.star_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();

    _iconAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _bgAnimController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _iconScaleAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _iconAnimController, curve: Curves.elasticOut),
    );
    _iconRotateAnim = Tween<double>(begin: -0.3, end: 0.0).animate(
      CurvedAnimation(parent: _iconAnimController, curve: Curves.easeOutBack),
    );
    _bgAnim = Tween<double>(begin: 0.0, end: 1.0).animate(_bgAnimController);

    _iconAnimController.forward();
  }

  @override
  void dispose() {
    _iconAnimController.dispose();
    _bgAnimController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _currentPage = index);
    _iconAnimController.reset();
    _iconAnimController.forward();
  }

  void _finishOnboarding(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.markOnboardingSeen();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_currentPage];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      color: page.bgColor,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Stack(
            children: [
              // Animated decorative background orbs
              _AnimatedOrbs(page: page, animation: _bgAnim),

              // Floating decorative icons
              _FloatingIcons(page: page, animation: _bgAnim),

              // Main content
              Column(
                children: [
                  // Top bar
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Logo pill
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: page.accentColor.withOpacity(0.15),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.restaurant_menu_rounded,
                                  size: 16, color: page.accentColor),
                              const SizedBox(width: 6),
                              Text(
                                'Kitchen Whirl',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: page.accentColor,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Skip button
                        TextButton(
                          onPressed: () => _finishOnboarding(context),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.grey[600],
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                          ),
                          child: Row(
                            children: [
                              Text(
                                'Skip',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey[500],
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(Icons.arrow_forward_ios_rounded,
                                  size: 12, color: Colors.grey[500]),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Page view
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _pages.length,
                      onPageChanged: _onPageChanged,
                      itemBuilder: (context, index) {
                        return _OnboardingPage(
                          page: _pages[index],
                          iconScaleAnim: _iconScaleAnim,
                          iconRotateAnim: _iconRotateAnim,
                        );
                      },
                    ),
                  ),

                  // Bottom navigation
                  _BottomNav(
                    pages: _pages,
                    currentPage: _currentPage,
                    page: page,
                    pageController: _pageController,
                    onFinish: () => _finishOnboarding(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final _OnboardingPageData page;
  final Animation<double> iconScaleAnim;
  final Animation<double> iconRotateAnim;

  const _OnboardingPage({
    required this.page,
    required this.iconScaleAnim,
    required this.iconRotateAnim,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Main icon with animated card
          AnimatedBuilder(
            animation: Listenable.merge([iconScaleAnim, iconRotateAnim]),
            builder: (context, child) {
              return Transform.rotate(
                angle: iconRotateAnim.value,
                child: Transform.scale(
                  scale: iconScaleAnim.value,
                  child: child,
                ),
              );
            },
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(40),
                boxShadow: [
                  BoxShadow(
                    color: page.accentColor.withOpacity(0.25),
                    blurRadius: 40,
                    offset: const Offset(0, 16),
                    spreadRadius: 4,
                  ),
                  BoxShadow(
                    color: page.accentColor.withOpacity(0.08),
                    blurRadius: 0,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Subtle inner gradient circle
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          page.accentColor.withOpacity(0.12),
                          page.accentColor.withOpacity(0.04),
                        ],
                      ),
                    ),
                  ),
                  Icon(
                    page.icon,
                    size: 72,
                    color: page.accentColor,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 48),

          // Title
          Text(
            page.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w900,
              height: 1.1,
              letterSpacing: -1.0,
              color: Color(0xFF1A1A2E),
            ),
          ),

          const SizedBox(height: 20),

          // Accent divider
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: page.accentColor.withOpacity(0.4),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                width: 32,
                height: 3,
                decoration: BoxDecoration(
                  color: page.accentColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: page.accentColor.withOpacity(0.4),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Description
          Text(
            page.description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              height: 1.6,
              color: Colors.grey[600],
              fontWeight: FontWeight.w400,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final List<_OnboardingPageData> pages;
  final int currentPage;
  final _OnboardingPageData page;
  final PageController pageController;
  final VoidCallback onFinish;

  const _BottomNav({
    required this.pages,
    required this.currentPage,
    required this.page,
    required this.pageController,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    final isLast = currentPage == pages.length - 1;

    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 16, 32, 32),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Page indicators
          Row(
            children: List.generate(pages.length, (index) {
              final isActive = currentPage == index;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                margin: const EdgeInsets.only(right: 8),
                width: isActive ? 28 : 8,
                height: 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: isActive
                      ? page.accentColor
                      : page.accentColor.withOpacity(0.25),
                ),
              );
            }),
          ),

          // Next / Get Started button
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            child: GestureDetector(
              onTap: () {
                if (isLast) {
                  onFinish();
                } else {
                  pageController.nextPage(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeInOut,
                  );
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: EdgeInsets.symmetric(
                  horizontal: isLast ? 28 : 0,
                  vertical: 0,
                ),
                width: isLast ? null : 60,
                height: 60,
                decoration: BoxDecoration(
                  color: page.accentColor,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: page.accentColor.withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: isLast
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Text(
                            "Let's Cook!",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              letterSpacing: 0.3,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward_rounded,
                              color: Colors.white, size: 20),
                        ],
                      )
                    : const Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Animated background orbs
class _AnimatedOrbs extends StatelessWidget {
  final _OnboardingPageData page;
  final Animation<double> animation;

  const _AnimatedOrbs({required this.page, required this.animation});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = animation.value;
        return Stack(
          children: [
            Positioned(
              top: -60 + (t * 20),
              right: -60 + (t * 10),
              child: _Orb(
                size: 220,
                color: page.accentColor.withOpacity(0.12),
              ),
            ),
            Positioned(
              bottom: -80 + (t * 15),
              left: -50 + (t * 8),
              child: _Orb(
                size: 260,
                color: page.accentColor.withOpacity(0.08),
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).size.height * 0.4 + (t * 12),
              right: -30,
              child: _Orb(
                size: 120,
                color: page.accentColor.withOpacity(0.1),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Orb extends StatelessWidget {
  final double size;
  final Color color;

  const _Orb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}

// Floating decorative food icons
class _FloatingIcons extends StatelessWidget {
  final _OnboardingPageData page;
  final Animation<double> animation;

  const _FloatingIcons({required this.page, required this.animation});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = animation.value;
        return Stack(
          children: [
            Positioned(
              top: 100 + (math.sin(t * math.pi) * 12),
              left: 20,
              child: _DecorIcon(
                  icon: page.decorIcon1, color: page.accentColor, size: 22),
            ),
            Positioned(
              top: 180 + (math.cos(t * math.pi) * 10),
              right: 24,
              child: _DecorIcon(
                  icon: page.decorIcon2, color: page.accentColor, size: 18),
            ),
            Positioned(
              bottom: 150 + (math.sin(t * math.pi + 1) * 8),
              left: 36,
              child: _DecorIcon(
                  icon: page.decorIcon3, color: page.accentColor, size: 20),
            ),
          ],
        );
      },
    );
  }
}

class _DecorIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;

  const _DecorIcon(
      {required this.icon, required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.7),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, size: size, color: color.withOpacity(0.75)),
    );
  }
}

class _OnboardingPageData {
  final String title;
  final String description;
  final IconData icon;
  final Color accentColor;
  final Color bgColor;
  final IconData decorIcon1;
  final IconData decorIcon2;
  final IconData decorIcon3;

  const _OnboardingPageData({
    required this.title,
    required this.description,
    required this.icon,
    required this.accentColor,
    required this.bgColor,
    required this.decorIcon1,
    required this.decorIcon2,
    required this.decorIcon3,
  });
}