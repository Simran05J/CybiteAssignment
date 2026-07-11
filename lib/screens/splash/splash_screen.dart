import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../onboarding/onboarding_screen.dart';

/// Splash screen for Ryan International School ERP Student App.
///
/// Displays for 2 seconds then navigates to [DashboardScreen] if already logged in,
/// or [OnboardingScreen] if not logged in.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  /// Waits 2 seconds then replaces the splash with the appropriate next screen.
  Future<void> _navigateToNext() async {
    await Future.delayed(const Duration(seconds: 2));

    // Guard against navigation after the widget has been disposed.
    if (!mounted) return;

    final User? user = FirebaseAuth.instance.currentUser;
    final Widget nextScreen = user != null
        ? const DashboardScreen()
        : const OnboardingScreen();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => nextScreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: _SplashBody(),
    );
  }
}

class _SplashBody extends StatelessWidget {
  const _SplashBody();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          // ── Top spacer — pushes logo to visual center ─────────────────────
          const Spacer(flex: 3),

          // ── Logo ──────────────────────────────────────────────────────────
          const _LogoBadge(),

          const SizedBox(height: 32),

          // ── School name ───────────────────────────────────────────────────
          const _SchoolName(),

          const SizedBox(height: 10),

          // ── Tagline ───────────────────────────────────────────────────────
          const _Tagline(),

          // ── Bottom spacer ─────────────────────────────────────────────────
          const Spacer(flex: 2),

          // ── Loading text ──────────────────────────────────────────────────
          const _LoadingText(),

          const SizedBox(height: 32),

          // ── Footer ────────────────────────────────────────────────────────
          const _Footer(),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Logo Badge
// ─────────────────────────────────────────────────────────────────────────────

class _LogoBadge extends StatelessWidget {
  const _LogoBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      height: 140,
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.12),
            blurRadius: 32,
            spreadRadius: 4,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          Icons.school_rounded,
          size: 72,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// School Name
// ─────────────────────────────────────────────────────────────────────────────

class _SchoolName extends StatelessWidget {
  const _SchoolName();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Text(
        AppConstants.appName,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
          letterSpacing: 0.2,
          height: 1.25,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tagline
// ─────────────────────────────────────────────────────────────────────────────

class _Tagline extends StatelessWidget {
  const _Tagline();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Left dot
        _TaglineDot(),
        const SizedBox(width: 8),
        const Text(
          'SMART LEARNING  •  SMART CAMPUS',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
            letterSpacing: 1.8,
          ),
        ),
        const SizedBox(width: 8),
        // Right dot
        _TaglineDot(),
      ],
    );
  }
}

class _TaglineDot extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 5,
      height: 5,
      decoration: const BoxDecoration(
        color: AppColors.primaryLight,
        shape: BoxShape.circle,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Loading Text
// ─────────────────────────────────────────────────────────────────────────────

class _LoadingText extends StatelessWidget {
  const _LoadingText();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Thin progress indicator (visual only — no actual loading logic)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 64),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: null, // indeterminate — purely decorative
              minHeight: 3,
              backgroundColor: AppColors.primarySurface,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.primaryLight),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Loading your learning experience...',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: AppColors.textHint,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Footer
// ─────────────────────────────────────────────────────────────────────────────

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Decorative divider with dots
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 48),
          child: Row(
            children: [
              Expanded(
                child: Divider(
                  color: AppColors.divider,
                  thickness: 1,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: List.generate(3, (i) => _FooterDot(i)),
                ),
              ),
              Expanded(
                child: Divider(
                  color: AppColors.divider,
                  thickness: 1,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'EXCELLENCE IN EDUCATION SINCE 1976',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AppColors.textHint,
            letterSpacing: 2.0,
          ),
        ),
      ],
    );
  }
}

class _FooterDot extends StatelessWidget {
  final int index;
  const _FooterDot(this.index);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 4,
      height: 4,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: index == 1 ? AppColors.primaryLight : AppColors.divider,
        shape: BoxShape.circle,
      ),
    );
  }
}
