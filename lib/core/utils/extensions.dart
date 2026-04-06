import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Extension on BuildContext for easy access to theme and screen size.
extension ContextExtension on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  Size get screenSize => MediaQuery.sizeOf(this);
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;
  EdgeInsets get padding => MediaQuery.paddingOf(this);
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
  bool get isTablet => screenWidth >= 600;
}

/// Extension on String for common operations.
extension StringExtension on String {
  String get capitalize => isEmpty ? '' : '${this[0].toUpperCase()}${substring(1)}';
  String get capitalizeWords => split(' ').map((w) => w.capitalize).join(' ');
  bool get isValidEmail => RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(this);
  bool get isValidPassword => length >= 8;
}

/// Extension on DateTime for formatting.
extension DateTimeExtension on DateTime {
  String get formatted => DateFormat('MMM dd, yyyy').format(this);
  String get formattedTime => DateFormat('hh:mm a').format(this);
  String get formattedFull => DateFormat('EEEE, MMM dd, yyyy').format(this);
  String get dayName => DateFormat('EEEE').format(this);
  String get shortDate => DateFormat('dd/MM').format(this);
  
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year && month == yesterday.month && day == yesterday.day;
  }

  String get timeAgo {
    final diff = DateTime.now().difference(this);
    if (diff.inDays > 365) return '${(diff.inDays / 365).floor()}y ago';
    if (diff.inDays > 30) return '${(diff.inDays / 30).floor()}mo ago';
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }
}

/// Extension on num for fitness calculations.
extension NumExtension on num {
  /// Convert minutes to "Xh Ym" format.
  String get toTimeString {
    if (this < 60) return '${toInt()}min';
    final hours = (this / 60).floor();
    final mins = (this % 60).toInt();
    return mins > 0 ? '${hours}h ${mins}m' : '${hours}h';
  }

  /// Format calories.
  String get toCalorieString => '${toInt()} kcal';

  /// Format with comma separator.
  String get formatted => NumberFormat('#,###').format(this);
}
