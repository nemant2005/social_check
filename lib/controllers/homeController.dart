import 'dart:async';
import 'package:flutter/foundation.dart';

import '../core/constants/firestorePaths.dart';
import '../core/constants/platformData.dart';
import '../core/enums/channelStatus.dart';
import '../core/enums/platformType.dart';
import '../models/channelModel.dart';
import '../services/firestoreService.dart';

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

  int channelCount(PlatformType type) =>
      _channels.where((c) => c.platform == type).length;

  List<ChannelModel> channelsFor(PlatformType type) =>
      _channels.where((c) => c.platform == type).toList();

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

  void retry() => _listen();

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}