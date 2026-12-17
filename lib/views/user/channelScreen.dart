import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controllers/homeController.dart';
import '../../core/constants/platformData.dart';
import '../../core/enums/platformType.dart';
import '../../widgets/common/platformIcon.dart';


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
        PlatformType.instagram =>
          Uri.https('www.instagram.com', '/explore/search/keyword/', {'q': q}),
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

  void _search(BuildContext context) {
    final q = _query.trim();
    if (q.isNotEmpty) _open(context, _searchUri(q).toString());
  }

  String get _action => switch (platform.type) {
      PlatformType.youtube => 'Subscribe',
      PlatformType.telegram => 'Join',
      _ => 'Follow',
    };

  Future<void> _open(BuildContext context, String url) async {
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
  }

  @override
  Widget build(BuildContext context) {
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
                hintText: 'Search on ${platform.name}',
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
                        'Search above to find creators on ${platform.name}.',
                        textAlign: TextAlign.center))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: channels.length,
                    itemBuilder: (context, i) {
                      final channel = channels[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: PlatformIcon(platform),
                          title: Text(channel.name),
                          trailing: FilledButton.icon(
                            onPressed: () => _open(context, channel.url),
                            icon: const Icon(Icons.add, size: 18),
                            label: Text(_action),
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