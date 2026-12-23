import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controllers/favouritesController.dart';
import '../../controllers/homeController.dart';
import '../../core/constants/platformData.dart';
import '../../widgets/common/platformIcon.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final home = context.watch<HomeController>();
    final favourites = context.watch<FavouritesController>();

    final tiles = [
      for (final p in PlatformData.all)
        for (final c in home.channelsFor(p.type))
          if (favourites.contains(c.id))
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: PlatformIcon(p),
                title: Text(c.name),
                subtitle: Text(p.name),
                onTap: () => launchUrl(Uri.parse(c.url),
                    mode: LaunchMode.externalApplication),
                trailing: IconButton(
                  icon: const Icon(Icons.star),
                  onPressed: () => favourites.toggle(c.id),
                ),
              ),
            ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Favourites')),
      body: tiles.isEmpty
          ? const Center(child: Text('No favourites yet.'))
          : ListView(padding: const EdgeInsets.all(16), children: tiles),
    );
  }
}