import 'package:dayflow/features/profile/domain/profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class ProfileStorage {
  static const String _nameKey = 'profile_name';
  static const String _imagePathKey = 'profile_image_path';

  Future<void> save(Profile profile) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(_nameKey, profile.name);
    if (profile.imagePath != null) {
      prefs.setString(_imagePathKey, profile.imagePath!);
    } else {
      prefs.remove(_imagePathKey);
    }
  }

  Future<Profile?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_nameKey);
    final image = prefs.getString(_imagePathKey);
    if (name == null) {
      return null;
    }
    return Profile(name: name, imagePath: image);
  }

  Future<void> updateName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nameKey, name);
  }

  Future<void> updatePhoto(String imagePath) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_imagePathKey, imagePath);
  }

  Future<void> removePhoto() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_imagePathKey);
  }
}
