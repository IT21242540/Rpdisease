// ignore_for_file: depend_on_referenced_packages

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:rpskindisease/constants/routes.dart';
import 'package:rpskindisease/utils/navigation_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    Future.delayed(Duration(seconds: 2), () async {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      bool hasSeenOnboarding = prefs.getBool('seenOnboarding') ?? false;
      User? user = FirebaseAuth.instance.currentUser;
      // moveToScreen(context, ScreenRoutes.toBottomNavbar);
      // code to be executed after 2 seconds
      if (!hasSeenOnboarding) {
        moveToScreen(context, ScreenRoutes.toOnboardingScreen);
        // Navigator.pushReplacementNamed(context, routes.ScreenRoutes.toOnboardingScreen);
      } else if (user == null) {
        moveToScreen(context, ScreenRoutes.toSigninScreen);
      } else {
        moveToScreen(context, ScreenRoutes.toBottomNavbar);
      }
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              scheme.primaryContainer.withOpacity(0.5),
              scheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Lottie.asset(
                  'assets/images/dog2.json',
                ),
                const SizedBox(height: 24),
                Text(
                  'Pet care companion',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Loading your experience…',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
