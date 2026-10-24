import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_provider.dart';
import 'dto/profile_dto.dart';

class ProfileApi {
  ProfileApi(this._dio);

  final Dio _dio;

  Future<ProfileDto> getMyProfile() async {
    final response = await _dio.get<Map<String, dynamic>>('/auth/me');
    return ProfileDto.fromJson(response.data!);
  }
}

final profileApiProvider = Provider<ProfileApi>((ref) => ProfileApi(ref.watch(dioProvider)));
