-- 0003_security_integrity_indexes.sql
-- My Wardrobe - Multi-tenant media composite FKs, PG15+ column-targeted ON DELETE SET NULL,
-- sync uniqueness/indexing, FK indexes, and duplicate-seed protection.

-- 1. Composite (id, user_id) uniqueness on media_assets for cross-tenant FK enforcement
ALTER TABLE media_assets
  ADD CONSTRAINT uq_media_assets_id_user UNIQUE (id, user_id);

-- 2. Drop redundant Sprint 0 single-column FKs and broken Sprint 2 media/nullable composite FKs
ALTER TABLE clothing_items
  DROP CONSTRAINT IF EXISTS clothing_items_category_id_fkey,
  DROP CONSTRAINT IF EXISTS clothing_items_location_id_fkey,
  DROP CONSTRAINT IF EXISTS clothing_items_primary_color_id_fkey,
  DROP CONSTRAINT IF EXISTS fk_clothing_items_category_owner,
  DROP CONSTRAINT IF EXISTS fk_clothing_items_location_owner,
  DROP CONSTRAINT IF EXISTS fk_clothing_items_color_owner;

ALTER TABLE media_assets
  DROP CONSTRAINT IF EXISTS media_assets_item_id_fkey,
  DROP CONSTRAINT IF EXISTS fk_media_assets_item_owner;

ALTER TABLE outfits
  DROP CONSTRAINT IF EXISTS outfits_reference_media_id_fkey;

ALTER TABLE avatar_profiles
  DROP CONSTRAINT IF EXISTS avatar_profiles_photo_media_id_fkey;

ALTER TABLE packing_lists
  DROP CONSTRAINT IF EXISTS fk_packing_origin_owner,
  DROP CONSTRAINT IF EXISTS fk_packing_dest_owner;

ALTER TABLE packing_items
  DROP CONSTRAINT IF EXISTS fk_packing_items_orig_loc_owner;

ALTER TABLE clothing_movements
  DROP CONSTRAINT IF EXISTS fk_movements_from_loc_owner,
  DROP CONSTRAINT IF EXISTS fk_movements_to_loc_owner,
  DROP CONSTRAINT IF EXISTS fk_movements_packing_owner;

-- 3. Recreate all nullable composite multi-tenant FKs with PG15+ column-targeted ON DELETE SET NULL
ALTER TABLE clothing_items
  ADD CONSTRAINT fk_clothing_items_category_owner
    FOREIGN KEY (category_id, user_id) REFERENCES categories(id, user_id) ON DELETE SET NULL (category_id),
  ADD CONSTRAINT fk_clothing_items_location_owner
    FOREIGN KEY (location_id, user_id) REFERENCES locations(id, user_id) ON DELETE SET NULL (location_id),
  ADD CONSTRAINT fk_clothing_items_color_owner
    FOREIGN KEY (primary_color_id, user_id) REFERENCES colors(id, user_id) ON DELETE SET NULL (primary_color_id),
  ADD CONSTRAINT fk_clothing_items_primary_media_owner
    FOREIGN KEY (primary_media_id, user_id) REFERENCES media_assets(id, user_id) ON DELETE SET NULL (primary_media_id);

ALTER TABLE media_assets
  ADD CONSTRAINT fk_media_assets_item_owner
    FOREIGN KEY (item_id, user_id) REFERENCES clothing_items(id, user_id) ON DELETE SET NULL (item_id);

ALTER TABLE outfits
  ADD CONSTRAINT fk_outfits_reference_media_owner
    FOREIGN KEY (reference_media_id, user_id) REFERENCES media_assets(id, user_id) ON DELETE SET NULL (reference_media_id);

ALTER TABLE avatar_profiles
  ADD CONSTRAINT fk_avatar_profiles_photo_media_owner
    FOREIGN KEY (photo_media_id, user_id) REFERENCES media_assets(id, user_id) ON DELETE SET NULL (photo_media_id);

ALTER TABLE packing_lists
  ADD CONSTRAINT fk_packing_origin_owner
    FOREIGN KEY (origin_location_id, user_id) REFERENCES locations(id, user_id) ON DELETE SET NULL (origin_location_id),
  ADD CONSTRAINT fk_packing_dest_owner
    FOREIGN KEY (destination_location_id, user_id) REFERENCES locations(id, user_id) ON DELETE SET NULL (destination_location_id);

ALTER TABLE packing_items
  ADD CONSTRAINT fk_packing_items_orig_loc_owner
    FOREIGN KEY (original_location_id, user_id) REFERENCES locations(id, user_id) ON DELETE SET NULL (original_location_id);

ALTER TABLE clothing_movements
  ADD CONSTRAINT fk_movements_from_loc_owner
    FOREIGN KEY (from_location_id, user_id) REFERENCES locations(id, user_id) ON DELETE SET NULL (from_location_id),
  ADD CONSTRAINT fk_movements_to_loc_owner
    FOREIGN KEY (to_location_id, user_id) REFERENCES locations(id, user_id) ON DELETE SET NULL (to_location_id),
  ADD CONSTRAINT fk_movements_packing_owner
    FOREIGN KEY (packing_list_id, user_id) REFERENCES packing_lists(id, user_id) ON DELETE SET NULL (packing_list_id);

-- 4. Sync change log lookup index and optimistic version uniqueness
CREATE INDEX IF NOT EXISTS idx_sync_change_log_user_entity_seq
  ON sync_change_log(user_id, entity_type, entity_id, sequence DESC);

ALTER TABLE sync_change_log
  ADD CONSTRAINT uq_sync_change_log_entity_version
    UNIQUE (user_id, entity_type, entity_id, version);

-- 5. Missing B-tree indexes on FK columns for cascade and join performance
CREATE INDEX IF NOT EXISTS idx_packing_items_clothing ON packing_items(clothing_item_id);
CREATE INDEX IF NOT EXISTS idx_outfit_logs_outfit ON outfit_logs(outfit_id);
CREATE INDEX IF NOT EXISTS idx_clothing_movements_item ON clothing_movements(clothing_item_id);
CREATE INDEX IF NOT EXISTS idx_clothing_movements_packing ON clothing_movements(packing_list_id);
CREATE INDEX IF NOT EXISTS idx_clothing_movements_from_loc ON clothing_movements(from_location_id);
CREATE INDEX IF NOT EXISTS idx_clothing_movements_to_loc ON clothing_movements(to_location_id);
CREATE INDEX IF NOT EXISTS idx_clothing_items_primary_media ON clothing_items(primary_media_id);
CREATE INDEX IF NOT EXISTS idx_outfits_reference_media ON outfits(reference_media_id);
CREATE INDEX IF NOT EXISTS idx_avatar_profiles_photo_media ON avatar_profiles(photo_media_id);

-- 6. Prevent concurrent duplicate default seeding per tenant
CREATE UNIQUE INDEX IF NOT EXISTS uq_locations_user_active_name
  ON locations(user_id, LOWER(name)) WHERE deleted_at IS NULL;
CREATE UNIQUE INDEX IF NOT EXISTS uq_categories_user_active_name
  ON categories(user_id, LOWER(name)) WHERE deleted_at IS NULL;
CREATE UNIQUE INDEX IF NOT EXISTS uq_colors_user_active_name
  ON colors(user_id, LOWER(name)) WHERE deleted_at IS NULL;
