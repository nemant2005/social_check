import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/homeController.dart';
import '../../core/constants/appColors.dart';
import '../../core/constants/platformData.dart';
import '../../core/enums/platformType.dart';
import '../../widgets/common/appLogo.dart';
import 'channelScreen.dart';
import 'platformCard.dart';
import 'exploreScreen.dart';
import 'addCreatorSheet.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _query = '';

  void _soon() => ScaffoldMessenger.of(context)
      .showSnackBar(const SnackBar(content: Text('Coming soon')));

  void _explore([PlatformType? platform]) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => ExploreScreen(initial: platform)));

Future<void> _addCreator() async {
  final added = await showAddCreatorSheet(
      context, context.read<HomeController>());
  if (added == null || !mounted) return;

  final name = PlatformData.all.firstWhere((p) => p.type == added).name;
  ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Creator added to $name')));
  _explore(added);
}

void _open(PlatformInfo p) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => ChannelScreen(platform: p)));

Widget _businessCard(String name, IconData icon) => Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _soon,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.surfaceVariant,
                child: Icon(icon, size: 24, color: AppColors.primary),
              ),
              const SizedBox(height: 8),
              Text(name,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13)),
            ],
          ),
        ),
      ),
    );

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
                        onPressed: () => _explore(),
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
            const Text('Our Top Businesses',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.95,
              children: [
                _businessCard('ATech Developers', Icons.code_rounded),
                _businessCard('Future Interior', Icons.chair_rounded),
                _businessCard('AtechEdu', Icons.school_rounded),
              ],
            ),
            const SizedBox(height: 20),          
            Row(children: [
              const Expanded(
                child: Text('Our Channels',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ),
              TextButton(onPressed: () => _explore(), child: const Text('See All →')),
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
              childAspectRatio: 0.85,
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
          } else if (i == 2) {
            _addCreator();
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