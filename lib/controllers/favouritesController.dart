import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavouritesController extends ChangeNotifier {
  FavouritesController() {
    _ready = _load();
  }

  static const _key = 'favourite_ids';
  late final Future<void> _ready;
  final Set<String> _ids = {};

  bool contains(String id) => _ids.contains(id);

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _ids.addAll(prefs.getStringList(_key) ?? []);
    notifyListeners();
  }

  Future<void> add(String id) => _change(() => _ids.add(id));

  Future<void> toggle(String id) =>
      _change(() => _ids.remove(id) || _ids.add(id));

  Future<void> _change(bool Function() update) async {
    await _ready;
    update();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, _ids.toList());
  }
}