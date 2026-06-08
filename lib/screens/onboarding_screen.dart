import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _pages = [
    {
      'titleKey': 'onboard1Title',
      'descKey':  'onboard1Desc',
      'image':    'assets/images/onboard1.png',
      'btnKey':   'getStarted',
    },
    {
      'titleKey': 'onboard2Title',
      'descKey':  'onboard2Desc',
      'image':    'assets/images/onboard2.png',
      'btnKey':   'continue',
    },
    {
      'titleKey': 'onboard3Title',
      'descKey':  'onboard3Desc',
      'image':    'assets/images/onboard3.png',
      'btnKey':   'next',
    },
  ];

  void _next() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      context.go('/login');
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemCount: _pages.length,
            itemBuilder: (context, index) {
              final page = _pages[index];
              return _OnboardPage(
                image:  page['image']!,
                title:  loc.translate(page['titleKey']!),
                desc:   loc.translate(page['descKey']!),
              );
            },
          ),
          // Skip
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            right: 20,
            child: TextButton(
              onPressed: () => context.go('/login'),
              child: Text(loc.translate('skip'),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontFamily: 'Cairo', fontSize: 14)),
            ),
          ),
          // Bottom controls
          Positioned(
            bottom: 48, left: 24, right: 24,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_pages.length, (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPage == i ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentPage == i
                          ? AppColors.primary : AppColors.divider,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  )),
                ),
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: _next,
                  child: Text(
                    _currentPage == _pages.length - 1
                        ? loc.translate('next')
                        : loc.translate(_pages[_currentPage]['btnKey']!),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardPage extends StatelessWidget {
  final String image;
  final String title;
  final String desc;

  const _OnboardPage({
    required this.image,
    required this.title,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Full-width image (top 60% of screen)
        Expanded(
          flex: 6,
          child: Image.asset(
            image,
            width: double.infinity,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            errorBuilder: (_, __, ___) => Container(
              color: AppColors.primary,
              child: Center(
                child: Icon(Icons.image_outlined,
                  color: Colors.white54, size: 80),
              ),
            ),
          ),
        ),
        // Text section
        Expanded(
          flex: 4,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: Column(
              children: [
                Text(title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700)),
                const SizedBox(height: 14),
                Text(desc,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textSecondary, height: 1.6)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 100), // space for bottom controls
      ],
    );
  }
}
