import 'package:flutter/material.dart';

import '../../core/constants/appColors.dart';
import '../../core/constants/platformData.dart';
import '../../widgets/common/platformIcon.dart';

class PlatformCard extends StatelessWidget {
  const PlatformCard({
    super.key,
    required this.platform,
    required this.action,
    required this.onTap,
  });

  final PlatformInfo platform;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              PlatformLogo(platform, size: 40),
              const SizedBox(height: 8),
Text(platform.name,
    maxLines: 2,
    textAlign: TextAlign.center,
    overflow: TextOverflow.ellipsis,
    style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(action,
                  style: const TextStyle(
                      color: AppColors.primary, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );
}