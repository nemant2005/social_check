import 'package:flutter/material.dart';

import '../../core/constants/appColors.dart';
import '../../core/constants/platformData.dart';
import '../../core/enums/platformType.dart';
import '../../widgets/common/platformIcon.dart';
import 'channelScreen.dart';
import 'youtubeScreen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  PlatformInfo _selected = PlatformData.all
      .firstWhere((p) => p.type == PlatformType.youtube);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: Column(
        children: [
          SizedBox(
            height: 96,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final p in PlatformData.all)
                  InkWell(
                    onTap: () => setState(() => _selected = p),
                    child: SizedBox(
                      width: 76,
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                width: 2.5,
                                color: p.type == _selected.type
                                    ? AppColors.primary
                                    : AppColors.border,
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 26,
                              backgroundColor: AppColors.surface,
                              child: PlatformIcon(p, size: 26),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(p.name,
                              maxLines: 1,
                              style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: _selected.type == PlatformType.youtube
                ? const YoutubeScreen(embedded: true)
                : ChannelScreen(
                    key: ValueKey(_selected.type),
                    platform: _selected,
                    embedded: true),
          ),
        ],
      ),
    );
  }
}