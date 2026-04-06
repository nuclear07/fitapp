import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fitpro/core/constants/color_constants.dart';

/// A circular animated loader with a gradient sweep.
class FitProLoader extends StatefulWidget {
  final double size;
  final double strokeWidth;

  const FitProLoader({
    super.key,
    this.size = 48,
    this.strokeWidth = 4,
  });

  @override
  State<FitProLoader> createState() => _FitProLoaderState();
}

class _FitProLoaderState extends State<FitProLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.rotate(
            angle: _controller.value * 6.2832, // 2 * pi
            child: child,
          );
        },
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: CustomPaint(
            painter: _GradientLoaderPainter(
              strokeWidth: widget.strokeWidth,
            ),
          ),
        ),
      ),
    );
  }
}

class _GradientLoaderPainter extends CustomPainter {
  final double strokeWidth;

  _GradientLoaderPainter({required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final gradient = SweepGradient(
      colors: [
        AppColors.primary.withValues(alpha: 0.0),
        AppColors.primary,
        AppColors.accent,
      ],
      stops: const [0.0, 0.5, 1.0],
    );

    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      rect.deflate(strokeWidth / 2),
      0,
      5.8, // ~330°
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _GradientLoaderPainter old) =>
      old.strokeWidth != strokeWidth;
}

// ─────────────────────────────────────────────────────────────────────────────
/// Full-screen overlay loader with an optional message.
// ─────────────────────────────────────────────────────────────────────────────

class FitProOverlayLoader extends StatelessWidget {
  final String? message;

  const FitProOverlayLoader({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ColoredBox(
      color: (isDark ? Colors.black : Colors.white).withValues(alpha: 0.7),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const FitProLoader(size: 56),
            if (message != null) ...[
              const SizedBox(height: 20),
              Text(
                message!,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: isDark
                      ? AppColors.iosLabelPrimaryDark
                      : AppColors.iosLabelPrimary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Shows the overlay as a modal barrier on top of the current route.
  static void show(BuildContext context, {String? message}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      builder: (_) => PopScope(
        canPop: false,
        child: FitProOverlayLoader(message: message),
      ),
    );
  }

  /// Dismisses a previously-shown overlay.
  static void hide(BuildContext context) {
    Navigator.of(context, rootNavigator: true).pop();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
/// A small inline loader sized for use inside buttons.
// ─────────────────────────────────────────────────────────────────────────────

class FitProButtonLoader extends StatelessWidget {
  final double size;
  final Color? color;

  const FitProButtonLoader({
    super.key,
    this.size = 20,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: 2.5,
        valueColor: AlwaysStoppedAnimation(color ?? AppColors.white),
      ),
    );
  }
}
