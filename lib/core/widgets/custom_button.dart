import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fitpro/core/constants/color_constants.dart';

/// A versatile, production-ready button widget for FitPro.
///
/// Supports primary (gradient), outlined, and text-only variants,
/// loading/disabled states, leading icons, and full-width layout.
class FitProButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isDisabled;
  final bool isFullWidth;
  final IconData? icon;
  final _ButtonVariant _variant;
  final double height;
  final double borderRadius;
  final TextStyle? labelStyle;
  final LinearGradient? gradient;

  /// Primary gradient button (default).
  const FitProButton.primary({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.isFullWidth = true,
    this.icon,
    this.height = 52,
    this.borderRadius = 12,
    this.labelStyle,
    this.gradient,
  }) : _variant = _ButtonVariant.primary;

  /// Outlined variant with border.
  const FitProButton.outlined({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.isFullWidth = true,
    this.icon,
    this.height = 52,
    this.borderRadius = 12,
    this.labelStyle,
    this.gradient,
  }) : _variant = _ButtonVariant.outlined;

  /// Text-only variant (no background or border).
  const FitProButton.text({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.isFullWidth = false,
    this.icon,
    this.height = 48,
    this.borderRadius = 12,
    this.labelStyle,
    this.gradient,
  }) : _variant = _ButtonVariant.text;

  @override
  State<FitProButton> createState() => _FitProButtonState();
}

enum _ButtonVariant { primary, outlined, text }

class _FitProButtonState extends State<FitProButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scaleController;
  late final Animation<double> _scaleAnimation;

  bool get _isEnabled =>
      !widget.isDisabled && !widget.isLoading && widget.onPressed != null;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.0,
      upperBound: 0.04,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    if (_isEnabled) _scaleController.forward();
  }

  void _onTapUp(TapUpDetails _) {
    _scaleController.reverse();
  }

  void _onTapCancel() {
    _scaleController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) => Transform.scale(
        scale: _scaleAnimation.value,
        child: child,
      ),
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        child: switch (widget._variant) {
          _ButtonVariant.primary => _buildPrimary(isDark),
          _ButtonVariant.outlined => _buildOutlined(isDark),
          _ButtonVariant.text => _buildText(isDark),
        },
      ),
    );
  }

  // ─── Primary (gradient) ────────────────────────────────────────────

  Widget _buildPrimary(bool isDark) {
    return SizedBox(
      width: widget.isFullWidth ? double.infinity : null,
      height: widget.height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _isEnabled ? AppColors.primary : AppColors.grey400,
          borderRadius: BorderRadius.circular(widget.borderRadius),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _isEnabled ? widget.onPressed : null,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            splashColor: AppColors.white.withValues(alpha: 0.15),
            highlightColor: AppColors.white.withValues(alpha: 0.05),
            child: _buildButtonContent(
              textColor: AppColors.white,
              loaderColor: AppColors.white,
            ),
          ),
        ),
      ),
    );
  }

  // ─── Outlined ──────────────────────────────────────────────────────

  Widget _buildOutlined(bool isDark) {
    final borderColor =
        _isEnabled ? AppColors.primary : AppColors.grey400;
    final textColor =
        _isEnabled ? AppColors.primary : AppColors.grey500;

    return SizedBox(
      width: widget.isFullWidth ? double.infinity : null,
      height: widget.height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(color: borderColor, width: 1.8),
          color: isDark
              ? AppColors.iosGroupedBackgroundSecondaryDark.withValues(alpha: 0.4)
              : AppColors.white,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _isEnabled ? widget.onPressed : null,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            splashColor: AppColors.primary.withValues(alpha: 0.08),
            child: _buildButtonContent(
              textColor: textColor,
              loaderColor: AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }

  // ─── Text ──────────────────────────────────────────────────────────

  Widget _buildText(bool isDark) {
    final textColor =
        _isEnabled ? AppColors.primary : AppColors.grey500;

    return SizedBox(
      height: widget.height,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isEnabled ? widget.onPressed : null,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          splashColor: AppColors.primary.withValues(alpha: 0.08),
          child: _buildButtonContent(
            textColor: textColor,
            loaderColor: AppColors.primary,
          ),
        ),
      ),
    );
  }

  // ─── Shared content ────────────────────────────────────────────────

  Widget _buildButtonContent({
    required Color textColor,
    required Color loaderColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Center(
        child: widget.isLoading
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation(loaderColor),
                ),
              )
            : Row(
                mainAxisSize: widget.isFullWidth
                    ? MainAxisSize.max
                    : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, size: 20, color: textColor),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    widget.label,
                    style: widget.labelStyle ??
                        GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                  ),
                ],
              ),
      ),
    );
  }
}
