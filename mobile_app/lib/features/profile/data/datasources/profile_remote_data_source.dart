import 'package:dio/dio.dart';

import '../../../../core/entities/upload_file.dart';
import '../../../../core/network/auth_interceptor.dart';
import '../../../../core/network/multipart.dart';
import '../models/user_profile_model.dart';

class ProfileRemoteDataSource {
  ProfileRemoteDataSource(this._dio);
  final Dio _dio;

  // `options: authorized` makes AuthInterceptor attach the access token (and
  // refresh it on 401). Public routes simply leave it out.

  Future<UserProfileModel> getProfile() async {
    final res = await _dio.get('/user/profile', options: authorized);
    return UserProfileModel.fromJson(res.data['data'] as Map<String, dynamic>);
  }

  Future<UserProfileModel> updateProfile(Map<String, dynamic> body) async {
    await _dio.patch('/user/profile', data: body, options: authorized);
    return getProfile();
  }

  Future<UserProfileModel> uploadImage(UploadFile file) async {
    final form = FormData.fromMap({'image': toMultipart(file)});
    await _dio.post('/user/image', data: form, options: authorized);
    return getProfile();
  }

  Future<UserProfileModel> getPublicProfile(String userId) async {
    final res = await _dio.get('/user/user-profile/$userId');
    return UserProfileModel.fromJson(res.data['data'] as Map<String, dynamic>);
  }

  Future<void> deleteAccount(String password) =>
      _dio.delete('/user', data: {'password': password}, options: authorized);
}
