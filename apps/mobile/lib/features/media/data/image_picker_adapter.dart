import 'package:image_picker/image_picker.dart';

import '../domain/image_picker_gateway.dart';
import '../domain/media_models.dart';

class ImagePickerAdapter implements ImagePickerGateway {
  ImagePickerAdapter({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<PickedImageFile?> pickImage(MediaPickSource source) async {
    final imageSource = switch (source) {
      MediaPickSource.camera => ImageSource.camera,
      MediaPickSource.gallery => ImageSource.gallery,
    };

    final xFile = await _picker.pickImage(source: imageSource);
    if (xFile == null) return null;

    final bytes = await xFile.readAsBytes();
    return PickedImageFile(
      name: xFile.name,
      bytes: bytes,
      mimeType: xFile.mimeType,
    );
  }
}
