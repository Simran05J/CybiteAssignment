import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';

/// Student Login Screen for Ryan International School ERP Student App.
///
/// Handles Google Sign-In via [AuthService], Firestore user creation/update,
/// error display via SnackBar, and navigation to [DashboardScreen] on success.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoading = false;

  // ── Google Sign-In ────────────────────────────────────────────────────────

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isLoading = true);

    try {
      print('[LoginScreen] Starting Google Sign-In flow...');
      final result = await AuthService.instance.signInWithGoogle();

      if (!mounted) return;

      if (result == null) {
        print('[LoginScreen] Google Sign-In flow cancelled by user.');
        setState(() => _isLoading = false);
        return;
      }

      print('[LoginScreen] Google Sign-In flow completed. Navigating to DashboardScreen.');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    } on FirebaseAuthException catch (e) {
      print('[LoginScreen] FirebaseAuthException caught: ${e.code} - ${e.message}');
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showError('Auth Error: ${e.message ?? e.code}');
    } catch (e, stackTrace) {
      print('[LoginScreen] Generic Exception caught: $e');
      print(stackTrace);
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showError('Error: ${e.toString()}');
    }
  }

  // ── Error display ─────────────────────────────────────────────────────────

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline_rounded,
                color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
      ),
    );
  }



  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top -
                  MediaQuery.of(context).padding.bottom,
            ),
            child: IntrinsicHeight(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 48),

                    // ── Logo + School identity ─────────────────────────────
                    const _SchoolHeader(),

                    const SizedBox(height: 40),

                    // ── Description card ──────────────────────────────────
                    const _DescriptionCard(),

                    const SizedBox(height: 48),

                    // ── Google Sign-In button ─────────────────────────────
                    _GoogleSignInButton(
                      isLoading: _isLoading,
                      onPressed: _isLoading ? null : _handleGoogleSignIn,
                    ),

                    const SizedBox(height: 20),

                    // ── Help text ─────────────────────────────────────────
                    const _HelpText(),

                    const Spacer(),

                    // ── Version footer ────────────────────────────────────
                    const _VersionFooter(),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// School Header  (unchanged from original)
// ─────────────────────────────────────────────────────────────────────────────

