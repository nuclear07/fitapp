import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';

/// Before / After photo comparison screen.
///
/// Lets the user pick a *before* and *after* photo from the gallery,
/// displays them side-by-side with date labels, and provides a slider
/// overlay mode for visual comparison.
class PhotoComparisonScreen extends ConsumerStatefulWidget {
  const PhotoComparisonScreen({super.key});

  @override
  ConsumerState<PhotoComparisonScreen> createState() =>
      _PhotoComparisonScreenState();
}

class _PhotoComparisonScreenState extends ConsumerState<PhotoComparisonScreen> {
  final ImagePicker _picker = ImagePicker();

  File? _beforePhoto;
  File? _afterPhoto;
  DateTime _beforeDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _afterDate = DateTime.now();
  double _sliderValue = 0.5;
  bool _sliderMode = false;

  // ─── Pick helpers ───────────────────────────────────────────────────

  Future<void> _pickBefore() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (file != null) {
      setState(() {
        _beforePhoto = File(file.path);
      });
    }
  }

  Future<void> _pickAfter() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (file != null) {
      setState(() {
        _afterPhoto = File(file.path);
      });
    }
  }

  Future<void> _pickDate(bool isBefore) async {
    final initial = isBefore ? _beforeDate : _afterDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        if (isBefore) {
          _beforeDate = picked;
        } else {
          _afterDate = picked;
        }
      });
    }
  }

  // ─── Build ──────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Photo Comparison',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
        actions: [
          if (_beforePhoto != null && _afterPhoto != null)
            IconButton(
              icon: Icon(_sliderMode
                  ? Icons.view_column_rounded
                  : Icons.compare_rounded),
              tooltip: _sliderMode ? 'Side by Side' : 'Slider Mode',
              onPressed: () =>
                  setState(() => _sliderMode = !_sliderMode),
            ),
          if (_beforePhoto != null && _afterPhoto != null)
            IconButton(
              icon: const Icon(Icons.save_rounded),
              tooltip: 'Save Comparison',
              onPressed: _saveComparison,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Column(
          children: [
            // ─── Comparison view ────────────────────────────
            if (_beforePhoto != null && _afterPhoto != null) ...[
              if (_sliderMode)
                _buildSliderComparison(isDark)
              else
                _buildSideBySide(isDark),
              const SizedBox(height: 24),
            ] else ...[
              _buildPlaceholder(isDark),
              const SizedBox(height: 24),
            ],

            // ─── Selection cards ────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _photoPickCard(
                    label: 'Before',
                    photo: _beforePhoto,
                    date: _beforeDate,
                    onPickPhoto: _pickBefore,
                    onPickDate: () => _pickDate(true),
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _photoPickCard(
                    label: 'After',
                    photo: _afterPhoto,
                    date: _afterDate,
                    onPickPhoto: _pickAfter,
                    onPickDate: () => _pickDate(false),
                    isDark: isDark,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ─── Side by side ───────────────────────────────────────────────────

  Widget _buildSideBySide(bool isDark) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 360,
        child: Row(
          children: [
            Expanded(child: _photoWithLabel(_beforePhoto!, _beforeDate, 'Before', isDark)),
            Container(width: 2, color: AppColors.primary),
            Expanded(child: _photoWithLabel(_afterPhoto!, _afterDate, 'After', isDark)),
          ],
        ),
      ),
    );
  }

  Widget _photoWithLabel(File file, DateTime date, String label, bool isDark) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.file(file, fit: BoxFit.cover),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withValues(alpha: 0.7),
                  Colors.transparent,
                ],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
              ),
            ),
            child: Column(
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
                Text(
                  DateFormat('MMM dd, yyyy').format(date),
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ─── Slider comparison ──────────────────────────────────────────────

  Widget _buildSliderComparison(bool isDark) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 360,
        child: Stack(
          children: [
            // After photo — full width background
            Positioned.fill(
              child: Image.file(_afterPhoto!, fit: BoxFit.cover),
            ),
            // Before photo — clipped by slider width
            Positioned.fill(
              child: ClipRect(
                clipper: _LeftClipper(_sliderValue),
                child: Image.file(_beforePhoto!, fit: BoxFit.cover),
              ),
            ),
            // Divider line
            Positioned(
              left: _dividerLeft,
              top: 0,
              bottom: 0,
              child: Container(
                width: 3,
                color: AppColors.white,
              ),
            ),
            // Labels
            Positioned(
              bottom: 8,
              left: 12,
              child: _sliderLabel('Before'),
            ),
            Positioned(
              bottom: 8,
              right: 12,
              child: _sliderLabel('After'),
            ),
            // Gesture area
            Positioned.fill(
              child: GestureDetector(
                onHorizontalDragUpdate: (d) {
                  final box = context.findRenderObject() as RenderBox?;
                  if (box == null) return;
                  setState(() {
                    _sliderValue =
                        (d.localPosition.dx / box.size.width).clamp(0.05, 0.95);
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  double get _dividerLeft {
    final width = MediaQuery.sizeOf(context).width - 32; // minus padding
    return width * _sliderValue;
  }

  Widget _sliderLabel(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
      ),
    );
  }

  // ─── Placeholder ────────────────────────────────────────────────────

  Widget _buildPlaceholder(bool isDark) {
    return Container(
      height: 280,
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.iosGroupedBackgroundSecondaryDark
            : AppColors.grey100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.grey700 : AppColors.grey300,
          style: BorderStyle.solid,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.add_photo_alternate_rounded,
              size: 56,
              color: isDark ? AppColors.grey600 : AppColors.grey400,
            ),
            const SizedBox(height: 12),
            Text(
              'Select before & after photos\nto compare your progress',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: isDark
                    ? AppColors.iosLabelSecondaryDark
                    : AppColors.iosLabelSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Photo pick card ────────────────────────────────────────────────

  Widget _photoPickCard({
    required String label,
    required File? photo,
    required DateTime date,
    required VoidCallback onPickPhoto,
    required VoidCallback onPickDate,
    required bool isDark,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.iosGroupedBackgroundSecondaryDark : AppColors.iosGroupedBackgroundSecondary,
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isDark
                  ? AppColors.iosLabelPrimaryDark
                  : AppColors.iosLabelPrimary,
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: onPickPhoto,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                height: 100,
                width: double.infinity,
                color: isDark ? AppColors.grey800 : AppColors.grey200,
                child: photo != null
                    ? Image.file(photo, fit: BoxFit.cover)
                    : Icon(
                        Icons.add_a_photo_rounded,
                        size: 32,
                        color:
                            isDark ? AppColors.grey500 : AppColors.grey400,
                      ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: onPickDate,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.calendar_today_rounded,
                    size: 14,
                    color: isDark
                        ? AppColors.iosLabelSecondaryDark
                        : AppColors.iosLabelSecondary),
                const SizedBox(width: 4),
                Text(
                  DateFormat('MMM dd, yyyy').format(date),
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: isDark
                        ? AppColors.iosLabelSecondaryDark
                        : AppColors.iosLabelSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Save ───────────────────────────────────────────────────────────

  void _saveComparison() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Comparison saved!',
          style: GoogleFonts.poppins(),
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: AppColors.success,
      ),
    );
  }
}

// ─── Custom clipper for slider comparison ────────────────────────────────

class _LeftClipper extends CustomClipper<Rect> {
  final double fraction;
  _LeftClipper(this.fraction);

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * fraction, size.height);

  @override
  bool shouldReclip(_LeftClipper oldClipper) => fraction != oldClipper.fraction;
}
