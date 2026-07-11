import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/app_colors.dart';

/// A reusable Material Design 3 text field.
///
/// Usage:
/// ```dart
/// CustomTextField(
///   label: 'Mobile Number',
///   hint: 'Enter 10-digit mobile number',
///   controller: _mobileController,
///   keyboardType: TextInputType.phone,
///   prefixIcon: Icons.phone_outlined,
/// )
///
/// // Password field:
/// CustomTextField(
///   label: 'Password',
///   controller: _passwordController,
///   isPassword: true,
///   prefixIcon: Icons.lock_outlined,
/// )
/// ```
class CustomTextField extends StatefulWidget {
  /// Floating label above the field.
  final String label;

  /// Placeholder hint text inside the field.
  final String? hint;

  /// Controller for reading / writing text value.
  final TextEditingController? controller;

  /// Keyboard type (text, phone, email, number, etc.).
  final TextInputType keyboardType;

  /// When true, text is obscured and a show/hide toggle is displayed.
  final bool isPassword;

  /// Optional leading icon inside the field.
  final IconData? prefixIcon;

  /// Optional trailing widget (overrides the password toggle when provided).
  final Widget? suffixIcon;

  /// Validation callback. Return an error string or null.
  final String? Function(String?)? validator;

  /// Called on every character change.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits the field (taps done / next).
  final VoidCallback? onSubmitted;

  /// Focus node for controlling focus programmatically.
  final FocusNode? focusNode;

  /// What action the keyboard submit button performs.
  final TextInputAction textInputAction;

  /// Input formatters applied to the field.
  final List<TextInputFormatter>? inputFormatters;

  /// Maximum number of lines. Defaults to 1.
  final int maxLines;

  /// When true the field is read-only.
  final bool readOnly;

  /// Whether the field is enabled.
  final bool enabled;

  const CustomTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.isPassword = false,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.textInputAction = TextInputAction.next,
    this.inputFormatters,
    this.maxLines = 1,
    this.readOnly = false,
    this.enabled = true,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      obscureText: widget.isPassword && _obscureText,
      maxLines: widget.isPassword ? 1 : widget.maxLines,
      readOnly: widget.readOnly,
      enabled: widget.enabled,
      inputFormatters: widget.inputFormatters,
      style: const TextStyle(
        fontSize: 15,
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w400,
      ),
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        labelStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 14,
        ),
        prefixIcon: widget.prefixIcon != null
            ? Icon(widget.prefixIcon, color: AppColors.primary, size: 20)
            : null,
        suffixIcon: _buildSuffixIcon(),
        filled: true,
        fillColor: widget.enabled
            ? AppColors.surfaceVariant
            : AppColors.divider.withOpacity(0.5),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: AppColors.divider.withOpacity(0.5)),
        ),
      ),
      validator: widget.validator,
      onChanged: widget.onChanged,
      onFieldSubmitted:
          widget.onSubmitted != null ? (_) => widget.onSubmitted!() : null,
    );
  }

  Widget? _buildSuffixIcon() {
    // Explicit suffix overrides the password toggle
    if (widget.suffixIcon != null) return widget.suffixIcon;

    if (widget.isPassword) {
      return IconButton(
        icon: Icon(
          _obscureText
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
          color: AppColors.textSecondary,
          size: 20,
        ),
        onPressed: () => setState(() => _obscureText = !_obscureText),
        splashRadius: 20,
      );
    }
    return null;
  }
}
