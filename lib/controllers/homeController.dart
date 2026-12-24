import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/firestorePaths.dart';
import '../core/constants/platformData.dart';
import '../core/enums/channelStatus.dart';
import '../core/enums/platformType.dart';
import '../models/channelModel.dart';
import '../services/firestoreService.dart';
import '../core/utils/creatorLink.dart';

/// MVC "C" for the home screen: fetches Model data (channels) from Firestore,
/// holds the state, and exposes it to the View.
class HomeController extends ChangeNotifier {
  HomeController(this._firestore) {
    _listen();
  }

  final FirestoreService _firestore;
  StreamSubscription<List<ChannelModel>>? _sub;

  bool _isLoading = true;
  String? _error;
  List<ChannelModel> _channels = [];

  // State exposed to the View
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<PlatformInfo> get platforms => PlatformData.all;
  int get totalChannels => _channels.length;
  int get activePlatforms =>
      platforms.where((p) => channelCount(p.type) > 0).length;

  int channelCount(PlatformType type) => channelsFor(type).length;

  /// Creators only. Business accounts are listed by [businessChannels].
  List<ChannelModel> channelsFor(PlatformType type) => _channels
      .where((c) => c.platform == type && c.business == null)
      .toList();

  List<ChannelModel> businessChannels(String business, PlatformType type) =>
      _channels
          .where((c) => c.platform == type && c.business == business)
          .toList();

  // Data loading
  Stream<List<ChannelModel>> _watchActiveChannels() {
    return _firestore
        .collection(FirestorePaths.channels)
        .where('status', isEqualTo: ChannelStatus.active.name)
        .snapshots()
        .map((snap) => snap.docs
            .map(ChannelModel.tryFromDoc)
            .whereType<ChannelModel>()
            .toList());
  }

  void _listen() {
    _sub?.cancel();
    _isLoading = true;
    _error = null;
    notifyListeners();

    _sub = _watchActiveChannels().listen(
      (channels) {
        _channels = channels;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object e) {
        _isLoading = false;
        _error = 'Could not load your channels. Check your connection '
            'and Firestore rules, then try again.';
        notifyListeners();
      },
    );
  }

  /// Returns null on success, or an error message to show in the form.
Future<String?> addChannel({
  required PlatformType platform,
  required String link,
  String title = '',
  bool anyLink = false,
  String? business,
}) async {
  final platformName = platforms.firstWhere((p) => p.type == platform).name;
  final result = CreatorLink.parse(platform, platformName, link,
      title: title, anyLink: anyLink);
  final creator = result.creator;
  if (creator == null) return result.error;

  final exists = _channels.any((c) =>
      c.platform == platform &&
      c.business == business &&
      (anyLink
          ? c.url == creator.url
          : CreatorLink.normalize(c.url) == CreatorLink.normalize(creator.url)));
  if (exists) return '${creator.name} is already in your $platformName list.';

  try {
    await _firestore
        .collection(FirestorePaths.channels)
        .add(ChannelModel(
          id: '',
          name: creator.name,
          platform: platform,
          url: creator.url,
          status: ChannelStatus.active,
          isLink: anyLink,
          business: business,
        ).toMap())
        .timeout(const Duration(seconds: 10));
  } on TimeoutException {
    return 'Saving is taking too long. Check your internet connection and '
        'that Firestore is set up for this project, then try again.';
  } on FirebaseException catch (e) {
    debugPrint('addChannel failed: ${e.code} ${e.message}');
    return e.code == 'permission-denied'
        ? 'You are not allowed to save yet. Update your Firestore rules to '
            'allow adding to "channels".'
        : 'Could not save this creator (${e.code}). Try again.';
  } catch (e) {
    debugPrint('addChannel failed: $e');
    return 'Could not save this creator. Try again.';
  }
    return null;
}

    Future<String?> removeChannel(String id) async {
    try {
      await _firestore
          .collection(FirestorePaths.channels)
          .doc(id)
          .delete()
          .timeout(const Duration(seconds: 10));
      return null;
    } catch (e) {
      debugPrint('removeChannel failed: $e');
      return 'Could not remove this item. Try again.';
    }
  }

  void retry() => _listen();

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}