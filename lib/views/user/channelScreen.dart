import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controllers/homeController.dart';
import '../../core/constants/platformData.dart';
import '../../core/enums/platformType.dart';
import '../../widgets/common/platformIcon.dart';
import '../../controllers/authController.dart';
import '../../models/channelModel.dart';
import '../../controllers/favouritesController.dart';

class ChannelScreen extends StatefulWidget {
  const ChannelScreen(
    {super.key, required this.platform, this.embedded = false});

final PlatformInfo platform;
final bool embedded;
  @override
  State<ChannelScreen> createState() => _ChannelScreenState();
}

class _ChannelScreenState extends State<ChannelScreen> {
  String _query = '';

  PlatformInfo get platform => widget.platform;

  /// The platform's own search page, so no channel list has to be maintained.
  Uri _searchUri(String q) => switch (platform.type) {
        // Instagram's app has no handler for keyword search links (it falls
        // back to the home page), so open the profile for the exact username.
        PlatformType.instagram =>
          Uri.https('www.instagram.com', '/${_instagramUsername(q)}'),
        PlatformType.youtube =>
          Uri.https('www.youtube.com', '/results', {'search_query': q}),
        PlatformType.facebook =>
          Uri.https('www.facebook.com', '/search/pages', {'q': q}),
        PlatformType.x =>
          Uri.https('x.com', '/search', {'q': q, 'f': 'user'}),
        PlatformType.linkedin => Uri.https(
            'www.linkedin.com', '/search/results/all/', {'keywords': q}),
        PlatformType.googleBusiness =>
          Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': q}),
        // Telegram has no web search page, so search t.me links on Google.
        PlatformType.telegram =>
          Uri.https('www.google.com', '/search', {'q': 'site:t.me $q'}),
      };

  /// Accepts "@name", "name" or a pasted instagram.com link and returns the
  /// bare username.
  String _instagramUsername(String input) {
    var u = input.trim();
    u = u.replaceFirst(
        RegExp(r'^(https?://)?(www\.)?instagram\.com/', caseSensitive: false),
        '');
    u = u.split(RegExp(r'[/?#]')).first;
    return u.replaceFirst(RegExp(r'^@+'), '').trim();
  }

  static final _instagramHandle = RegExp(r'^[A-Za-z0-9._]{1,30}$');

  void _search(BuildContext context) {
    final q = _query.trim();
    if (q.isEmpty) return;
    if (platform.type == PlatformType.instagram &&
        !_instagramHandle.hasMatch(_instagramUsername(q))) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Enter username (letters, numbers, . and _), no spaces.')));
      return;
    }
    _open(context, _searchUri(q).toString());
  }

  String get _action => switch (platform.type) {
      PlatformType.youtube => 'Subscribe',
      PlatformType.telegram => 'Join',
      _ => 'Follow',
    };

  String get _doneAction => switch (platform.type) {
        PlatformType.youtube => 'Subscribed',
        PlatformType.telegram => 'Joined',
        _ => 'Followed',
      };

  Future<bool> _open(BuildContext context, String url) async {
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
          const SnackBar(content: Text('This channel link could not be opened.')));
    }
    return opened;
  }

  Future<void> _remove(ChannelModel channel) async {
    final controller = context.read<HomeController>();
    final messenger = ScaffoldMessenger.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('Remove ${channel.name}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Remove')),
        ],
      ),
    );
    if (yes != true) return;
    final error = await controller.removeChannel(channel.id);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthController>().isAdmin;
    final favourites = context.watch<FavouritesController>();
    final channels = context.watch<HomeController>().channelsFor(platform.type);

    return Scaffold(
      appBar: widget.embedded
          ? null
          : AppBar(title: Text('${platform.name} creators')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              textInputAction: TextInputAction.search,
              onChanged: (v) => _query = v,
              onSubmitted: (_) => _search(context),
              decoration: InputDecoration(
                hintText: platform.type == PlatformType.instagram
                    ? 'Enter username'
                    : 'Search on ${platform.name}',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.open_in_new),
                  onPressed: () => _search(context),
                ),
              ),
            ),
          ),
          Expanded(
            child: channels.isEmpty
                ? Center(
                    child: Text(
                        platform.type == PlatformType.instagram
                        ? 'Type a username above to open that Instagram profile.'
                        : 'Search above to find creators on ${platform.name}.',
                        textAlign: TextAlign.center))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: channels.length,
                    itemBuilder: (context, i) {
                      final channel = channels[i];
                      return Card(
                        color: Colors.transparent,
                        margin: EdgeInsets.zero,
                        shape: Border(
                            bottom: BorderSide(color: Theme.of(context).dividerColor)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: PlatformIcon(platform),
                          title: Text(channel.name),
                          // Tapping the row only opens it.
                          onTap: () => _open(context, channel.url),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(favourites.contains(channel.id)
                                    ? Icons.star
                                    : Icons.star_border),
                                onPressed: () => favourites.toggle(channel.id),
                              ),
                              FilledButton(
                                style: favourites.isFollowed(channel.id)
                                    ? FilledButton.styleFrom(
                                        backgroundColor: Theme.of(context)
                                            .colorScheme
                                            .secondary,
                                        foregroundColor: Theme.of(context)
                                            .colorScheme
                                            .onSecondary)
                                    : null,
                                onPressed: () async {
                                  final opened =
                                      await _open(context, channel.url);
                                  if (!opened) return;
                                  await favourites.add(channel.id);
                                  await favourites.setFollowed(
                                      channel.id, true);
                                },
                                child: Text(
                                    favourites.isFollowed(channel.id)
                                        ? _doneAction
                                        : _action),
                              ),
                              if (isAdmin)
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => _remove(channel),
                                ),
                            ],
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