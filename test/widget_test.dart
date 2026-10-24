import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storefront/core/error/app_exception.dart';
import 'package:storefront/core/widgets/error_view.dart';

/// Widget test for a shared UI piece. (This file also replaces the default
/// counter test that `flutter create` would otherwise generate.)
void main() {
  testWidgets('ErrorView shows the safe message and calls retry', (tester) async {
    var retried = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorView(error: const NetworkException(), onRetry: () => retried++),
        ),
      ),
    );

    expect(find.text(const NetworkException().message), findsOneWidget);

    await tester.tap(find.text('Try again'));
    expect(retried, 1);
  });

  testWidgets('ErrorView never leaks raw errors to the screen', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ErrorView(error: StateError('db password is hunter2'))),
      ),
    );

    expect(find.textContaining('hunter2'), findsNothing);
    expect(find.text('Something went wrong. Please try again.'), findsOneWidget);
  });
}
