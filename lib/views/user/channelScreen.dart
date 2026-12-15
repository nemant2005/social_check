import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controllers/homeController.dart';
import '../../core/constants/platformData.dart';
import '../../core/enums/platformType.dart';
import '../../widgets/common/platformIcon.dart';


class ChannelScreen extends StatelessWidget {
  const ChannelScreen(
    {super.key, required this.platform, this.embedded = false});

final PlatformInfo platform;
final bool embedded;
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
      appBar: embedded ? null : AppBar(title: Text('${platform.name} creators')),
      body: channels.isEmpty
          ? Center(child: Text('No ${platform.name} creators yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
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
    );
  }
}