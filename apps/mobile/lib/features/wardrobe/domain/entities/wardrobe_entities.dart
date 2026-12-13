class WardrobeProfile {
  const WardrobeProfile({
    required this.id,
    required this.email,
    this.googleSubject,
    this.displayName,
    this.avatarUrl,
    this.version = 1,
  });

  final String id;
  final String? googleSubject;
  final String email;
  final String? displayName;
  final String? avatarUrl;
  final int version;
}

class WardrobeLocation {
  const WardrobeLocation({
    required this.id,
    required this.name,
    this.description,
    this.sortOrder = 0,
    this.version = 1,
  });

  final String id;
  final String name;
  final String? description;
  final int sortOrder;
  final int version;
}

class WardrobeCategory {
  const WardrobeCategory({
    required this.id,
    required this.name,
    this.iconName,
    this.sortOrder = 0,
    this.isSystem = false,
    this.version = 1,
  });

  final String id;
  final String name;
  final String? iconName;
  final int sortOrder;
  final bool isSystem;
  final int version;
}

class WardrobeColor {
  const WardrobeColor({
    required this.id,
    required this.name,
    required this.hexCode,
    this.sortOrder = 0,
    this.isSystem = false,
    this.version = 1,
  });

  final String id;
  final String name;
  final String hexCode;
  final int sortOrder;
  final bool isSystem;
  final int version;
}

class ClothingItem {
  const ClothingItem({
    required this.id,
    required this.name,
    this.brand,
    this.size,
    this.notes,
    this.categoryId,
    this.locationId,
    this.primaryColorId,
    this.isFavorite = false,
    this.wearCount = 0,
    this.version = 1,
  });

  final String id;
  final String name;
  final String? brand;
  final String? size;
  final String? notes;
  final String? categoryId;
  final String? locationId;
  final String? primaryColorId;
  final bool isFavorite;
  final int wearCount;
  final int version;
}
