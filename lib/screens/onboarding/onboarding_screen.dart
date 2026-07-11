import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../widgets/custom_button.dart';
import '../auth/login_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Data model for a single onboarding page
// ─────────────────────────────────────────────────────────────────────────────

class _OnboardingPageData {
  final String title;
  final String description;
  final Widget illustration;

  const _OnboardingPageData({
    required this.title,
    required this.description,
    required this.illustration,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Onboarding Screen — StatefulWidget (was StatelessWidget)
// ─────────────────────────────────────────────────────────────────────────────

/// Onboarding screen for Ryan International School ERP Student App.
///
/// Hosts a [PageView] with 3 pages. Navigation to [LoginScreen] is triggered
/// by Skip, Sign In, and Get Started (last page Next).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // ── Page content definitions ────────────────────────────────────────────────
  static final List<_OnboardingPageData> _pages = [
    _OnboardingPageData(
      title: 'Everything You Need for School,\nAll in One Place',
      description:
          'Stay connected with your school through attendance, homework, '
          'exams, study materials, notifications and more—all from one secure app.',
      illustration: const _IllustrationPage1(),
    ),
    _OnboardingPageData(
      title: 'Track Your Academic Progress',
      description:
          'Monitor attendance, exam schedules, grades, report cards and '
          'academic performance anytime.',
      illustration: const _IllustrationPage2(),
    ),
    _OnboardingPageData(
      title: 'Never Miss an Update',
      description:
          'Receive homework, announcements, timetable updates and important '
          'school notifications instantly.',
      illustration: const _IllustrationPage3(),
    ),
  ];

  // ── Navigation helpers ──────────────────────────────────────────────────────

  void _goToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _onNext() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      // Last page — Get Started
      _goToLogin();
    }
  }

  void _onPageChanged(int index) {
    setState(() => _currentPage = index);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // ── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final bool isLastPage = _currentPage == _pages.length - 1;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top bar: logo + skip ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: _TopBar(onSkip: _goToLogin),
            ),

            const SizedBox(height: 8),

            // ── PageView ─────────────────────────────────────────────────────
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 16),

                          // Illustration card
                          _IllustrationCard(
                            height: screenHeight * 0.36,
                            child: page.illustration,
                          ),

                          const SizedBox(height: 32),

                          // Headline
                          Text(
                            page.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              height: 1.30,
                              letterSpacing: -0.3,
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Description
                          Text(
                            page.description,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textSecondary,
                              height: 1.65,
                              letterSpacing: 0.1,
                            ),
                          ),

                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // ── Bottom section (stays fixed outside PageView) ─────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  // Page indicator
                  _PageIndicator(
                    currentPage: _currentPage,
                    totalPages: _pages.length,
                  ),

                  const SizedBox(height: 24),

                  // Next / Get Started button
                  CustomButton(
                    label: isLastPage ? 'Get Started' : 'Next  →',
                    onPressed: _onNext,
                    height: 54,
                  ),

                  const SizedBox(height: 20),

                  // Footer
                  _Footer(onSignIn: _goToLogin),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Top Bar
