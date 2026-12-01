import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// A file the user picked (photo, attachment). Plain bytes + name, so the
/// domain layer does not depend on image_picker, dart:io or Dio.
class UploadFile extends Equatable {
  const UploadFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;

  @override
  List<Object?> get props => [name, bytes.length];
}
