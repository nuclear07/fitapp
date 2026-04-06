import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitpro/core/widgets/custom_button.dart';

/// Helper to wrap a widget in ProviderScope + MaterialApp for testing.
Widget buildTestWidget(Widget child) {
  return ProviderScope(
    child: MaterialApp(
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  group('FitProButton', () {
    // ─── Primary variant rendering ─────────────────────────────────────
    group('renders correctly', () {
      testWidgets('displays the label text', (tester) async {
        await tester.pumpWidget(
          buildTestWidget(
            FitProButton.primary(
              label: 'Start Workout',
              onPressed: () {},
            ),
          ),
        );

        expect(find.text('Start Workout'), findsOneWidget);
      });

      testWidgets('displays an icon when provided', (tester) async {
        await tester.pumpWidget(
          buildTestWidget(
            FitProButton.primary(
              label: 'Add Exercise',
              icon: Icons.add,
              onPressed: () {},
            ),
          ),
        );

        expect(find.byIcon(Icons.add), findsOneWidget);
        expect(find.text('Add Exercise'), findsOneWidget);
      });

      testWidgets('renders outlined variant', (tester) async {
        await tester.pumpWidget(
          buildTestWidget(
            FitProButton.outlined(
              label: 'Cancel',
              onPressed: () {},
            ),
          ),
        );

        expect(find.text('Cancel'), findsOneWidget);
      });

      testWidgets('renders text variant', (tester) async {
        await tester.pumpWidget(
          buildTestWidget(
            FitProButton.text(
              label: 'Skip',
              onPressed: () {},
            ),
          ),
        );

        expect(find.text('Skip'), findsOneWidget);
      });
    });

    // ─── Loading state ─────────────────────────────────────────────────
    group('loading state', () {
      testWidgets('shows CircularProgressIndicator when isLoading is true',
          (tester) async {
        await tester.pumpWidget(
          buildTestWidget(
            const FitProButton.primary(
              label: 'Save',
              isLoading: true,
            ),
          ),
        );

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        // Label should be hidden while loading
        expect(find.text('Save'), findsNothing);
      });

      testWidgets('does not show CircularProgressIndicator when not loading',
          (tester) async {
        await tester.pumpWidget(
          buildTestWidget(
            FitProButton.primary(
              label: 'Save',
              onPressed: () {},
            ),
          ),
        );

        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.text('Save'), findsOneWidget);
      });
    });

    // ─── onTap callback ────────────────────────────────────────────────
    group('onTap callback', () {
      testWidgets('fires onPressed when tapped', (tester) async {
        var tapped = false;

        await tester.pumpWidget(
          buildTestWidget(
            FitProButton.primary(
              label: 'Tap Me',
              onPressed: () => tapped = true,
            ),
          ),
        );

        await tester.tap(find.text('Tap Me'));
        await tester.pumpAndSettle();

        expect(tapped, isTrue);
      });

      testWidgets('does not fire onPressed when isLoading', (tester) async {
        var tapped = false;

        await tester.pumpWidget(
          buildTestWidget(
            FitProButton.primary(
              label: 'Loading',
              isLoading: true,
              onPressed: () => tapped = true,
            ),
          ),
        );

        // Try tapping the button area (since label is hidden, tap by type)
        await tester.tap(find.byType(FitProButton));
        await tester.pumpAndSettle();

        expect(tapped, isFalse);
      });
    });

    // ─── Disabled state ────────────────────────────────────────────────
    group('disabled state', () {
      testWidgets('does not fire onPressed when isDisabled is true',
          (tester) async {
        var tapped = false;

        await tester.pumpWidget(
          buildTestWidget(
            FitProButton.primary(
              label: 'Disabled',
              isDisabled: true,
              onPressed: () => tapped = true,
            ),
          ),
        );

        await tester.tap(find.text('Disabled'));
        await tester.pumpAndSettle();

        expect(tapped, isFalse);
      });

      testWidgets('does not fire onPressed when onPressed is null',
          (tester) async {
        await tester.pumpWidget(
          buildTestWidget(
            const FitProButton.primary(
              label: 'No Handler',
            ),
          ),
        );

        // Should still render without errors
        expect(find.text('No Handler'), findsOneWidget);

        // Tapping should not throw
        await tester.tap(find.text('No Handler'));
        await tester.pumpAndSettle();
      });

      testWidgets('renders the label even when disabled', (tester) async {
        await tester.pumpWidget(
          buildTestWidget(
            FitProButton.primary(
              label: 'Submit',
              isDisabled: true,
              onPressed: () {},
            ),
          ),
        );

        expect(find.text('Submit'), findsOneWidget);
      });
    });
  });
}