// ─────────────────────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final VoidCallback onSkip;
  const _TopBar({required this.onSkip});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Logo mark + name
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: AppColors.primarySurface,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  Icons.school_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Ryan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),

        // Skip button
        TextButton(
          onPressed: onSkip,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.textSecondary,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text(
            'Skip',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Illustration Card (generic container — child passed in)
// ─────────────────────────────────────────────────────────────────────────────

class _IllustrationCard extends StatelessWidget {
  final double height;
  final Widget child;
  const _IllustrationCard({required this.height, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFF0F6FF),
        borderRadius: BorderRadius.circular(24),
      ),
      child: child,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Page Indicator
// ─────────────────────────────────────────────────────────────────────────────

class _PageIndicator extends StatelessWidget {
  final int currentPage;
  final int totalPages;

  const _PageIndicator({
    required this.currentPage,
    required this.totalPages,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalPages, (index) {
        final bool isActive = index == currentPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : AppColors.divider,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Footer
// ─────────────────────────────────────────────────────────────────────────────

class _Footer extends StatelessWidget {
  final VoidCallback onSignIn;
  const _Footer({required this.onSignIn});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Already have an account? ',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w400,
          ),
        ),
        GestureDetector(
          onTap: onSignIn,
          child: const Text(
            'Sign In',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
              decorationColor: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared bubble widgets (unchanged from original)
// ─────────────────────────────────────────────────────────────────────────────

class _CentralFigure extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _CentralFigure({
    this.icon = Icons.person_rounded,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.25),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Center(
        child: Icon(icon, color: Colors.white, size: 52),
      ),
    );
  }
}

class _IconBubble extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color iconColor;
  final String? label;
  final double size;

  const _IconBubble({
    required this.icon,
    required this.color,
    required this.iconColor,
    this.label,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(icon, color: iconColor, size: size * 0.46),
          if (label != null)
            Positioned(
              bottom: size * 0.12,
              right: size * 0.12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                decoration: BoxDecoration(
                  color: iconColor,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  label!,
                  style: TextStyle(
                    fontSize: size * 0.18,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Page 1 Illustration — Everything in one place (original design, untouched)
// ─────────────────────────────────────────────────────────────────────────────

class _IllustrationPage1 extends StatelessWidget {
  const _IllustrationPage1();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double w = constraints.maxWidth;
        final double h = constraints.maxHeight;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: w * 0.5 - 48,
              top: h * 0.28,
              child: const _CentralFigure(),
            ),
            Positioned(
              left: w * 0.05,
              top: h * 0.06,
              child: const _IconBubble(
                icon: Icons.calendar_today_rounded,
                color: Color(0xFFE8F5E9),
                iconColor: Color(0xFF388E3C),
                label: '15',
                size: 52,
              ),
            ),
            Positioned(
              left: w * 0.5 - 30,
              top: h * 0.03,
              child: const _IconBubble(
                icon: Icons.account_balance_rounded,
                color: Color(0xFFE3F2FD),
                iconColor: AppColors.primary,
                size: 60,
              ),
            ),
            Positioned(
              right: w * 0.05,
              top: h * 0.06,
              child: const _IconBubble(
                icon: Icons.school_rounded,
                color: Color(0xFFF3E5F5),
                iconColor: Color(0xFF7B1FA2),
                size: 52,
              ),
            ),
            Positioned(
              right: w * 0.04,
              top: h * 0.30,
              child: const _IconBubble(
                icon: Icons.menu_book_rounded,
                color: Color(0xFFFFF3E0),
                iconColor: Color(0xFFE65100),
                size: 48,
              ),
            ),
            Positioned(
              right: w * 0.06,
              bottom: h * 0.10,
              child: const _IconBubble(
                icon: Icons.table_chart_rounded,
                color: Color(0xFFE8F5E9),
                iconColor: Color(0xFF2E7D32),
                size: 52,
              ),
            ),
            Positioned(
              left: w * 0.04,
              bottom: h * 0.14,
              child: const _IconBubble(
                icon: Icons.notifications_rounded,
                color: Color(0xFFFFF8E1),
                iconColor: Color(0xFFF9A825),
                size: 48,
              ),
            ),
            Positioned(
              left: w * 0.06,
              top: h * 0.34,
              child: const _IconBubble(
                icon: Icons.checklist_rounded,
                color: Color(0xFFE0F7FA),
                iconColor: Color(0xFF00838F),
                size: 48,
              ),
            ),
            Positioned(
              right: w * 0.20,
              top: h * 0.12,
              child: const _IconBubble(
                icon: Icons.phone_android_rounded,
                color: Color(0xFFFCE4EC),
                iconColor: Color(0xFFC2185B),
                size: 42,
              ),
            ),
            Positioned(
              left: w * 0.20,
              bottom: h * 0.20,
              child: const _IconBubble(
                icon: Icons.star_rounded,
                color: Color(0xFFFFF3E0),
                iconColor: Color(0xFFFFA000),
                size: 36,
              ),
            ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Page 2 Illustration — Academic Progress
// ─────────────────────────────────────────────────────────────────────────────

class _IllustrationPage2 extends StatelessWidget {
  const _IllustrationPage2();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double w = constraints.maxWidth;
        final double h = constraints.maxHeight;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            // Central figure — green (academic theme)
            Positioned(
              left: w * 0.5 - 48,
              top: h * 0.28,
              child: const _CentralFigure(
                icon: Icons.person_rounded,
                color: Color(0xFF2E7D32),
              ),
            ),
            // Top-left: Grade / A+
            Positioned(
              left: w * 0.05,
              top: h * 0.06,
              child: const _IconBubble(
                icon: Icons.grade_rounded,
                color: Color(0xFFFFF8E1),
                iconColor: Color(0xFFF9A825),
                label: 'A+',
                size: 52,
              ),
            ),
            // Top-center: Bar chart
            Positioned(
              left: w * 0.5 - 30,
              top: h * 0.03,
              child: const _IconBubble(
                icon: Icons.bar_chart_rounded,
                color: Color(0xFFE3F2FD),
                iconColor: AppColors.primary,
                size: 60,
              ),
            ),
            // Top-right: Report card
            Positioned(
              right: w * 0.05,
              top: h * 0.06,
              child: const _IconBubble(
                icon: Icons.assignment_rounded,
                color: Color(0xFFF3E5F5),
                iconColor: Color(0xFF7B1FA2),
                size: 52,
              ),
            ),
            // Mid-right: Trophy
            Positioned(
              right: w * 0.04,
              top: h * 0.30,
              child: const _IconBubble(
                icon: Icons.emoji_events_rounded,
                color: Color(0xFFFFF3E0),
                iconColor: Color(0xFFE65100),
                size: 48,
              ),
            ),
            // Bottom-right: Trending up
            Positioned(
              right: w * 0.06,
              bottom: h * 0.10,
              child: const _IconBubble(
                icon: Icons.trending_up_rounded,
                color: Color(0xFFE8F5E9),
                iconColor: Color(0xFF2E7D32),
                size: 52,
              ),
            ),
            // Bottom-left: Attendance
            Positioned(
              left: w * 0.04,
              bottom: h * 0.14,
              child: const _IconBubble(
                icon: Icons.how_to_reg_rounded,
                color: Color(0xFFE0F7FA),
                iconColor: Color(0xFF00838F),
                size: 48,
              ),
            ),
            // Mid-left: Exam / quiz
            Positioned(
              left: w * 0.06,
              top: h * 0.34,
              child: const _IconBubble(
                icon: Icons.quiz_rounded,
                color: Color(0xFFFCE4EC),
                iconColor: Color(0xFFC2185B),
                size: 48,
              ),
            ),
            // Near center: Medal
            Positioned(
              left: w * 0.20,
              bottom: h * 0.20,
              child: const _IconBubble(
                icon: Icons.military_tech_rounded,
                color: Color(0xFFFFF3E0),
                iconColor: Color(0xFFFFA000),
                size: 36,
              ),
            ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Page 3 Illustration — Notifications & Communication
// ─────────────────────────────────────────────────────────────────────────────

class _IllustrationPage3 extends StatelessWidget {
  const _IllustrationPage3();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double w = constraints.maxWidth;
        final double h = constraints.maxHeight;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            // Central figure — orange (communication theme)
            Positioned(
              left: w * 0.5 - 48,
              top: h * 0.28,
              child: const _CentralFigure(
                icon: Icons.person_rounded,
                color: Color(0xFFE65100),
              ),
            ),
            // Top-left: Bell with badge
            Positioned(
              left: w * 0.05,
              top: h * 0.06,
              child: const _IconBubble(
                icon: Icons.notifications_active_rounded,
                color: Color(0xFFFFF8E1),
                iconColor: Color(0xFFF9A825),
                label: '3',
                size: 52,
              ),
            ),
            // Top-center: Megaphone / announcement
            Positioned(
              left: w * 0.5 - 30,
              top: h * 0.03,
              child: const _IconBubble(
                icon: Icons.campaign_rounded,
                color: Color(0xFFFCE4EC),
                iconColor: Color(0xFFC2185B),
                size: 60,
              ),
            ),
            // Top-right: Chat / message
            Positioned(
              right: w * 0.05,
              top: h * 0.06,
              child: const _IconBubble(
                icon: Icons.chat_bubble_rounded,
                color: Color(0xFFE3F2FD),
                iconColor: AppColors.primary,
                size: 52,
              ),
            ),
            // Mid-right: Homework
            Positioned(
              right: w * 0.04,
              top: h * 0.30,
              child: const _IconBubble(
                icon: Icons.edit_note_rounded,
                color: Color(0xFFF3E5F5),
                iconColor: Color(0xFF7B1FA2),
                size: 48,
              ),
            ),
            // Bottom-right: Timetable update
            Positioned(
              right: w * 0.06,
              bottom: h * 0.10,
              child: const _IconBubble(
                icon: Icons.schedule_rounded,
                color: Color(0xFFE8F5E9),
                iconColor: Color(0xFF2E7D32),
                size: 52,
              ),
            ),
            // Bottom-left: Email
            Positioned(
              left: w * 0.04,
              bottom: h * 0.14,
              child: const _IconBubble(
                icon: Icons.mark_email_read_rounded,
                color: Color(0xFFE0F7FA),
                iconColor: Color(0xFF00838F),
                size: 48,
              ),
            ),
            // Mid-left: Phone / push notification
            Positioned(
              left: w * 0.06,
              top: h * 0.34,
              child: const _IconBubble(
                icon: Icons.phone_android_rounded,
                color: Color(0xFFFFF3E0),
                iconColor: Color(0xFFE65100),
                size: 48,
              ),
            ),
            // Near center: Check / done
            Positioned(
              left: w * 0.20,
              bottom: h * 0.20,
              child: const _IconBubble(
                icon: Icons.check_circle_rounded,
                color: Color(0xFFE8F5E9),
                iconColor: Color(0xFF388E3C),
                size: 36,
              ),
            ),
          ],
        );
      },
    );
  }
}
