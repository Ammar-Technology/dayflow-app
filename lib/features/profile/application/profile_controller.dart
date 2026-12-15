import 'package:dayflow/features/profile/data/profile_storage.dart';
import 'package:dayflow/features/profile/domain/profile.dart';

final class ProfileController {
  final ProfileStorage _storage;
  Profile? profile;

  ProfileController(this._storage);

  Future<void> load() async {
    profile = await _storage.load();
  }

  Future<void> save(Profile profile) async {
    await _storage.save(profile);
    this.profile = profile;
  }

  Future<void> updateName(String name) async {
    await _storage.updateName(name);
    profile = Profile(name: name, imagePath: profile?.imagePath);
  }

  Future<void> updatePhoto(String imagePath) async {
    await _storage.updatePhoto(imagePath);
    final current = profile;
    if (current == null) {
      return;
    }
    profile = Profile(name: current.name, imagePath: imagePath);
  }

  Future<void> removePhoto() async {
    await _storage.removePhoto();
    final current = profile;
    if (current == null) {
      return;
    }
    profile = Profile(name: current.name);
  }
}
