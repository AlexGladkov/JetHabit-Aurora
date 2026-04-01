import 'package:scoped_model/scoped_model.dart';
import '../db/db_provider.dart';
import '../model/user_profile_model.dart';

class ProfileScopedModel extends Model {
  final DbProvider _db;

  ProfileScopedModel(this._db);

  UserProfileModel? _profile;
  bool _isLoading = false;

  UserProfileModel? get profile => _profile;
  bool get isLoading => _isLoading;

  Future<void> loadProfile() async {
    _isLoading = true;
    notifyListeners();

    final db = await _db.database;
    final rows = await db.query('UserProfile', where: 'id = 1');
    if (rows.isNotEmpty) {
      _profile = UserProfileModel.fromMap(rows.first);
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> saveProfile(UserProfileModel profile) async {
    final db = await _db.database;
    final existing = await db.query('UserProfile', where: 'id = 1');

    if (existing.isEmpty) {
      await db.insert('UserProfile', profile.toMap());
    } else {
      await db.update(
        'UserProfile',
        profile.toMap(),
        where: 'id = 1',
      );
    }

    _profile = profile;
    notifyListeners();
  }
}
