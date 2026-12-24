import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controllers/favouritesController.dart';
import '../../controllers/homeController.dart';
import '../../core/constants/appColors.dart';
import '../../core/constants/platformData.dart';
import '../../core/enums/platformType.dart';
import '../../models/channelModel.dart';
import '../../widgets/common/platformIcon.dart';

class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  PlatformType? _picked;
  String _query = '';
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _open(String url) async {
    final messenger = ScaffoldMessenger.of(context);
    final uri = Uri.tryParse(url.trim());
    var opened = false;
    if (uri != null && uri.scheme == 'https') {
      try {
        opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (e) {
        debugPrint('Could not open link: $e');
      }
    }
    if (!opened) {
      messenger.showSnackBar(
          const SnackBar(content: Text('This link could not be opened.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final home = context.watch<HomeController>();
    final favourites = context.watch<FavouritesController>();

    List<ChannelModel> saved(PlatformType type) => home
        .channelsFor(type)
        .where((c) => favourites.contains(c.id))
        .toList();

    // Until one is tapped, show the first platform that has a favourite.
    final type = _picked ??
        PlatformData.all
            .map((p) => p.type)
            .firstWhere((t) => saved(t).isNotEmpty,
                orElse: () => PlatformType.youtube);
    final platform = PlatformData.all.firstWhere((p) => p.type == type);
    final matches = saved(type)
        .where((c) => c.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Favourites')),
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
                    onTap: () => setState(() {
                      _picked = p.type;
                      _query = '';
                      _search.clear();
                    }),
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
                                color: p.type == type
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
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _search,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search ${platform.name} favourites',
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: matches.isEmpty
                ? Center(
                    child: Text(_query.isEmpty
                        ? 'No ${platform.name} favourites yet.'
                        : 'No favourite matches that name.'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: matches.length,
                    itemBuilder: (context, i) {
                      final channel = matches[i];
                      return Card(
                        color: Colors.transparent,
                        margin: EdgeInsets.zero,
                        shape: Border(
                            bottom: BorderSide(color: Theme.of(context).dividerColor)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: PlatformIcon(platform),
                          title: Text(channel.name),
                          onTap: () => _open(channel.url),
                          trailing: IconButton(
                            icon: const Icon(Icons.star),
                            onPressed: () => favourites.toggle(channel.id),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}