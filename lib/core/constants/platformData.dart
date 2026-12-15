import 'package:flutter/material.dart';
import '../enums/platformType.dart';
import 'appColors.dart';

/// Static display info for a platform (name, icon, brand colour).
class PlatformInfo {
  final PlatformType type;
  final String name;
  final IconData icon;
  final Color color;

  const PlatformInfo({
    required this.type,
    required this.name,
    required this.icon,
    required this.color,
  });
}

class PlatformData {
  PlatformData._();

  static const List<PlatformInfo> all = [
    PlatformInfo(type: PlatformType.instagram, name: 'Instagram', icon: Icons.camera_alt_rounded, color: AppColors.instagram),
    PlatformInfo(type: PlatformType.youtube, name: 'YouTube', icon: Icons.play_circle_fill_rounded, color: AppColors.youtube),
    PlatformInfo(type: PlatformType.facebook, name: 'Facebook', icon: Icons.facebook_rounded, color: AppColors.facebook),
    PlatformInfo(type: PlatformType.x, name: 'X', icon: Icons.alternate_email_rounded, color: AppColors.x),
    //PlatformInfo(type: PlatformType.whatsapp, name: 'WhatsApp', icon: Icons.chat_rounded, color: AppColors.whatsapp),
    PlatformInfo(type: PlatformType.linkedin, name: 'LinkedIn', icon: Icons.work_rounded, color: AppColors.linkedin),
    PlatformInfo(type: PlatformType.telegram, name: 'Telegram', icon: Icons.send_rounded, color: AppColors.telegram),
    //PlatformInfo(type: PlatformType.reddit, name: 'Reddit', icon: Icons.forum_rounded, color: AppColors.reddit),
  ];
}