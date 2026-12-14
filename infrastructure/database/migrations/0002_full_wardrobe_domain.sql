-- 0002_full_wardrobe_domain.sql
-- My Wardrobe — Sprints 1–6 Complete Multi-Tenant Domain Schema + Composite Ownership FKs (DEFECT-C2)

-- 1. Upgrade Sprint 0 tables with composite (id, user_id) uniqueness and Sprint 1 fields
ALTER TABLE locations ADD CONSTRAINT uq_locations_id_user UNIQUE (id, user_id);
ALTER TABLE categories ADD CONSTRAINT uq_categories_id_user UNIQUE (id, user_id);
ALTER TABLE colors ADD CONSTRAINT uq_colors_id_user UNIQUE (id, user_id);
ALTER TABLE clothing_items ADD CONSTRAINT uq_clothing_items_id_user UNIQUE (id, user_id);

ALTER TABLE clothing_items ADD COLUMN IF NOT EXISTS status TEXT NOT NULL DEFAULT 'available';
ALTER TABLE clothing_items ADD COLUMN IF NOT EXISTS primary_media_id UUID;

ALTER TABLE media_assets ADD COLUMN IF NOT EXISTS sort_order INTEGER NOT NULL DEFAULT 0;
ALTER TABLE media_assets ADD COLUMN IF NOT EXISTS is_primary BOOLEAN NOT NULL DEFAULT FALSE;

-- Composite multi-tenant FKs ensuring User A cannot reference User B's categories/locations/colors/items
ALTER TABLE clothing_items
  ADD CONSTRAINT fk_clothing_items_category_owner
    FOREIGN KEY (category_id, user_id) REFERENCES categories(id, user_id),
  ADD CONSTRAINT fk_clothing_items_location_owner
    FOREIGN KEY (location_id, user_id) REFERENCES locations(id, user_id),
  ADD CONSTRAINT fk_clothing_items_color_owner
    FOREIGN KEY (primary_color_id, user_id) REFERENCES colors(id, user_id);

ALTER TABLE media_assets
  ADD CONSTRAINT fk_media_assets_item_owner
    FOREIGN KEY (item_id, user_id) REFERENCES clothing_items(id, user_id);

CREATE INDEX IF NOT EXISTS idx_clothing_items_user_status ON clothing_items(user_id, status);
CREATE INDEX IF NOT EXISTS idx_clothing_items_user_color ON clothing_items(user_id, primary_color_id);

