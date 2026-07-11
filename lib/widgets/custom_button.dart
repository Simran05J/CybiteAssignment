import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

/// A reusable elevated button following Material Design 3 conventions.
///
/// Usage:
/// ```dart
/// CustomButton(
///   label: 'Login',
///   onPressed: () {},
/// )
///
/// // Loading state:
/// CustomButton(
///   label: 'Login',
///   onPressed: () {},
///   isLoading: true,
/// )
///
/// // Full width (default) or custom width:
/// CustomButton(
///   label: 'Submit',
///   onPressed: () {},
///   width: 200,
/// )
/// ```
class CustomButton extends StatelessWidget {
  /// Text displayed on the button.
  final String label;

  /// Callback triggered when the button is tapped.
  /// Set to null to disable the button.
  final VoidCallback? onPressed;

  /// When true, replaces the label with a [CircularProgressIndicator].
  final bool isLoading;

  /// Optional icon displayed before the label.
  final IconData? icon;

  /// Button width. Defaults to [double.infinity] (full width).
  final double? width;

  /// Button height. Defaults to 52.
  final double height;

  /// Background color. Defaults to [AppColors.primary].
  final Color? backgroundColor;

  /// Text / icon color. Defaults to [Colors.white].
  final Color? foregroundColor;

  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.width,
    this.height = 52,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = onPressed == null || isLoading;

    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: isDisabled ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? AppColors.primary,
          foregroundColor: foregroundColor ?? Colors.white,
          disabledBackgroundColor: AppColors.primaryLight.withOpacity(0.5),
          disabledForegroundColor: Colors.white70,
          elevation: isDisabled ? 0 : 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : icon != null
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 20),
                      const SizedBox(width: 8),
                      Text(label),
                    ],
                  )
                : Text(label),
      ),
    );
  }
}
