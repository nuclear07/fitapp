/// Form validation utilities used across the app.
class Validators {
  Validators._();

  static String? required(String? value, [String fieldName = 'This field']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regex.hasMatch(value.trim())) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 8) return 'Password must be at least 8 characters';
    if (!value.contains(RegExp(r'[A-Z]'))) return 'Must contain an uppercase letter';
    if (!value.contains(RegExp(r'[0-9]'))) return 'Must contain a number';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    final error = Validators.password(value);
    if (error != null) return error;
    if (value != password) return 'Passwords do not match';
    return null;
  }

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) return 'Name is required';
    if (value.trim().length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  static String? age(String? value) {
    if (value == null || value.trim().isEmpty) return 'Age is required';
    final age = int.tryParse(value);
    if (age == null || age < 13 || age > 120) {
      return 'Enter a valid age (13-120)';
    }
    return null;
  }

  static String? weight(String? value) {
    if (value == null || value.trim().isEmpty) return 'Weight is required';
    final weight = double.tryParse(value);
    if (weight == null || weight < 20 || weight > 500) {
      return 'Enter a valid weight (20-500 kg)';
    }
    return null;
  }

  static String? height(String? value) {
    if (value == null || value.trim().isEmpty) return 'Height is required';
    final height = double.tryParse(value);
    if (height == null || height < 50 || height > 300) {
      return 'Enter a valid height (50-300 cm)';
    }
    return null;
  }

  static String? calories(String? value) {
    if (value == null || value.trim().isEmpty) return 'Calories are required';
    final cal = double.tryParse(value);
    if (cal == null || cal < 0 || cal > 10000) {
      return 'Enter a valid calorie value';
    }
    return null;
  }
}
