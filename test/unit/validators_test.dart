import 'package:flutter_test/flutter_test.dart';
import 'package:fitpro/core/utils/validators.dart';

void main() {
  group('Validators', () {
    // ─── Required ──────────────────────────────────────────────────────
    group('required', () {
      test('returns error when value is null', () {
        expect(Validators.required(null), 'This field is required');
      });

      test('returns error when value is empty string', () {
        expect(Validators.required(''), 'This field is required');
      });

      test('returns error when value is only whitespace', () {
        expect(Validators.required('   '), 'This field is required');
      });

      test('returns null when value is provided', () {
        expect(Validators.required('hello'), isNull);
      });

      test('uses custom field name in error message', () {
        expect(Validators.required(null, 'Username'), 'Username is required');
      });
    });

    // ─── Email ─────────────────────────────────────────────────────────
    group('email', () {
      test('returns error when email is null', () {
        expect(Validators.email(null), 'Email is required');
      });

      test('returns error when email is empty', () {
        expect(Validators.email(''), 'Email is required');
      });

      test('returns error for invalid email without @', () {
        expect(Validators.email('notanemail'), 'Enter a valid email address');
      });

      test('returns error for email without domain', () {
        expect(Validators.email('test@'), 'Enter a valid email address');
      });

      test('returns error for email with invalid TLD', () {
        expect(Validators.email('test@example.x'), 'Enter a valid email address');
      });

      test('returns null for valid email', () {
        expect(Validators.email('user@example.com'), isNull);
      });

      test('returns null for valid email with subdomain', () {
        expect(Validators.email('user@mail.example.com'), isNull);
      });

      test('returns null for email with dots and hyphens', () {
        expect(Validators.email('first.last@my-company.org'), isNull);
      });
    });

    // ─── Password ──────────────────────────────────────────────────────
    group('password', () {
      test('returns error when password is null', () {
        expect(Validators.password(null), 'Password is required');
      });

      test('returns error when password is empty', () {
        expect(Validators.password(''), 'Password is required');
      });

      test('returns error when password is too short', () {
        expect(Validators.password('Ab1'), 'Password must be at least 8 characters');
      });

      test('returns error when password has no uppercase letter', () {
        expect(Validators.password('abcdefg1'), 'Must contain an uppercase letter');
      });

      test('returns error when password has no number', () {
        expect(Validators.password('Abcdefgh'), 'Must contain a number');
      });

      test('returns null for valid password', () {
        expect(Validators.password('Abcdefg1'), isNull);
      });

      test('returns null for strong password', () {
        expect(Validators.password('MyStr0ngP@ss'), isNull);
      });
    });

    // ─── Confirm Password ──────────────────────────────────────────────
    group('confirmPassword', () {
      test('returns error if confirm password is null', () {
        expect(Validators.confirmPassword(null, 'Abcdefg1'), 'Password is required');
      });

      test('returns error if confirm password is too short', () {
        expect(
          Validators.confirmPassword('Ab1', 'Abcdefg1'),
          'Password must be at least 8 characters',
        );
      });

      test('returns error if passwords do not match', () {
        expect(
          Validators.confirmPassword('Abcdefg2', 'Abcdefg1'),
          'Passwords do not match',
        );
      });

      test('returns null when passwords match and are valid', () {
        expect(Validators.confirmPassword('Abcdefg1', 'Abcdefg1'), isNull);
      });
    });

    // ─── Name ──────────────────────────────────────────────────────────
    group('name', () {
      test('returns error when name is null', () {
        expect(Validators.name(null), 'Name is required');
      });

      test('returns error when name is empty', () {
        expect(Validators.name(''), 'Name is required');
      });

      test('returns error when name is too short', () {
        expect(Validators.name('A'), 'Name must be at least 2 characters');
      });

      test('returns null for valid name', () {
        expect(Validators.name('Ved'), isNull);
      });

      test('returns null for two-character name', () {
        expect(Validators.name('AJ'), isNull);
      });
    });

    // ─── Age ───────────────────────────────────────────────────────────
    group('age', () {
      test('returns error when age is null', () {
        expect(Validators.age(null), 'Age is required');
      });

      test('returns error when age is empty', () {
        expect(Validators.age(''), 'Age is required');
      });

      test('returns error for non-numeric age', () {
        expect(Validators.age('abc'), 'Enter a valid age (13-120)');
      });

      test('returns error when age is below 13', () {
        expect(Validators.age('10'), 'Enter a valid age (13-120)');
      });

      test('returns error when age is above 120', () {
        expect(Validators.age('121'), 'Enter a valid age (13-120)');
      });

      test('returns null for valid age 25', () {
        expect(Validators.age('25'), isNull);
      });

      test('returns null for boundary age 13', () {
        expect(Validators.age('13'), isNull);
      });

      test('returns null for boundary age 120', () {
        expect(Validators.age('120'), isNull);
      });
    });

    // ─── Weight ────────────────────────────────────────────────────────
    group('weight', () {
      test('returns error when weight is null', () {
        expect(Validators.weight(null), 'Weight is required');
      });

      test('returns error when weight is empty', () {
        expect(Validators.weight(''), 'Weight is required');
      });

      test('returns error for non-numeric weight', () {
        expect(Validators.weight('heavy'), 'Enter a valid weight (20-500 kg)');
      });

      test('returns error when weight is below 20', () {
        expect(Validators.weight('10'), 'Enter a valid weight (20-500 kg)');
      });

      test('returns error when weight is above 500', () {
        expect(Validators.weight('501'), 'Enter a valid weight (20-500 kg)');
      });

      test('returns null for valid weight', () {
        expect(Validators.weight('70'), isNull);
      });

      test('returns null for boundary weight 20', () {
        expect(Validators.weight('20'), isNull);
      });

      test('returns null for boundary weight 500', () {
        expect(Validators.weight('500'), isNull);
      });
    });

    // ─── Height ────────────────────────────────────────────────────────
    group('height', () {
      test('returns error when height is null', () {
        expect(Validators.height(null), 'Height is required');
      });

      test('returns error when height is empty', () {
        expect(Validators.height(''), 'Height is required');
      });

      test('returns error for non-numeric height', () {
        expect(Validators.height('tall'), 'Enter a valid height (50-300 cm)');
      });

      test('returns error when height is below 50', () {
        expect(Validators.height('30'), 'Enter a valid height (50-300 cm)');
      });

      test('returns error when height is above 300', () {
        expect(Validators.height('301'), 'Enter a valid height (50-300 cm)');
      });

      test('returns null for valid height', () {
        expect(Validators.height('175'), isNull);
      });

      test('returns null for boundary height 50', () {
        expect(Validators.height('50'), isNull);
      });

      test('returns null for boundary height 300', () {
        expect(Validators.height('300'), isNull);
      });
    });

    // ─── Calories ──────────────────────────────────────────────────────
    group('calories', () {
      test('returns error when calories is null', () {
        expect(Validators.calories(null), 'Calories are required');
      });

      test('returns error when calories is empty', () {
        expect(Validators.calories(''), 'Calories are required');
      });

      test('returns error for non-numeric calories', () {
        expect(Validators.calories('lots'), 'Enter a valid calorie value');
      });

      test('returns error for negative calories', () {
        expect(Validators.calories('-5'), 'Enter a valid calorie value');
      });

      test('returns error for calories above 10000', () {
        expect(Validators.calories('10001'), 'Enter a valid calorie value');
      });

      test('returns null for valid calorie value', () {
        expect(Validators.calories('500'), isNull);
      });

      test('returns null for zero calories', () {
        expect(Validators.calories('0'), isNull);
      });

      test('returns null for boundary value 10000', () {
        expect(Validators.calories('10000'), isNull);
      });
    });
  });
}
