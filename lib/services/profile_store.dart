import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';
import 'database_service.dart';

/// Holds the profile in memory and tells the screens when it changes.
class ProfileStore extends ChangeNotifier {
  ProfileStore._();
  static final ProfileStore instance = ProfileStore._();

  UserProfile _profile = const UserProfile();
  UserProfile get profile => _profile;

  Future<void> load() async {
    _profile = await DatabaseService.instance.getProfile();
    notifyListeners();
  }

  Future<void> save(UserProfile profile) async {
    await DatabaseService.instance.saveProfile(profile);
    _profile = profile;
    notifyListeners();
  }
}