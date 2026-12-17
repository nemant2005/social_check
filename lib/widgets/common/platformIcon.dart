import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../core/constants/appColors.dart';
import '../../core/constants/platformData.dart';
import '../../core/enums/platformType.dart';

class PlatformIcon extends StatelessWidget {
  const PlatformIcon(this.platform, {super.key, this.size = 24, this.color});

  final PlatformInfo platform;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final logo = switch (platform.type) {
      PlatformType.instagram => FontAwesomeIcons.instagram,
      PlatformType.youtube => FontAwesomeIcons.youtube,
      PlatformType.facebook => FontAwesomeIcons.facebookF,
      PlatformType.x => FontAwesomeIcons.xTwitter,
      PlatformType.linkedin => FontAwesomeIcons.linkedinIn,
      PlatformType.telegram => FontAwesomeIcons.telegram,
      PlatformType.googleBusiness => FontAwesomeIcons.google,
      _ => null,
    };
    final tint = color ?? platform.color;
    return logo == null
        ? Icon(platform.icon, size: size, color: tint)
        : FaIcon(logo, size: size, color: tint);
  }
}

/// White logo on a brand-coloured rounded square.
class PlatformLogo extends StatelessWidget {
  const PlatformLogo(this.platform, {super.key, this.size = 44});

  final PlatformInfo platform;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isInstagram = platform.type == PlatformType.instagram;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        color: platform.color,
        gradient: isInstagram
            ? const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  AppColors.instagramPurple,
                  AppColors.instagram,
                  AppColors.instagramYellow,
                ],
              )
            : null,
      ),
      child: PlatformIcon(platform, size: size * 0.55, color: AppColors.onPrimary),
    );
  }
}