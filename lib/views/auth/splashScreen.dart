import 'dart:async';
import 'package:flutter/material.dart';

import '../../core/constants/appColors.dart';
import '../../widgets/common/appLogo.dart';
import 'onboardingScreen.dart';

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
    _timer = Timer(const Duration(seconds: 2), () {
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const OnboardingScreen()));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _blob() => Container(
        width: 260,
        height: 260,
        decoration: const BoxDecoration(
            color: AppColors.accent, shape: BoxShape.circle),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Stack(
          children: [
            Positioned(top: -110, left: -90, child: _blob()),
            Positioned(bottom: -130, right: -80, child: _blob()),
            const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppLogo(),
                  SizedBox(height: 20),
                  Text('Social\nCheck',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 44,
                          height: 1.05,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primaryDark)),
                  SizedBox(height: 24),
                  Text('All Your Social Media\nin One Place',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16)),
                  SizedBox(height: 12),
                  Icon(Icons.favorite_border, color: AppColors.primary),
                ],
              ),
            ),
          ],
        ),
      );
}