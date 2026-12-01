import 'package:image_picker/image_picker.dart';

import '../entities/upload_file.dart';

/// Opens the gallery and returns the picked images as [UploadFile]s
/// (image_picker stays out of the domain layer).
Future<List<UploadFile>> pickImages({bool multiple = false, int max = 3}) async {
  final picker = ImagePicker();
  final files = multiple
      ? await picker.pickMultiImage(limit: max)
      : [if (await picker.pickImage(source: ImageSource.gallery) case final f?) f];
  return [
    for (final f in files) UploadFile(name: f.name, bytes: await f.readAsBytes()),
  ];
}
