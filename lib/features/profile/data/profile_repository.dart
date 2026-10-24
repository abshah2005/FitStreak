import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/result.dart';
import '../../../core/network/request_guard.dart';
import '../models/user_profile.dart';
import 'mappers/profile_mapper.dart';
import 'profile_api.dart';

class ProfileRepository {
  ProfileRepository(this._api);

  final ProfileApi _api;

  Future<Result<UserProfile>> getMyProfile() =>
      guardRequest(() async => (await _api.getMyProfile()).toModel());
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(profileApiProvider)),
);
