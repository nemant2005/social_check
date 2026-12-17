import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/homeController.dart';
import '../../core/constants/appColors.dart';
import '../../core/constants/platformData.dart';
import '../../core/enums/platformType.dart';
import '../../widgets/common/appLogo.dart';
import 'channelScreen.dart';
import 'platformCard.dart';
import 'youtubeScreen.dart';
import 'exploreScreen.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _query = '';

  void _soon() => ScaffoldMessenger.of(context)
      .showSnackBar(const SnackBar(content: Text('Coming soon')));

  void _explore() => Navigator.push(
    context, MaterialPageRoute(builder: (_) => const ExploreScreen()));

  void _open(PlatformInfo p) => Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => p.type == PlatformType.youtube
              ? const YoutubeScreen()
              : ChannelScreen(platform: p)));

  @override
  Widget build(BuildContext context) {
    final c = context.watch<HomeController>();
    final platforms = c.platforms
        .where((p) => p.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.onPrimary,
        toolbarHeight: 76,
        titleSpacing: 20,
        centerTitle: false,
        title: const Row(children: [
          AppLogo(size: 44),
          SizedBox(width: 10),
          Text('Social Check',
              style: TextStyle(fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onPrimary)),
        ]),
        actions: [
          IconButton.filledTonal(
              tooltip: 'Notifications',
              onPressed: _soon,
              icon: const Icon(Icons.notifications_none)),
          const SizedBox(width: 16),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          children: [
            TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                  hintText: 'Search channels...',
                  prefixIcon: Icon(Icons.search)),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.primaryLight]),
              ),
              child: Row(children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Stay Connected\nAcross Platforms ✨',
                          style: TextStyle(
                              color: AppColors.onPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      FilledButton(
                        style: FilledButton.styleFrom(
                            backgroundColor: AppColors.surface,
                            foregroundColor: AppColors.primaryDark),
                        onPressed: _explore,
                        child: const Text('Explore Now  →'),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.campaign_rounded,
                    size: 80, color: AppColors.accent),
              ]),
            ),
            const SizedBox(height: 20),
            Row(children: [
              const Expanded(
                child: Text('Our Channels',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ),
              TextButton(onPressed: _explore, child: const Text('See All →')),
            ]),
            if (c.error != null)
              TextButton(
                  onPressed: c.retry,
                  child: const Text('Could not load channels. Tap to retry.')),
            if (platforms.isEmpty) const Text('No platform matches that name.'),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.95,
              children: [
                for (final p in platforms)
                  PlatformCard(
                    platform: p,
                    action: switch (p.type) {
                      PlatformType.youtube => 'Subscribe',
                      PlatformType.telegram => 'Join',
                      _ => 'Follow',
                    },
                    onTap: () => _open(p),
                  ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
         onDestinationSelected: (i) {
    if (i == 1) {
      _explore();
    } else if (i != 0) {
      _soon();
    }
  },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Explore'),
          NavigationDestination(
              icon: Icon(Icons.add_circle,
                  size: 40, color: AppColors.primary),
              label: ''),
          NavigationDestination(
              icon: Icon(Icons.star_border), label: 'Favourites'),
          NavigationDestination(
              icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}