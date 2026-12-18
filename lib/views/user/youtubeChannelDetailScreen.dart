import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

/// In-app details page for one YouTube channel.
/// Open it with the channel ID (starts with "UC").
class YoutubeChannelDetailScreen extends StatefulWidget {
  const YoutubeChannelDetailScreen({super.key, required this.channelId});
  final String channelId;

  @override
  State<YoutubeChannelDetailScreen> createState() =>
      _YoutubeChannelDetailScreenState();
}

class _YoutubeChannelDetailScreenState
    extends State<YoutubeChannelDetailScreen> {
  late final Future<Map<String, dynamic>> _channel = _load();
  YoutubePlayerController? _player;

  Future<Map<String, dynamic>> _load() async {
    final response = await http.get(Uri.https(
      'www.googleapis.com',
      '/youtube/v3/channels',
      {
        'part': 'snippet,statistics',
        'id': widget.channelId,
        // Use the same env key name your YouTube search already uses.
        'key': dotenv.env['YT_KEY'] ?? '',
      },
    ));
    if (response.statusCode != 200) {
      throw Exception('Could not load channel (${response.statusCode})');
    }
    final items = jsonDecode(response.body)['items'] as List?;
    if (items == null || items.isEmpty) throw Exception('Channel not found');

    // Uploads playlist = channel ID with "UC" replaced by "UU".
    _player = YoutubePlayerController(
      params: const YoutubePlayerParams(showFullscreenButton: true),
    )..loadPlaylist(
        list: ['UU${widget.channelId.substring(2)}'],
        listType: ListType.playlist,
      );
    return items.first as Map<String, dynamic>;
  }

  String _count(String? raw) {
    final n = int.tryParse(raw ?? '');
    if (n == null) return '';
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return '$n';
  }

  @override
  void dispose() {
    _player?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _channel,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          }
          final snippet = snapshot.data!['snippet'] as Map<String, dynamic>;
          final stats = snapshot.data!['statistics'] as Map<String, dynamic>;
          final photo = snippet['thumbnails']?['high']?['url'] as String?;
          final subs = stats['hiddenSubscriberCount'] == true
              ? null
              : _count(stats['subscriberCount'] as String?);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundImage: photo == null ? null : NetworkImage(photo),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(snippet['title'] ?? '',
                            style: Theme.of(context).textTheme.titleLarge),
                        if (subs != null) Text('$subs subscribers'),
                        Text('${_count(stats['videoCount'] as String?)} videos'),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => launchUrl(
                  Uri.https('www.youtube.com', '/channel/${widget.channelId}',
                      {'sub_confirmation': '1'}),
                  mode: LaunchMode.inAppBrowserView,
                ),
                child: const Text('Subscribe'),
              ),
              const SizedBox(height: 16),
              if (_player != null) YoutubePlayer(controller: _player!),
              const SizedBox(height: 16),
              Text(snippet['description'] ?? ''),
            ],
          );
        },
      ),
    );
  }
}