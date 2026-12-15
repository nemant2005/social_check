import 'package:flutter/material.dart';
import '../../core/constants/appColors.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 130});

  final double size;

  @override
  Widget build(BuildContext context) => Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.chat_bubble_rounded, size: size, color: AppColors.primary),
          Padding(
            padding: EdgeInsets.only(bottom: size * 0.08),
            child: Icon(Icons.check_rounded,
                size: size * 0.6, color: AppColors.onPrimary),
          ),
        ],
      );
}