-- 2. Sprint 2 — Outfit Management (many-to-many items + wear calendar/history)
CREATE TABLE IF NOT EXISTS outfits (
  id UUID PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  notes TEXT,
  occasion TEXT,
  reference_media_id UUID REFERENCES media_assets(id) ON DELETE SET NULL,
  is_favorite BOOLEAN NOT NULL DEFAULT FALSE,
  wear_count INTEGER NOT NULL DEFAULT 0,
  last_worn_at TIMESTAMPTZ,
  version INTEGER NOT NULL DEFAULT 1,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at TIMESTAMPTZ,
  CONSTRAINT uq_outfits_id_user UNIQUE (id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_outfits_user_id ON outfits(user_id);

CREATE TABLE IF NOT EXISTS outfit_items (
  id UUID PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  outfit_id UUID NOT NULL,
  clothing_item_id UUID NOT NULL,
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_outfit_items_pair UNIQUE (outfit_id, clothing_item_id),
  CONSTRAINT fk_outfit_items_outfit_owner
    FOREIGN KEY (outfit_id, user_id) REFERENCES outfits(id, user_id) ON DELETE CASCADE,
  CONSTRAINT fk_outfit_items_clothing_owner
    FOREIGN KEY (clothing_item_id, user_id) REFERENCES clothing_items(id, user_id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_outfit_items_outfit ON outfit_items(outfit_id);
CREATE INDEX IF NOT EXISTS idx_outfit_items_item ON outfit_items(clothing_item_id);

CREATE TABLE IF NOT EXISTS outfit_logs (
  id UUID PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  outfit_id UUID NOT NULL,
  worn_date DATE NOT NULL,
  notes TEXT,
  weather_summary TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT fk_outfit_logs_outfit_owner
    FOREIGN KEY (outfit_id, user_id) REFERENCES outfits(id, user_id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_outfit_logs_user_date ON outfit_logs(user_id, worn_date DESC);

-- 3. Sprint 3 — AI Stylist Usage Monitoring & Chat History (zero PII/photos stored)
CREATE TABLE IF NOT EXISTS ai_usage_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  endpoint TEXT NOT NULL,
  model TEXT NOT NULL,
  prompt_tokens INTEGER NOT NULL DEFAULT 0,
  output_tokens INTEGER NOT NULL DEFAULT 0,
  estimated_cost_usd NUMERIC(10, 6) NOT NULL DEFAULT 0,
  status TEXT NOT NULL,
  latency_ms INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_ai_usage_logs_user_created ON ai_usage_logs(user_id, created_at DESC);

CREATE TABLE IF NOT EXISTS ai_chat_messages (
  id UUID PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  session_id TEXT NOT NULL,
  role TEXT NOT NULL,
  content TEXT NOT NULL,
  recommended_item_ids JSONB NOT NULL DEFAULT '[]'::jsonb,
  source TEXT NOT NULL DEFAULT 'gemini',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_ai_chat_messages_user_session ON ai_chat_messages(user_id, session_id, created_at ASC);

-- 4. Sprint 4 — 3D Avatar Configuration & Explicit Photo Consent
CREATE TABLE IF NOT EXISTS avatar_profiles (
  id UUID PRIMARY KEY,
  user_id UUID NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  mode TEXT NOT NULL DEFAULT 'preset',
  preset_id TEXT NOT NULL DEFAULT 'minimal_neutral_01',
  model_asset_path TEXT NOT NULL DEFAULT 'assets/models/avatar_minimal_v1.glb',
  skin_tone_hex TEXT NOT NULL DEFAULT '#D8B49A',
  hair_style TEXT NOT NULL DEFAULT 'short_clean',
  hair_color_hex TEXT NOT NULL DEFAULT '#1E1D1B',
  height_cm INTEGER NOT NULL DEFAULT 170,
  weight_kg INTEGER NOT NULL DEFAULT 65,
  photo_media_id UUID REFERENCES media_assets(id) ON DELETE SET NULL,
  photo_consent_granted BOOLEAN NOT NULL DEFAULT FALSE,
  photo_consent_at TIMESTAMPTZ,
  retention_days INTEGER NOT NULL DEFAULT 30,
  animation_enabled BOOLEAN NOT NULL DEFAULT TRUE,
  version INTEGER NOT NULL DEFAULT 1,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at TIMESTAMPTZ
);

-- 5. Sprint 5 — Packing Lists & Mess/Rumah Clothing Movement
CREATE TABLE IF NOT EXISTS packing_lists (
  id UUID PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  destination TEXT,
  origin_location_id UUID,
  destination_location_id UUID,
  start_date DATE,
  end_date DATE,
  status TEXT NOT NULL DEFAULT 'active',
  notes TEXT,
  version INTEGER NOT NULL DEFAULT 1,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at TIMESTAMPTZ,
  CONSTRAINT uq_packing_lists_id_user UNIQUE (id, user_id),
  CONSTRAINT fk_packing_origin_owner
    FOREIGN KEY (origin_location_id, user_id) REFERENCES locations(id, user_id),
  CONSTRAINT fk_packing_dest_owner
    FOREIGN KEY (destination_location_id, user_id) REFERENCES locations(id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_packing_lists_user_id ON packing_lists(user_id);

CREATE TABLE IF NOT EXISTS packing_items (
  id UUID PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  packing_list_id UUID NOT NULL,
  clothing_item_id UUID NOT NULL,
  is_packed BOOLEAN NOT NULL DEFAULT FALSE,
  packed_at TIMESTAMPTZ,
  original_location_id UUID,
  returned_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_packing_items_pair UNIQUE (packing_list_id, clothing_item_id),
  CONSTRAINT fk_packing_items_list_owner
    FOREIGN KEY (packing_list_id, user_id) REFERENCES packing_lists(id, user_id) ON DELETE CASCADE,
  CONSTRAINT fk_packing_items_clothing_owner
    FOREIGN KEY (clothing_item_id, user_id) REFERENCES clothing_items(id, user_id) ON DELETE CASCADE,
  CONSTRAINT fk_packing_items_orig_loc_owner
    FOREIGN KEY (original_location_id, user_id) REFERENCES locations(id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_packing_items_list ON packing_items(packing_list_id);

CREATE TABLE IF NOT EXISTS clothing_movements (
  id UUID PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  clothing_item_id UUID NOT NULL,
  from_location_id UUID,
  to_location_id UUID,
  packing_list_id UUID,
  reason TEXT,
  moved_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT fk_movements_clothing_owner
    FOREIGN KEY (clothing_item_id, user_id) REFERENCES clothing_items(id, user_id) ON DELETE CASCADE,
  CONSTRAINT fk_movements_from_loc_owner
    FOREIGN KEY (from_location_id, user_id) REFERENCES locations(id, user_id),
  CONSTRAINT fk_movements_to_loc_owner
    FOREIGN KEY (to_location_id, user_id) REFERENCES locations(id, user_id),
  CONSTRAINT fk_movements_packing_owner
    FOREIGN KEY (packing_list_id, user_id) REFERENCES packing_lists(id, user_id) ON DELETE SET NULL
);

CREATE INDEX IF NOT EXISTS idx_clothing_movements_user_moved ON clothing_movements(user_id, moved_at DESC);

-- 6. Sprint 6 — Account Preferences, Consent & Deletion Workflow
CREATE TABLE IF NOT EXISTS user_preferences (
  user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  theme_mode TEXT NOT NULL DEFAULT 'dark',
  ai_enabled BOOLEAN NOT NULL DEFAULT TRUE,
  ai_send_photo_consent BOOLEAN NOT NULL DEFAULT FALSE,
  ai_weather_enabled BOOLEAN NOT NULL DEFAULT TRUE,
  notifications_enabled BOOLEAN NOT NULL DEFAULT TRUE,
  onboarding_completed BOOLEAN NOT NULL DEFAULT FALSE,
  privacy_policy_version TEXT NOT NULL DEFAULT '1.0.0',
  tos_version TEXT NOT NULL DEFAULT '1.0.0',
  consent_updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS account_deletion_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  status TEXT NOT NULL DEFAULT 'scheduled',
  reason TEXT,
  requested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  scheduled_purge_at TIMESTAMPTZ NOT NULL,
  completed_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_account_deletion_user ON account_deletion_requests(user_id, requested_at DESC);
