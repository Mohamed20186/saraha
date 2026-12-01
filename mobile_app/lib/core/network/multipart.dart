import 'package:dio/dio.dart';

import '../entities/upload_file.dart';

/// Converts an [UploadFile] into a Dio multipart part (data layer only).
/// The content type is derived from the extension; the backend also checks
/// the real file content (JPEG / PNG / PDF only, 5 MB max).
MultipartFile toMultipart(UploadFile file) {
  final ext = file.name.split('.').last.toLowerCase();
  final type = switch (ext) {
    'png' => 'image/png',
    'pdf' => 'application/pdf',
    _ => 'image/jpeg',
  };
  return MultipartFile.fromBytes(
    file.bytes,
    filename: file.name,
    contentType: DioMediaType.parse(type),
  );
}
