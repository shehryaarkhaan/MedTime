import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) context.go(AppRoutes.home);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(-0.5, -1),
            end: Alignment(0.5, 1),
            colors: [AppColors.heroStart, AppColors.splashEnd],
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 94,
                    height: 94,
                    decoration: BoxDecoration(
                      color: AppColors.white13,
                      borderRadius: BorderRadius.circular(29),
                    ),
                    child: const Icon(AppIcons.pill, size: 48, color: Colors.white),
                  ),
                  const SizedBox(height: 22),
                                    const Text.rich(
                    TextSpan(
                      text: 'Med',
                      children: [
                        TextSpan(
                          text: 'Time',
                          style: TextStyle(color: AppColors.splashAccent),
                        ),
                      ],
                    ),
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.8,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Your health, right on time.',
                    style: TextStyle(fontSize: 15, color: AppColors.onHeroMuted),
                  ),
                ],
              ),
            ),
            const Positioned(
              left: 0,
              right: 0,
              bottom: 55,
              child: Text(
                '•••',
                textAlign: TextAlign.center,
                style: TextStyle(letterSpacing: 8, color: AppColors.white60),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
