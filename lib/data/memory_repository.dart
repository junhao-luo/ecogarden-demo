import '../domain/models.dart';
import 'eco_repository.dart';

/// Offline repository: everything lives until the tab closes.
class MemoryRepository implements EcoRepository {
  UserProfile? _profile;
  final List<ActionRecord> _actions = [];
  Map<String, dynamic>? _garden;
  final List<String> _hashes = [];

  @override
  Future<UserProfile?> profile() async => _profile;

  @override
  Future<void> saveProfile(UserProfile p) async => _profile = p;

  @override
  Future<List<ActionRecord>> actionsOn(DateTime day) async {
    final key = dayKey(day);
    return _actions.where((a) => dayKey(a.at) == key).toList()
      ..sort((a, b) => a.at.compareTo(b.at));
  }

  @override
  Future<List<ActionRecord>> allActions() async =>
      List.of(_actions)..sort((a, b) => a.at.compareTo(b.at));

  @override
  Future<void> addAction(ActionRecord r) async {
    _actions.removeWhere((a) => a.id == r.id);
    _actions.add(r);
  }

  @override
  Future<List<String>> photoHashes() async => List.of(_hashes);

  @override
  Future<void> addPhotoHash(String hash) async => _hashes.add(hash);

  @override
  Future<Map<String, dynamic>?> garden() async => _garden;

  @override
  Future<void> saveGarden(Map<String, dynamic> g) async =>
      _garden = Map.of(g);

  @override
  Future<void> resetDemo() async {
    _actions.clear();
    _hashes.clear();
    _garden = null;
  }
}
