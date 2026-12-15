import 'package:flutter/material.dart';

import '../../core/constants/appColors.dart';
import '../../core/constants/platformData.dart';
import '../../widgets/common/platformIcon.dart';
import '../user/homeScreen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  void _next(BuildContext context) => Navigator.pushReplacement(
      context, MaterialPageRoute(builder: (_) => const HomeScreen()));

  @override
  Widget build(BuildContext context) {
    const spots = [
      Alignment(-0.6, -0.6),
      Alignment(0.3, -0.8),
      Alignment(0.9, -0.1),
      Alignment(-0.85, 0.45),
      Alignment(0, 0.2),
      Alignment(0.65, 0.75),
    ];
    const title = TextStyle(fontSize: 26, fontWeight: FontWeight.w800);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                    onPressed: () => _next(context), child: const Text('Skip')),
              ),
              const Text('Follow. Subscribe.', style: title),
              Text('Stay Connected!',
                  style: title.copyWith(color: AppColors.primary)),
              const SizedBox(height: 12),
              const Text('Get all our social media pages\nat one place',
                  textAlign: TextAlign.center),
              Expanded(
                child: Stack(
                  children: [
                    for (var i = 0;
                        i < PlatformData.all.length && i < spots.length;
                        i++)
                      Align(
                        alignment: spots[i],
                        child: Transform.rotate(
                          angle: i.isEven ? -0.18 : 0.18,
                          child: PlatformLogo(PlatformData.all[i], size: 68),
                        ),
                      ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () => _next(context),
                child: const Text('Get Started  →'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}