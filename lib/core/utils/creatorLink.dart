import '../enums/platformType.dart';

/// What we learned from a pasted account link.
class ParsedCreator {
  final String name;
  final String url;
  const ParsedCreator(this.name, this.url);
}

/// Either a [creator] or a user-facing [error] message.
class CreatorLinkResult {
  final ParsedCreator? creator;
  final String? error;
  const CreatorLinkResult._(this.creator, this.error);

  factory CreatorLinkResult.ok(ParsedCreator c) => CreatorLinkResult._(c, null);
  factory CreatorLinkResult.fail(String message) =>
      CreatorLinkResult._(null, message);
}

/// Checks that a pasted link is an ACCOUNT link for the chosen platform
/// (not a post/video link and not another platform) and pulls out a name.
class CreatorLink {
  CreatorLink._();

  static const Map<PlatformType, List<String>> _hosts = {
    PlatformType.instagram: ['instagram.com', 'instagr.am'],
    PlatformType.youtube: ['youtube.com', 'youtu.be'],
    PlatformType.facebook: ['facebook.com', 'fb.com'],
    PlatformType.x: ['x.com', 'twitter.com'],
    PlatformType.linkedin: ['linkedin.com'],
    PlatformType.telegram: ['t.me', 'telegram.me'],
    PlatformType.googleBusiness: [
      'google.com',
      'maps.app.goo.gl',
      'goo.gl',
      'g.page',
    ],
  };

  static final _handle = RegExp(r'^[A-Za-z0-9._-]{1,60}$');

  static CreatorLinkResult parse(
    PlatformType platform,
    String platformName,
    String input, {
    String title = '',
    bool anyLink = false,
  }) {
    var text = input.trim();
    if (text.isEmpty) {
      return CreatorLinkResult.fail(
          "Paste the creator's account link or username.");
    }
    final customName = title.trim();
    if (anyLink && customName.isEmpty) {
      return CreatorLinkResult.fail('Enter a title for this link.');
    }
    final expanded = anyLink ? text : _expandUsername(platform, text);
    if (expanded == null) {
      return CreatorLinkResult.fail(
          '$platformName does not allow that username. '
          'Check it and try again.');
    }
    text = expanded;
    if (!text.contains('://')) text = 'https://$text';

    final uri = Uri.tryParse(text);
    if (uri == null || !uri.host.contains('.')) {
      return CreatorLinkResult.fail(
          "That doesn't look like a link. Check it and try again.");
    }

    final host = uri.host.toLowerCase().replaceFirst(
          RegExp(r'^(www|m|mobile)\.'),
          '',
        );
    final allowed = _hosts[platform] ?? const <String>[];
    final hostOk = allowed.any((d) => host == d || host.endsWith('.$d'));
    if (!hostOk) {
      return CreatorLinkResult.fail(
          'This is not a $platformName link. Paste a link from '
          '${allowed.first}.');
    }

        if (anyLink) {
      return CreatorLinkResult.ok(ParsedCreator(
          customName, uri.replace(scheme: 'https').toString()));
    }

    final seg = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    final name = _nameFor(platform, host, seg, uri);
    if (name == null) {
      return CreatorLinkResult.fail(
          'That link points to a post or page, not an account. '
          'Open the creator\'s profile and paste that link.');
    }

    // Keep the query string only where the account is identified by it.
    final keepQuery = platform == PlatformType.facebook ||
        platform == PlatformType.googleBusiness;
    final clean = Uri(
      scheme: 'https',
      host: uri.host,
      path: uri.path,
      queryParameters: keepQuery && uri.queryParameters.isNotEmpty
          ? uri.queryParameters
          : null,
    );
    return CreatorLinkResult.ok(ParsedCreator(customName.isEmpty ? name : customName, clean.toString()));
  }

  static final _igUser = RegExp(r'^[A-Za-z0-9._]{1,30}$');
  static final _fbUser = RegExp(r'^[A-Za-z0-9.]{5,50}$');
  static final _liUser = RegExp(r'^[A-Za-z0-9-]{3,100}$');

