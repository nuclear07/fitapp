import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:fitpro/core/constants/color_constants.dart';

/// A tappable card with a customisable gradient background,
/// rounded corners, shadow, and an optional glassmorphism effect.
class GradientCard extends StatelessWidget {
  /// The widget rendered inside the card.
  final Widget child;

  /// Gradient to paint the background (defaults to [AppColors.primaryGradient]).
  final Gradient? gradient;

  /// Corner radius (default 16).
  final double borderRadius;

  /// Tap callback.
  final VoidCallback? onTap;

  /// When true a frosted-glass overlay is applied using [BackdropFilter].
  final bool glassmorphism;

  /// Inner padding.
  final EdgeInsetsGeometry padding;

  /// Outer margin.
  final EdgeInsetsGeometry margin;

  /// Elevation-like shadow blur.
  final double elevation;

  const GradientCard({
    super.key,
    required this.child,
    this.gradient,
    this.borderRadius = 16,
    this.onTap,
    this.glassmorphism = false,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.elevation = 8,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveGradient = gradient ?? AppColors.primaryGradient;
    final radius = BorderRadius.circular(borderRadius);

    return Padding(
      padding: margin,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: effectiveGradient,
          borderRadius: radius,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            splashColor: AppColors.white.withValues(alpha: 0.12),
            highlightColor: AppColors.white.withValues(alpha: 0.06),
            child: glassmorphism
                ? ClipRRect(
                    borderRadius: radius,
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        padding: padding,
                        decoration: BoxDecoration(
                          borderRadius: radius,
                          color: AppColors.white.withValues(alpha: 0.15),
                          border: Border.all(
                            color: AppColors.white.withValues(alpha: 0.2),
                          ),
                        ),
                        child: child,
                      ),
                    ),
                  )
                : Padding(
                    padding: padding,
                    child: child,
                  ),
          ),
        ),
      ),
    );
  }
}
