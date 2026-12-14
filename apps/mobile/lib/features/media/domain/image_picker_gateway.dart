import 'media_models.dart';

abstract interface class ImagePickerGateway {
  Future<PickedImageFile?> pickImage(MediaPickSource source);
  Future<List<PickedImageFile>> pickMultipleImages();
}
