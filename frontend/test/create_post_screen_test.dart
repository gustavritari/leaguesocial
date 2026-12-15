import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:gusri635_proj/screens/create_post_screen.dart';

void main() {
  testWidgets(
    'Create post screen shows error for empty post',
    (WidgetTester tester) async {
      final router = GoRouter(
        initialLocation: '/create-post',
        routes: [
          GoRoute(
            path: '/create-post',
            builder: (context, state) =>
                const CreatePostScreen(),
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );

      expect(
        find.text('Create post'),
        findsWidgets,
      );

      expect(
        find.text(
          "What's happening on the Rift?",
        ),
        findsOneWidget,
      );

      expect(
        find.text('Post'),
        findsOneWidget,
      );

      await tester.tap(
        find.widgetWithText(
          FilledButton,
          'Post',
        ),
      );

      await tester.pump();

      expect(
        find.text('Post cannot be empty'),
        findsOneWidget,
      );
    },
  );
}