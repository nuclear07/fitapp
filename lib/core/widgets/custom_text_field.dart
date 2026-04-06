import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fitpro/core/constants/color_constants.dart';

/// A polished Material 3 text field for FitPro.
///
/// Supports labels, hints, prefix/suffix icons, password toggle,
/// validation, character counter, and custom input types.
class FitProTextField extends StatefulWidget {
  /// Descriptive label rendered above the field.
  final String? label;

  /// Placeholder text inside the field.
  final String? hint;

  /// External [TextEditingController].
  final TextEditingController? controller;

  /// Keyboard type (e.g. email, number).
  final TextInputType keyboardType;

  /// Prefix icon displayed inside the field.
  final IconData? prefixIcon;

  /// Suffix icon displayed inside the field (ignored for password fields).
  final IconData? suffixIcon;

  /// Called when the suffix icon is tapped (ignored for password fields).
  final VoidCallback? onSuffixTap;

  /// If true, the field masks input and shows a visibility toggle.
  final bool isPassword;

  /// Validation callback – return an error string or `null`.
  final String? Function(String?)? validator;

  /// Called whenever the text value changes.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits (e.g. pressing done).
  final ValueChanged<String>? onSubmitted;

  /// Text input action (next, done, etc.).
  final TextInputAction? textInputAction;

  /// Max number of characters (shows counter when set).
  final int? maxLength;

  /// Max lines for multiline input.
  final int maxLines;

  /// Whether the field is enabled.
  final bool enabled;

  /// Whether to auto-focus this field.
  final bool autofocus;

  /// Input formatters (e.g. digits only).
  final List<TextInputFormatter>? inputFormatters;

  /// External focus node.
  final FocusNode? focusNode;

  const FitProTextField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixTap,
    this.isPassword = false,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.maxLength,
    this.maxLines = 1,
    this.enabled = true,
    this.autofocus = false,
    this.inputFormatters,
    this.focusNode,
  });

  @override
  State<FitProTextField> createState() => _FitProTextFieldState();
}

class _FitProTextFieldState extends State<FitProTextField> {
  late bool _obscured;
  late FocusNode _focusNode;
  bool _ownsFocusNode = false;
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _obscured = widget.isPassword;
    if (widget.focusNode != null) {
      _focusNode = widget.focusNode!;
    } else {
      _focusNode = FocusNode();
      _ownsFocusNode = true;
    }
    _focusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (mounted) setState(() => _hasFocus = _focusNode.hasFocus);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    if (_ownsFocusNode) _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // ─── Label ─────────────────────────────────────────────
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: _hasFocus
                  ? AppColors.primary
                  : isDark
                      ? AppColors.iosLabelSecondaryDark
                      : AppColors.iosLabelSecondary,
            ),
          ),
          const SizedBox(height: 6),
        ],

        // ─── Field ─────────────────────────────────────────────
        TextFormField(
          controller: widget.controller,
          focusNode: _focusNode,
          obscureText: _obscured,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          maxLength: widget.maxLength,
          maxLines: widget.isPassword ? 1 : widget.maxLines,
          enabled: widget.enabled,
          autofocus: widget.autofocus,
          inputFormatters: widget.inputFormatters,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onSubmitted,
          validator: widget.validator,
          style: GoogleFonts.poppins(
            fontSize: 15,
            color: isDark
                ? AppColors.iosLabelPrimaryDark
                : AppColors.iosLabelPrimary,
          ),
          decoration: InputDecoration(
            hintText: widget.hint,
            counterText: widget.maxLength != null ? null : '',
            prefixIcon: widget.prefixIcon != null
                ? Icon(
                    widget.prefixIcon,
                    size: 20,
                    color: _hasFocus
                        ? AppColors.primary
                        : isDark
                            ? AppColors.grey500
                            : AppColors.grey600,
                  )
                : null,
            suffixIcon: _buildSuffix(isDark),
          ),
        ),
      ],
    );
  }

  Widget? _buildSuffix(bool isDark) {
    if (widget.isPassword) {
      return IconButton(
        icon: Icon(
          _obscured ? Icons.visibility_off_rounded : Icons.visibility_rounded,
          size: 20,
          color: _hasFocus
              ? AppColors.primary
              : isDark
                  ? AppColors.grey500
                  : AppColors.grey600,
        ),
        onPressed: () => setState(() => _obscured = !_obscured),
        splashRadius: 20,
      );
    }

    if (widget.suffixIcon != null) {
      return IconButton(
        icon: Icon(
          widget.suffixIcon,
          size: 20,
          color: _hasFocus
              ? AppColors.primary
              : isDark
                  ? AppColors.grey500
                  : AppColors.grey600,
        ),
        onPressed: widget.onSuffixTap,
        splashRadius: 20,
      );
    }

    return null;
  }
}
