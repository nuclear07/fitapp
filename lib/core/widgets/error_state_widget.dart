import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/constants/radius_constants.dart';

/// A reusable error state widget shown when data loading fails.
///
/// Displays an error icon, title, message, and a retry button.
class ErrorStateWidget extends StatelessWidget {
  /// Error title (e.g. "Something went wrong").
  final String title;

  /// Error message explaining what happened.
  final String? message;

  /// Callback when the retry button is tapped.
  final VoidCallback? onRetry;

  /// Override icon (default is error icon).
  final IconData icon;

  /// Override icon size (default 64).
  final double iconSize;

  /// Whether this is a compact inline version.
  final bool isCompact;

  const ErrorStateWidget({
    super.key,
    this.title = 'Something went wrong',
    this.message,
    this.onRetry,
    this.icon = Icons.error_outline_rounded,
    this.iconSize = 64,
    this.isCompact = false,
  });

  /// Creates an error widget for network/connection issues.
  const ErrorStateWidget.network({
    super.key,
    this.onRetry,
    this.isCompact = false,
  })  : title = 'No Internet Connection',
        message = 'Please check your connection and try again.',
        icon = Icons.wifi_off_rounded,
        iconSize = 64;

  /// Creates an error widget for data loading failures.
  const ErrorStateWidget.loadFailed({
    super.key,
    this.message,
    this.onRetry,
    this.isCompact = false,
  })  : title = 'Failed to Load Data',
        icon = Icons.cloud_off_rounded,
        iconSize = 64;

  /// Creates a compact inline error banner.
  const ErrorStateWidget.compact({
    super.key,
    required this.title,
    this.message,
    this.onRetry,
  })  : icon = Icons.error_outline_rounded,
        iconSize = 24,
        isCompact = true;

  @override
  Widget build(BuildContext context) {
    if (isCompact) {
      return _buildCompact(context);
    }
    return _buildFull(context);
  }

  Widget _buildFull(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ─── Icon ──────────────────────────────────────────
            Container(
              width: iconSize + 32,
              height: iconSize + 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.error.withValues(alpha: 0.1),
              ),
              child: Icon(
                icon,
                size: iconSize,
                color: AppColors.error.withValues(alpha: 0.8),
              ),
            ),

            const SizedBox(height: 24),

            // ─── Title ─────────────────────────────────────────
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.iosLabelPrimaryDark
                    : AppColors.iosLabelPrimary,
              ),
            ),

            // ─── Message ───────────────────────────────────────
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: isDark
                      ? AppColors.iosLabelSecondaryDark
                      : AppColors.iosLabelSecondary,
                ),
              ),
            ],

            // ─── Retry button ──────────────────────────────────
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 20),
                label: Text(
                  'Try Again',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCompact(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: AppRadius.mdAll,
        border: Border.all(
          color: AppColors.error.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: iconSize,
            color: AppColors.error,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.iosLabelPrimaryDark
                        : AppColors.iosLabelPrimary,
                  ),
                ),
                if (message != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    message!,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.iosLabelSecondaryDark
                          : AppColors.iosLabelSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onRetry != null)
            IconButton(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              color: AppColors.primary,
              iconSize: 22,
              tooltip: 'Retry',
            ),
        ],
      ),
    );
  }
}

/// A widget that handles loading, error, and data states automatically.
/// 
/// Use this to wrap async data displays for consistent UX.
class AsyncStateWidget<T> extends StatelessWidget {
  /// The async value/state being displayed.
  final AsyncSnapshot<T>? snapshot;

  /// Whether data is currently loading.
  final bool isLoading;

  /// Error message if load failed.
  final String? errorMessage;

  /// The data to display when loaded.
  final T? data;

  /// Builder for the data state.
  final Widget Function(T data) builder;

  /// Custom loading widget (defaults to CircularProgressIndicator).
  final Widget? loadingWidget;

  /// Custom error widget builder.
  final Widget Function(String? error, VoidCallback? retry)? errorBuilder;

  /// Callback to retry loading.
  final VoidCallback? onRetry;

  /// Whether to show loading indicator inline.
  final bool inlineLoading;

  const AsyncStateWidget({
    super.key,
    this.snapshot,
    this.isLoading = false,
    this.errorMessage,
    this.data,
    required this.builder,
    this.loadingWidget,
    this.errorBuilder,
    this.onRetry,
    this.inlineLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    // Handle snapshot if provided
    if (snapshot != null) {
      if (snapshot!.connectionState == ConnectionState.waiting) {
        return _buildLoading();
      }
      if (snapshot!.hasError) {
        return _buildError(snapshot!.error.toString());
      }
      if (snapshot!.hasData && snapshot!.data != null) {
        return builder(snapshot!.data as T);
      }
      return _buildError('No data available');
    }

    // Handle manual state
    if (isLoading) {
      return _buildLoading();
    }
    if (errorMessage != null) {
      return _buildError(errorMessage);
    }
    if (data != null) {
      return builder(data as T);
    }
    return _buildError('No data available');
  }

  Widget _buildLoading() {
    if (loadingWidget != null) return loadingWidget!;
    
    if (inlineLoading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }

    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );
  }

  Widget _buildError(String? error) {
    if (errorBuilder != null) {
      return errorBuilder!(error, onRetry);
    }
    return ErrorStateWidget.loadFailed(
      message: error,
      onRetry: onRetry,
    );
  }
}
