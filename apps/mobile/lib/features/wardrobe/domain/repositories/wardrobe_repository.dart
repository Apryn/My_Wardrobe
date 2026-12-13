import '../entities/wardrobe_entities.dart';

abstract interface class WardrobeRepository {
  Future<void> upsertProfile(WardrobeProfile profile);
  Future<WardrobeProfile?> getProfile(String id);

  Future<void> upsertLocation(WardrobeLocation location);
  Future<List<WardrobeLocation>> listLocations();

  Future<void> upsertCategory(WardrobeCategory category);
  Future<List<WardrobeCategory>> listCategories();

  Future<void> upsertColor(WardrobeColor color);
  Future<List<WardrobeColor>> listColors();

  Future<void> saveClothingItem(ClothingItem item);
  Future<ClothingItem?> getClothingItem(String id);
  Future<List<ClothingItem>> listClothingItems();
  Future<void> softDeleteClothingItem(String id);
}
