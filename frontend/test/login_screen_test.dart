import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:gusri635_proj/screens/login_screen.dart';

void main() {
  testWidgets(
    'Login screen shows username, password and login button',
    (WidgetTester tester) async {
      final router = GoRouter(
        initialLocation: '/login',
        routes: [
          GoRoute(
            path: '/login',
            builder: (context, state) =>
                const LoginScreen(),
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );

      expect(
        find.text('League Social'),
        findsOneWidget,
      );

      expect(
        find.widgetWithText(
          TextField,
          'Nickname',
        ),
        findsOneWidget,
      );

      expect(
        find.widgetWithText(
          TextField,
          'Password',
        ),
        findsOneWidget,
      );

      expect(
        find.text('Login'),
        findsOneWidget,
      );

      expect(
        find.text('Create account'),
        findsOneWidget,
      );
    },
  );
}