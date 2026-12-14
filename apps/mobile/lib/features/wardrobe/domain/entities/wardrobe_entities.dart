enum ClothingStatus {
  available,
  worn,
  laundry,
  packed,
  archived;

  String get label => switch (this) {
        ClothingStatus.available => 'Tersedia',
        ClothingStatus.worn => 'Dipakai',
        ClothingStatus.laundry => 'Cuci',
        ClothingStatus.packed => 'Packed',
        ClothingStatus.archived => 'Arsip',
      };

  static ClothingStatus fromName(String value) {
    return ClothingStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ClothingStatus.available,
    );
  }
}

enum WardrobeSortOrder { newest, oldest, alphabetical }

class WardrobeFilter {
  const WardrobeFilter({
    this.searchQuery = '',
    this.categoryId,
    this.colorId,
    this.locationId,
    this.status,
    this.sortOrder = WardrobeSortOrder.newest,
  });

  final String searchQuery;
  final String? categoryId;
  final String? colorId;
  final String? locationId;
  final ClothingStatus? status;
  final WardrobeSortOrder sortOrder;

  WardrobeFilter copyWith({
    String? searchQuery,
    String? Function()? categoryId,
    String? Function()? colorId,
    String? Function()? locationId,
    ClothingStatus? Function()? status,
    WardrobeSortOrder? sortOrder,
  }) {
    return WardrobeFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      categoryId: categoryId != null ? categoryId() : this.categoryId,
      colorId: colorId != null ? colorId() : this.colorId,
      locationId: locationId != null ? locationId() : this.locationId,
      status: status != null ? status() : this.status,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}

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
    this.primaryMediaId,
    this.status = ClothingStatus.available,
    this.isFavorite = false,
    this.wearCount = 0,
    this.version = 1,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String? brand;
  final String? size;
  final String? notes;
  final String? categoryId;
  final String? locationId;
  final String? primaryColorId;
  final String? primaryMediaId;
  final ClothingStatus status;
  final bool isFavorite;
  final int wearCount;
  final int version;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}

class ColorSummaryItem {
  const ColorSummaryItem({
    required this.color,
    required this.itemCount,
  });

  final WardrobeColor color;
  final int itemCount;

  bool get isOwned => itemCount > 0;
}

class WardrobeDashboardData {
  const WardrobeDashboardData({
    required this.totalItems,
    required this.messCount,
    required this.rumahCount,
    required this.categoryCount,
    required this.colorSummary,
    required this.recentItems,
    required this.locations,
  });

  final int totalItems;
  final int messCount;
  final int rumahCount;
  final int categoryCount;
  final List<ColorSummaryItem> colorSummary;
  final List<ClothingItem> recentItems;
  final List<WardrobeLocation> locations;

  List<ColorSummaryItem> get ownedColors =>
      colorSummary.where((c) => c.isOwned).toList();
  List<ColorSummaryItem> get unownedColors =>
      colorSummary.where((c) => !c.isOwned).toList();
}