  /// Turns "@name" or "name" into a profile link for platforms that allow it.
  /// Returns the input unchanged if it already looks like a link, and null
  /// if it is a username the platform would not accept.
  static String? _expandUsername(PlatformType platform, String input) {
    final looksLikeLink = input.contains('/') ||
        input.contains(':') ||
        RegExp(r'\.(com|net|org|in|co|io|me|gl|be|page)$',
                caseSensitive: false)
            .hasMatch(input);
    if (looksLikeLink) return input;

    final name = input.replaceFirst(RegExp(r'^@+'), '');
    if (platform == PlatformType.instagram) {
      return _igUser.hasMatch(name) ? 'https://instagram.com/$name' : null;
    }
    if (platform == PlatformType.facebook) {
      return _fbUser.hasMatch(name) ? 'https://facebook.com/$name' : null;
    }
    if (platform == PlatformType.linkedin) {
      return _liUser.hasMatch(name) ? 'https://linkedin.com/in/$name' : null;
    }
    return input; // other platforms still need a link
  }

  /// Same account? Ignores case, trailing slash and scheme.
  static String normalize(String url) => url
      .toLowerCase()
      .replaceFirst(RegExp(r'^https?://(www\.)?'), '')
      .replaceFirst(RegExp(r'/+$'), '');

  // Returns a display name, or null when the link is not an account link.
  static String? _nameFor(
    PlatformType platform,
    String host,
    List<String> seg,
    Uri uri,
  ) {
    String? first(Set<String> reserved, {Set<String> postWords = const {}}) {
      if (seg.isEmpty) return null;
      final h = seg[0].replaceFirst(RegExp(r'^@+'), '');
      if (!_handle.hasMatch(h) || reserved.contains(h.toLowerCase())) {
        return null;
      }
      if (seg.length > 1 && postWords.contains(seg[1].toLowerCase())) {
        return null;
      }
      return h;
    }

    switch (platform) {
      case PlatformType.instagram:
        final ig = first(
          {'p', 'reel', 'reels', 'explore', 'stories', 'tv', 'accounts', 'direct', 's'},
          postWords: {'p', 'reel', 'tv'},
        );
        return ig == null ? null : '@$ig';

      case PlatformType.x:
        final xh = first(
          {'i', 'home', 'search', 'explore', 'hashtag', 'intent', 'share',
           'settings', 'messages', 'notifications', 'compose', 'login', 'tos', 'privacy'},
          postWords: {'status', 'statuses'},
        );
        return xh == null ? null : '@$xh';

      case PlatformType.youtube:
        if (host == 'youtu.be' || seg.isEmpty) return null;
        if (seg[0].startsWith('@') && seg[0].length > 1) return seg[0];
        if (seg.length > 1 && {'channel', 'c', 'user'}.contains(seg[0])) {
          return seg[1];
        }
        return null; // watch, shorts, playlist, results...

      case PlatformType.facebook:
        if (seg.isEmpty) return null;
        if (seg[0] == 'profile.php') {
          final id = uri.queryParameters['id'];
          return id == null ? null : 'Facebook profile $id';
        }
        if ({'pages', 'people'}.contains(seg[0]) && seg.length > 1) {
          return seg[1].replaceAll('-', ' ');
        }
        return first(
          {'watch', 'groups', 'events', 'marketplace', 'share', 'sharer',
           'sharer.php', 'photo', 'photos', 'reel', 'reels', 'stories',
           'login', 'dialog', 'hashtag', 'gaming', 'permalink.php'},
          postWords: {'posts'},
        );

      case PlatformType.linkedin:
        if (seg.length > 1 &&
            {'in', 'company', 'school', 'showcase'}.contains(seg[0])) {
          return seg[1];
        }
        return null;

      case PlatformType.telegram:
        if (seg.isEmpty) return null;
        if (seg[0].startsWith('+') || seg[0] == 'joinchat') {
          return 'Telegram channel';
        }
        final i = seg[0] == 's' ? 1 : 0;
        if (seg.length <= i) return null;
        // t.me/channel/123 is a single post, not the channel.
        if (seg.length > i + 1 && int.tryParse(seg[i + 1]) != null) return null;
        final tg = seg[i];
        return RegExp(r'^[A-Za-z0-9_]{4,}$').hasMatch(tg) ? '@$tg' : null;

      case PlatformType.googleBusiness:
        if (host == 'g.page') return seg.isEmpty ? null : seg[0];
        if (host == 'maps.app.goo.gl' || host == 'goo.gl') {
          return 'Google Business';
        }
        // google.com/maps/place/Business+Name/...
        if (seg.isNotEmpty && seg[0] == 'maps') {
          final p = seg.indexOf('place');
          if (p != -1 && seg.length > p + 1) {
            return seg[p + 1].replaceAll('+', ' ');
          }
          return 'Google Business';
        }
        return null;
    }
  }
}