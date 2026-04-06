import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitpro/core/constants/color_constants.dart';
import 'package:fitpro/core/utils/extensions.dart';
import 'package:fitpro/core/utils/validators.dart';
import 'package:fitpro/core/widgets/custom_button.dart';
import 'package:fitpro/core/widgets/custom_text_field.dart';
import 'package:fitpro/providers/auth_provider.dart';
import 'package:fitpro/routing/route_names.dart';

/// Forgot-password screen with email entry and reset-link request.
///
/// Shows a success / error message inline and allows navigation
/// back to the login screen.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _emailSent = false;

  // ── Lifecycle ───────────────────────────────────────────────────────────

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  // ── Actions ─────────────────────────────────────────────────────────────

  Future<void> _sendResetLink() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    ref.read(authProvider.notifier).clearError();
    await ref
        .read(authProvider.notifier)
        .forgotPassword(_emailController.text.trim());

    if (!mounted) return;
    final authState = ref.read(authProvider);

    if (authState.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authState.error!),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      setState(() => _emailSent = true);
    }
  }

  // ── Build ───────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Gradient Header ────────────────────────────────────────
            _buildHeader(context),

            // ── Body ───────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
              child: _emailSent ? _buildSuccessState() : _buildForm(isLoading),
            ),
          ],
        ),
      ),
    );
  }

  // ── Form ────────────────────────────────────────────────────────────────

  Widget _buildForm(bool isLoading) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Forgot Password?',
            style: context.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ).animate().fadeIn(duration: 400.ms),
          const SizedBox(height: 8),
          Text(
            'Enter your email below and we\'ll send you a link to reset your password.',
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.isDarkMode
                  ? AppColors.iosLabelSecondaryDark
                  : AppColors.iosLabelSecondary,
              height: 1.5,
            ),
          ).animate().fadeIn(delay: 100.ms, duration: 400.ms),
          const SizedBox(height: 32),

          FitProTextField(
            label: 'Email',
            hint: 'Enter your registered email',
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.email_outlined,
            textInputAction: TextInputAction.done,
            validator: Validators.email,
            onSubmitted: (_) => _sendResetLink(),
          ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
          const SizedBox(height: 28),

          FitProButton.primary(
            label: 'Send Reset Link',
            onPressed: isLoading ? null : _sendResetLink,
            isLoading: isLoading,
            icon: Icons.send_rounded,
          ).animate().fadeIn(delay: 300.ms, duration: 400.ms),
          const SizedBox(height: 24),

          _buildBackToLogin(),
        ],
      ),
    );
  }

  // ── Success State ───────────────────────────────────────────────────────

  Widget _buildSuccessState() {
    return Column(
      children: [
        const SizedBox(height: 16),
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: AppColors.success.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.mark_email_read_rounded,
            size: 52,
            color: AppColors.success,
          ),
        )
            .animate()
            .fadeIn(duration: 500.ms)
            .scale(
              begin: const Offset(0.5, 0.5),
              end: const Offset(1.0, 1.0),
              duration: 500.ms,
              curve: Curves.easeOut,
            ),
        const SizedBox(height: 28),
        Text(
          'Check Your Email',
          style: context.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
        const SizedBox(height: 12),
        Text(
          'We\'ve sent a password reset link to\n${_emailController.text.trim()}',
          textAlign: TextAlign.center,
          style: context.textTheme.bodyLarge?.copyWith(
            color: context.isDarkMode
                ? AppColors.iosLabelSecondaryDark
                : AppColors.iosLabelSecondary,
            height: 1.6,
          ),
        ).animate().fadeIn(delay: 350.ms, duration: 400.ms),
        const SizedBox(height: 12),
        Text(
          'Didn\'t receive the email? Check your spam folder or try again.',
          textAlign: TextAlign.center,
          style: context.textTheme.bodySmall?.copyWith(
            color: AppColors.grey500,
          ),
        ).animate().fadeIn(delay: 500.ms, duration: 400.ms),
        const SizedBox(height: 32),
        FitProButton.outlined(
          label: 'Resend Link',
          onPressed: () {
            setState(() => _emailSent = false);
          },
          icon: Icons.refresh_rounded,
        ).animate().fadeIn(delay: 600.ms, duration: 400.ms),
        const SizedBox(height: 16),
        _buildBackToLogin(),
      ],
    );
  }

  // ── Back to Login ───────────────────────────────────────────────────────

  Widget _buildBackToLogin() {
    return Center(
      child: TextButton.icon(
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.goNamed(RouteNames.login);
          }
        },
        icon: const Icon(
          Icons.arrow_back_rounded,
          size: 18,
          color: AppColors.primary,
        ),
        label: Text(
          'Back to Login',
          style: context.textTheme.bodyMedium?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // ── Gradient Header ─────────────────────────────────────────────────────

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      height: context.screenHeight * 0.28,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.accent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Back button
            Align(
              alignment: Alignment.topLeft,
              child: IconButton(
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.goNamed(RouteNames.login);
                  }
                },
                icon: const Icon(
                  Icons.arrow_back_ios_rounded,
                  color: AppColors.white,
                ),
              ),
            ),
            const Spacer(),
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.white.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.lock_reset_rounded,
                size: 44,
                color: AppColors.white,
              ),
            )
                .animate()
                .fadeIn(duration: 600.ms)
                .scale(
                  begin: const Offset(0.5, 0.5),
                  end: const Offset(1.0, 1.0),
                  duration: 600.ms,
                ),
            const SizedBox(height: 16),
            Text(
              'Reset Password',
              style: context.textTheme.titleLarge?.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ).animate().fadeIn(delay: 300.ms, duration: 500.ms),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
