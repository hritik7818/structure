import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stucture/app/theme/app_theme.dart';
import 'package:stucture/core/failure.dart';
import 'package:stucture/shared/widgets/app_button.dart';
import 'package:stucture/shared/widgets/app_empty_view.dart';
import 'package:stucture/shared/widgets/app_error_view.dart';
import 'package:stucture/shared/widgets/app_loader.dart';
import 'package:stucture/shared/widgets/app_text.dart';
import 'package:stucture/shared/widgets/app_text_field.dart';
import 'package:stucture/shared/widgets/async_value_widget.dart';

Widget _wrap(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(body: child),
);

void main() {
  group('AppText', () {
    testWidgets('renders semantic variants and applies color override', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const Column(
            children: [
              AppText.heading('Heading'),
              AppText.title('Title'),
              AppText.body('Body', color: Colors.red),
              AppText.caption('Caption'),
              AppText.label('Label'),
            ],
          ),
        ),
      );

      expect(find.text('Heading'), findsOneWidget);
      expect(find.text('Title'), findsOneWidget);
      expect(find.text('Caption'), findsOneWidget);
      expect(find.text('Label'), findsOneWidget);

      final bodyWidget = tester.widget<Text>(find.text('Body'));
      expect(bodyWidget.style?.color, Colors.red);
    });
  });

  group('AppTextField', () {
    testWidgets('email and phone variants validate by default', (tester) async {
      final formKey = GlobalKey<FormState>();

      await tester.pumpWidget(
        _wrap(
          Form(
            key: formKey,
            child: const Column(
              children: [
                AppTextField.email(),
                AppTextField.phone(),
              ],
            ),
          ),
        ),
      );

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Phone number is required'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'user@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Phone Number'),
        '+919876543210',
      );

      expect(formKey.currentState!.validate(), isTrue);
    });

    testWidgets('password variant toggles obscureText', (tester) async {
      await tester.pumpWidget(_wrap(const AppTextField.password()));

      expect(
        tester.widget<EditableText>(find.byType(EditableText)).obscureText,
        isTrue,
      );

      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pump();

      expect(
        tester.widget<EditableText>(find.byType(EditableText)).obscureText,
        isFalse,
      );
    });
  });

  group('AppButton', () {
    testWidgets('supports primary, secondary, outline, icon, and loading', (
      tester,
    ) async {
      var taps = 0;

      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              AppButton.primary(
                'Primary',
                icon: Icons.shopping_cart_outlined,
                onPressed: () => taps++,
              ),
              AppButton.secondary('Secondary', onPressed: () => taps++),
              AppButton.outline('Outline', onPressed: () => taps++),
              AppButton.primary(
                'Loading',
                isLoading: true,
                onPressed: () => taps++,
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Primary'));
      await tester.tap(find.text('Secondary'));
      await tester.tap(find.text('Outline'));
      await tester.pump();

      expect(taps, 3);
      expect(find.byIcon(Icons.shopping_cart_outlined), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });

  group('Async and state views', () {
    testWidgets('AsyncValueWidget renders loading, error with retry, and data', (
      tester,
    ) async {
      var retried = false;

      await tester.pumpWidget(
        _wrap(
          AsyncValueWidget<String>(
            value: const AsyncLoading(),
            data: Text.new,
          ),
        ),
      );
      expect(find.byType(AppLoader), findsOneWidget);

      await tester.pumpWidget(
        _wrap(
          AsyncValueWidget<String>(
            value: AsyncError(const NetworkFailure(), StackTrace.current),
            onRetry: () => retried = true,
            data: Text.new,
          ),
        ),
      );
      expect(find.byType(AppErrorView), findsOneWidget);
      expect(find.text('Unable to connect to the network'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      expect(retried, isTrue);

      await tester.pumpWidget(
        _wrap(
          const AsyncValueWidget<String>(
            value: AsyncData('Loaded'),
            data: AppText.body,
          ),
        ),
      );
      expect(find.text('Loaded'), findsOneWidget);
    });

    testWidgets('AppEmptyView renders title, subtitle, and action', (
      tester,
    ) async {
      var tapped = false;

      await tester.pumpWidget(
        _wrap(
          AppEmptyView(
            title: 'No items',
            subtitle: 'Try adding something',
            actionLabel: 'Add',
            onAction: () => tapped = true,
          ),
        ),
      );

      expect(find.text('No items'), findsOneWidget);
      expect(find.text('Try adding something'), findsOneWidget);
      await tester.tap(find.text('Add'));
      expect(tapped, isTrue);
    });
  });
}