class _SchoolHeader extends StatelessWidget {
  const _SchoolHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 110,
          height: 110,
          decoration: BoxDecoration(
            color: AppColors.primarySurface,
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.primaryLight.withOpacity(0.3),
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.14),
                blurRadius: 28,
                spreadRadius: 2,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Center(
            child: Icon(
              Icons.school_rounded,
              size: 58,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          AppConstants.appName,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
            letterSpacing: 0.2,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            'STUDENT PORTAL',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 2.0,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Description Card  (unchanged from original)
// ─────────────────────────────────────────────────────────────────────────────

class _DescriptionCard extends StatelessWidget {
  const _DescriptionCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryLight.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.lock_rounded,
              size: 20,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Text(
              'Access your attendance, homework and academic progress in one secure place.',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary,
                height: 1.6,
                letterSpacing: 0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Google Sign-In Button  (now receives loading + callback)
// ─────────────────────────────────────────────────────────────────────────────

class _GoogleSignInButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback? onPressed;

  const _GoogleSignInButton({
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.textPrimary,
          elevation: 2,
          shadowColor: Colors.black.withOpacity(0.12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.divider, width: 1.5),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor:
                      AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const _GoogleLogo(size: 22),
                  const SizedBox(width: 12),
                  Text(
                    'Continue with Google',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Google Logo — official "G" mark, correct orientation
// ─────────────────────────────────────────────────────────────────────────────

/// Renders the official Google "G" logo using Image.network with a CustomPaint fallback.
class _GoogleLogo extends StatelessWidget {
  final double size;
  const _GoogleLogo({this.size = 24});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      'https://www.gstatic.com/images/branding/product/1x/g_logo_24dp.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return CustomPaint(
          size: Size(size, size),
          painter: _GoogleLogoPainter(),
        );
      },
    );
  }
}

/// Draws the Google "G" mark:
///
/// Starting from the top (12 o'clock), going clockwise:
///   Blue  → top-right arc  (~90° sweep)
///   Red   → right arc      (~90° sweep)
///   Yellow→ bottom arc     (~90° sweep)
///   Green → left arc       (~90° sweep)
///
/// The horizontal crossbar at mid-right is drawn in Blue.
class _GoogleLogoPainter extends CustomPainter {
  static const Color _blue   = Color(0xFF4285F4);
  static const Color _red    = Color(0xFFEA4335);
  static const Color _yellow = Color(0xFFFBBC05);
  static const Color _green  = Color(0xFF34A853);

  @override
  void paint(Canvas canvas, Size size) {
    final double cx = size.width  / 2;
    final double cy = size.height / 2;

    // Outer ring radius and stroke width
    final double radius      = size.width * 0.46;
    final double strokeWidth = size.width * 0.20;

    final Paint arcPaint = Paint()
      ..style      = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap  = StrokeCap.butt;

    final Rect arcRect =
        Rect.fromCircle(center: Offset(cx, cy), radius: radius);

    // ── Arcs (clockwise) ───────────────────────────────────────────────────
    //
    //  Segment   | start (rad)   | sweep (rad)     | colour
    // -----------|---------------|-----------------|-------
    //  Blue      | -0.15         |  π/4 + 0.15     | Blue   (right → bottom-right)
    //  Green     |  π/4          |  π/2            | Green  (bottom-right → left)
    //  Yellow    |  3*π/4        |  π/2            | Yellow (left → top-left)
    //  Red       |  -3*π/4       |  π/2            | Red    (top-left → top-right)
    //
    // The gap in the logo is in the upper right quadrant (between Red and Blue).

    // Blue — meets the crossbar at 0 rad and sweeps down to bottom-right (π/4)
    arcPaint.color = _blue;
    canvas.drawArc(arcRect, -0.15, 0.15 + math.pi / 4, false, arcPaint);

    // Green — bottom-right (π/4) → bottom-left (3*π/4)
    arcPaint.color = _green;
    canvas.drawArc(arcRect, math.pi / 4, math.pi / 2, false, arcPaint);

    // Yellow — bottom-left (3*π/4) → top-left (5*π/4 or -3*π/4)
    arcPaint.color = _yellow;
    canvas.drawArc(arcRect, 3 * math.pi / 4, math.pi / 2, false, arcPaint);

    // Red — top-left (-3*π/4) → top-right (-π/4)
    arcPaint.color = _red;
    canvas.drawArc(arcRect, -3 * math.pi / 4, math.pi / 2, false, arcPaint);

    // ── Horizontal crossbar (blue) ──────────────────────────────────────────
    //
    // The bar runs from the centre to the right edge of the ring,
    // centred vertically on cy.
    final double barTop    = cy - strokeWidth / 2;
    final double barHeight = strokeWidth;
    // Start at centre, end at outer radius + half strokeWidth
    final double barLeft   = cx;
    final double barRight  = cx + radius + strokeWidth / 2;

    final Paint barPaint = Paint()
      ..color = _blue
      ..style = PaintingStyle.fill;

    canvas.drawRect(
      Rect.fromLTWH(barLeft, barTop, barRight - barLeft, barHeight),
      barPaint,
    );

    // ── White circle cutout — clears the hollow centre ──────────────────────
    final Paint cutPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(cx, cy),
      radius - strokeWidth / 2,
      cutPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// Help Text  (unchanged from original)
// ─────────────────────────────────────────────────────────────────────────────

class _HelpText extends StatelessWidget {
  const _HelpText();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'Need help?',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: AppColors.textHint,
          ),
        ),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: () {
            // TODO: Contact administration action
          },
          child: const Text(
            'Contact School Administration',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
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
// Version Footer  (unchanged from original)
// ─────────────────────────────────────────────────────────────────────────────

class _VersionFooter extends StatelessWidget {
  const _VersionFooter();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Divider(color: AppColors.divider, thickness: 1),
        const SizedBox(height: 10),
        Text(
          'Version ${AppConstants.appVersion}',
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textHint,
            letterSpacing: 0.4,
          ),
        ),
      ],
    );
  }
}
