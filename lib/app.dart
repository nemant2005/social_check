import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/homeController.dart';
import 'core/theme/appTheme.dart';
import 'services/firestoreService.dart';
import 'views/auth/splashScreen.dart';

class SocialCheckApp extends StatelessWidget {
  const SocialCheckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => FirestoreService()),
        ChangeNotifierProvider(
          create: (ctx) => HomeController(ctx.read<FirestoreService>()),
        ),
      ],
      child: MaterialApp(
        title: 'Social Check',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        // TODO: swap for SplashScreen / router once auth is built
        home: const SplashScreen(),
      ),
    );
  }
}