import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fitpro/core/constants/app_constants.dart';
import 'package:fitpro/core/constants/color_constants.dart';

/// Daily motivational quote – flat iOS style (parent provides card container).
class DailyQuote extends StatefulWidget {
  const DailyQuote({super.key});

  @override
  State<DailyQuote> createState() => _DailyQuoteState();
}

class _DailyQuoteState extends State<DailyQuote> {
  late String _quote;
  final _random = Random();

  @override
  void initState() {
    super.initState();
    _quote = _randomQuote();
  }

  String _randomQuote() {
    final quotes = AppConstants.motivationalQuotes;
    return quotes[_random.nextInt(quotes.length)];
  }

  void _refresh() {
    setState(() => _quote = _randomQuote());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(CupertinoIcons.quote_bubble,
                color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Text(
              'Daily Motivation',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.iosLabelPrimaryDark
                    : AppColors.iosLabelPrimary,
              ),
            ),
            const Spacer(),
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: _refresh,
              child: Icon(
                CupertinoIcons.refresh,
                color: AppColors.primary,
                size: 18,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '"$_quote"',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontStyle: FontStyle.italic,
            color: isDark
                ? AppColors.iosLabelSecondaryDark
                : AppColors.iosLabelSecondary,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
