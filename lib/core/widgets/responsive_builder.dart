import 'package:flutter/material.dart';

/// Breakpoints used throughout the app.
class Breakpoints {
  Breakpoints._();

  /// Widths below this value are considered mobile.
  static const double tablet = 600;
}

/// Provides [isMobile] and [isTablet] flags to its builder.
///
/// ```dart
/// ResponsiveBuilder(
///   builder: (context, isMobile, isTablet) {
///     return isMobile ? MobileLayout() : TabletLayout();
///   },
/// )
/// ```
class ResponsiveBuilder extends StatelessWidget {
  /// Builder callback receiving device-type flags.
  final Widget Function(
    BuildContext context,
    bool isMobile,
    bool isTablet,
  ) builder;

  const ResponsiveBuilder({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < Breakpoints.tablet;
    return builder(context, isMobile, !isMobile);
  }
}

/// Returns a different value depending on the current screen width.
///
/// ```dart
/// final columns = ResponsiveValue<int>(context, mobile: 2, tablet: 4);
/// ```
class ResponsiveValue<T> {
  final T mobile;
  final T tablet;

  const ResponsiveValue._({required this.mobile, required this.tablet});

  /// Resolves the value based on [context] screen width.
  factory ResponsiveValue(
    BuildContext context, {
    required T mobile,
    required T tablet,
  }) {
    return ResponsiveValue._(mobile: mobile, tablet: tablet);
  }

  /// Returns the appropriate value for the current screen size.
  T resolve(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width < Breakpoints.tablet ? mobile : tablet;
  }
}

/// Convenience extension on [BuildContext] for quick responsive value resolution.
extension ResponsiveContext on BuildContext {
  /// Returns [mobile] or [tablet] depending on screen width.
  T responsive<T>({required T mobile, required T tablet}) {
    final width = MediaQuery.sizeOf(this).width;
    return width < Breakpoints.tablet ? mobile : tablet;
  }

  bool get isMobile => MediaQuery.sizeOf(this).width < Breakpoints.tablet;
  bool get isTablet => MediaQuery.sizeOf(this).width >= Breakpoints.tablet;
}
