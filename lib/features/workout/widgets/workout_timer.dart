import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/helpers.dart';

/// A circular timer widget used during an active workout session.
///
/// Displays a large time readout surrounded by a circular progress arc.
/// Changes colour when switching between exercise and rest phases.
class WorkoutTimer extends StatelessWidget {
  /// Elapsed seconds to display.
  final int elapsedSeconds;

  /// Total expected seconds for the current phase (exercise or rest).
  /// Used to compute the circular progress. If null, progress is indeterminate.
  final int? totalSeconds;

  /// `true` when the timer is in a rest phase (colour changes accordingly).
  final bool isRestPhase;

  /// `true` when the timer is actively counting.
  final bool isRunning;

  /// Called when the pause/play button is tapped.
  final VoidCallback? onToggle;

  /// Diameter of the timer circle.
  final double size;

  const WorkoutTimer({
    super.key,
    required this.elapsedSeconds,
    this.totalSeconds,
    this.isRestPhase = false,
    this.isRunning = true,
    this.onToggle,
    this.size = 220,
  });

  // ── Colours ──────────────────────────────────────────────────────────

  Color get _activeColor =>
      isRestPhase ? AppColors.gradientGreen : AppColors.primary;

  Color get _trackColor =>
      isRestPhase
          ? AppColors.gradientGreen.withValues(alpha: 0.15)
          : AppColors.primary.withValues(alpha: 0.15);

  double get _progress {
    if (totalSeconds == null || totalSeconds == 0) return 0;
    return (elapsedSeconds / totalSeconds!).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // ── Circular progress ─────────────────────────────────
          SizedBox(
            width: size,
            height: size,
            child: CustomPaint(
              painter: _ArcPainter(
                progress: _progress,
                activeColor: _activeColor,
                trackColor: _trackColor,
                strokeWidth: 8,
              ),
            ),
          ),

          // ── Inner content ─────────────────────────────────────
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Phase label
              Text(
                isRestPhase ? 'REST' : 'EXERCISE',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                  color: _activeColor.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(height: 4),

              // Time display
              Text(
                Helpers.formatTimer(elapsedSeconds),
                style: GoogleFonts.poppins(
                  fontSize: 42,
                  fontWeight: FontWeight.w700,
                  color: _activeColor,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 8),

              // Pause / Play button
              GestureDetector(
                onTap: onToggle,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _activeColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isRunning
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    size: 28,
                    color: _activeColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Custom painter for the circular arc
// ─────────────────────────────────────────────────────────────────────────────

class _ArcPainter extends CustomPainter {
  final double progress;
  final Color activeColor;
  final Color trackColor;
  final double strokeWidth;

  _ArcPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide / 2) - strokeWidth;

    // Track
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    // Progress arc
    if (progress > 0) {
      final arcPaint = Paint()
        ..color = activeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      final sweepAngle = 2 * math.pi * progress;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2, // start at 12 o'clock
        sweepAngle,
        false,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.progress != progress ||
      old.activeColor != activeColor ||
      old.trackColor != trackColor;
}
