import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'youtubeChannelDetailScreen.dart';

String get _apiKey => dotenv.env['YT_KEY'] ?? '';
final _cache = <String, List<dynamic>>{};

Future<List<dynamic>> _searchChannels(String query) async {
  final saved = _cache[query];
  if (saved != null) return saved;

  final response = await http.get(Uri.https('www.googleapis.com', '/youtube/v3/search', {
    'part': 'snippet',
    'type': 'channel',
    'q': query,
    'maxResults': '25',
    'regionCode': 'IN',
    'key': _apiKey,
  })).timeout(const Duration(seconds: 10));

  if (response.statusCode != 200) {
    debugPrint(response.body);
    final message = jsonDecode(response.body)['error']['message'];
throw Exception('YouTube ${response.statusCode}: $message');
  }
  return _cache[query] = jsonDecode(response.body)['items'] as List<dynamic>;
}

class YoutubeScreen extends StatefulWidget {
  const YoutubeScreen({super.key, this.embedded = false});

final bool embedded;

  @override
  State<YoutubeScreen> createState() => _YoutubeScreenState();
}

class _YoutubeScreenState extends State<YoutubeScreen> {
  late Future<List<dynamic>> _results = _searchChannels('tech creators India');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.embedded ? null : AppBar(title: const Text('YouTube creators')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                  hintText: 'Search YouTube creators', prefixIcon: Icon(Icons.search)),
              onSubmitted: (text) {
                if (text.trim().isEmpty) return;
                setState(() {
                  _results = _searchChannels(text.trim());
                });
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: _results,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                  child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(_apiKey.isEmpty
          ? 'The API key did not reach the app.'
          : '${snapshot.error}'),
    ),
  );
}
                final items = snapshot.data!;
                if (items.isEmpty) return const Center(child: Text('No creators found.'));

                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final info = items[i]['snippet'];
                    final id = items[i]['id']['channelId'];
                    return ListTile(
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  YoutubeChannelDetailScreen(channelId: id))),
                      leading: CircleAvatar(
                          backgroundImage:
                              NetworkImage(info['thumbnails']['default']['url'])),
                      title: Text(info['title']),
                      subtitle: Text(info['description'],
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      trailing: FilledButton(
                        onPressed: () => launchUrl(
                            Uri.https('www.youtube.com', '/channel/$id'),
                            mode: LaunchMode.inAppBrowserView),
                        child: const Text('Subscribe'),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}