import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/post_screen.dart';
import 'screens/create_post_screen.dart';
import 'screens/main_navigation_screen.dart';
import 'screens/friends_screen.dart';
import 'screens/profile_screen.dart';

void main() {
  runApp(const LeagueSocialApp());
}

/*
 * Sköter navigationen genom hela appen
 * 
 * De huvudsakliga skärmarna ligger i en Shellroute och delar därför
 * samma navigationsmeny. (main_navigation_screen.dart)
 */

final GoRouter router = GoRouter(
  initialLocation: '/login',

  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),

    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),

    ShellRoute(
      builder: (context, state, child) {
        return MainNavigationScreen(
          child: child,
        );
      },

      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) => const HomeScreen(),
        ),

        GoRoute(
          path: '/friends',
          builder: (context, state) => const FriendsScreen(),
        ),

        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) {
        return const ProfileScreen();
      },
    ),
    GoRoute(
      path: '/post',
      builder: (context, state) {
        return PostScreen(
          post: state.extra,
        );
      },
    ),
  GoRoute(
    path:'/profile/:userId',
    builder:(context,state){

      final userId =
      int.parse(
          state.pathParameters["userId"]!
      );

      return ProfileScreen(
        userId:userId,
      );

    },
  ),
    GoRoute(
      path: '/create-post',
      builder: (context, state) {
        return const CreatePostScreen();
      },
    ),
  ],
);

class LeagueSocialApp extends StatelessWidget {
  const LeagueSocialApp({super.key});

  /*
   * Appens huvudsakliga MaterialApp.
   * 
   * Konfigurerar routing samt applikationens light och dark mode.
   * Vilket tema som används bestäms automatiskt mha enhetens systeminställningar
   */
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'League Social',
      debugShowCheckedModeBanner: false,
      routerConfig: router,

      // Light mode
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),

      // Dark mode
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),

      // Follow device/system setting
      themeMode: ThemeMode.system,
    );
  }
}