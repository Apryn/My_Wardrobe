import '../entities/wardrobe_entities.dart';

abstract interface class WardrobeRepository {
  Future<void> ensureDefaultTaxonomySeeded();

  Future<void> upsertProfile(WardrobeProfile profile);
  Future<WardrobeProfile?> getProfile(String id);

  Future<void> upsertLocation(WardrobeLocation location);
  Future<List<WardrobeLocation>> listLocations();
  Future<void> deleteLocation(String id);

  Future<void> upsertCategory(WardrobeCategory category);
  Future<List<WardrobeCategory>> listCategories();
  Future<void> deleteCategory(String id);

  Future<void> upsertColor(WardrobeColor color);
  Future<List<WardrobeColor>> listColors();
  Future<void> deleteColor(String id);

  Future<void> saveClothingItem(ClothingItem item);
  Future<ClothingItem?> getClothingItem(String id);
  Future<List<ClothingItem>> listClothingItems({WardrobeFilter? filter});
  Future<void> softDeleteClothingItem(String id);

  Future<WardrobeDashboardData> getDashboardData();
}
