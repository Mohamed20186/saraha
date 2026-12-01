import 'package:dio/dio.dart';

import '../../../../core/entities/upload_file.dart';
import '../../../../core/network/auth_interceptor.dart';
import '../../../../core/network/multipart.dart';
import '../../domain/entities/message.dart';
import '../models/message_model.dart';

class MessagesRemoteDataSource {
  MessagesRemoteDataSource(this._dio);
  final Dio _dio;

  Future<MessagesPage> list({
    required int page,
    required int limit,
    required MessageFilter filter,
  }) async {
    final res = await _dio.get(
      '/message',
      queryParameters: {'page': page, 'limit': limit, 'filter': filter.name},
      options: authorized,
    );
    return messagesPageFromJson(res.data as Map<String, dynamic>);
  }

  Future<MessageModel> update(String id, Map<String, dynamic> body) async {
    final res = await _dio.patch('/message/$id', data: body, options: authorized);
    return MessageModel.fromJson(res.data['data'] as Map<String, dynamic>);
  }

  Future<void> delete(String id) =>
      _dio.delete('/message/$id', options: authorized);

  /// Public route (no `authorized`). With files the body must be multipart
  /// (field name `attachments`, max 3); without files plain JSON is enough.
  Future<void> send({
    required String userId,
    String? content,
    List<UploadFile> attachments = const [],
  }) {
    if (attachments.isEmpty) {
      return _dio.post('/message/$userId', data: {'content': content});
    }
    final form = FormData.fromMap({
      if (content != null && content.isNotEmpty) 'content': content,
      'attachments': attachments.map(toMultipart).toList(),
    });
    return _dio.post('/message/$userId', data: form);
  }
}
