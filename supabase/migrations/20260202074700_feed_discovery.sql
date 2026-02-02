-- Feed Discovery Feature Migration
-- Creates tables for feed catalog, categories, tags, and user submissions

-- 1. Feed Catalog - Public directory of all feeds
CREATE TABLE feed_catalog (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  url TEXT UNIQUE NOT NULL,
  title TEXT,
  description TEXT,
  site_url TEXT,
  favicon_url TEXT,
  subscriber_count INT DEFAULT 0,
  is_indie_human BOOLEAN DEFAULT FALSE,
  indie_human_signals JSONB,
  last_fetched_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Feed Categories - Predefined categories
CREATE TABLE feed_categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  slug TEXT UNIQUE NOT NULL,
  description TEXT,
  icon TEXT,
  display_order INT DEFAULT 0
);

-- 3. Feed Tags - Flexible tagging
CREATE TABLE feed_tags (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT UNIQUE NOT NULL,
  slug TEXT UNIQUE NOT NULL,
  usage_count INT DEFAULT 0
);

-- 4. Junction table: Feed Catalog <-> Categories
CREATE TABLE feed_catalog_categories (
  feed_catalog_id UUID REFERENCES feed_catalog(id) ON DELETE CASCADE,
  category_id UUID REFERENCES feed_categories(id) ON DELETE CASCADE,
  PRIMARY KEY (feed_catalog_id, category_id)
);

-- 5. Junction table: Feed Catalog <-> Tags
CREATE TABLE feed_catalog_tags (
  feed_catalog_id UUID REFERENCES feed_catalog(id) ON DELETE CASCADE,
  tag_id UUID REFERENCES feed_tags(id) ON DELETE CASCADE,
  PRIMARY KEY (feed_catalog_id, tag_id)
);

-- 6. Feed Submissions - User submissions for review
CREATE TABLE feed_submissions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  url TEXT NOT NULL,
  submitted_by UUID REFERENCES auth.users(id),
  submitter_email TEXT,
  submitter_note TEXT,
  suggested_category TEXT,
  status TEXT DEFAULT 'pending',
  reviewed_at TIMESTAMPTZ,
  reviewer_note TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Add is_starred column to user_article_states if not exists
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_name = 'user_article_states' AND column_name = 'is_starred'
  ) THEN
    ALTER TABLE user_article_states ADD COLUMN is_starred BOOLEAN DEFAULT FALSE;
  END IF;
END $$;

-- Indexes for performance
CREATE INDEX idx_feed_catalog_subscriber_count ON feed_catalog(subscriber_count DESC);
CREATE INDEX idx_feed_catalog_is_indie_human ON feed_catalog(is_indie_human);
CREATE INDEX idx_feed_catalog_created_at ON feed_catalog(created_at DESC);
CREATE INDEX idx_feed_catalog_url ON feed_catalog(url);
CREATE INDEX idx_feed_categories_slug ON feed_categories(slug);
CREATE INDEX idx_feed_tags_slug ON feed_tags(slug);
CREATE INDEX idx_feed_submissions_status ON feed_submissions(status);
CREATE INDEX idx_feed_submissions_submitted_by ON feed_submissions(submitted_by);

-- Full-text search index on feed_catalog
CREATE INDEX idx_feed_catalog_search ON feed_catalog
  USING gin(to_tsvector('english', COALESCE(title, '') || ' ' || COALESCE(description, '')));

-- Seed initial categories
INSERT INTO feed_categories (name, slug, description, icon, display_order) VALUES
  ('News', 'news', 'Breaking news and current events', '📰', 1),
  ('Tech', 'tech', 'Technology, programming, and startups', '💻', 2),
  ('Science', 'science', 'Science, research, and discoveries', '🔬', 3),
  ('Culture', 'culture', 'Arts, entertainment, and lifestyle', '🎭', 4),
  ('Business', 'business', 'Business, finance, and economics', '📈', 5),
  ('Sports', 'sports', 'Sports news and analysis', '⚽', 6),
  ('Entertainment', 'entertainment', 'Movies, TV, music, and games', '🎬', 7),
  ('Indie Blogs', 'indie-blogs', 'Personal blogs by independent writers', '👤', 8);

-- Trigger function: Auto-sync feeds to catalog when user adds a feed
CREATE OR REPLACE FUNCTION sync_feed_to_catalog()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO feed_catalog (url, title, description, site_url, subscriber_count)
  VALUES (NEW.url, NEW.title, NEW.description, NEW.site_url, 1)
  ON CONFLICT (url) DO UPDATE SET
    subscriber_count = feed_catalog.subscriber_count + 1,
    title = COALESCE(NULLIF(EXCLUDED.title, ''), feed_catalog.title),
    description = COALESCE(NULLIF(EXCLUDED.description, ''), feed_catalog.description),
    site_url = COALESCE(NULLIF(EXCLUDED.site_url, ''), feed_catalog.site_url),
    updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger: On feed added
CREATE TRIGGER on_feed_added
AFTER INSERT ON feeds
FOR EACH ROW EXECUTE FUNCTION sync_feed_to_catalog();

-- Trigger function: Decrement subscriber count when feed is removed
CREATE OR REPLACE FUNCTION unsync_feed_from_catalog()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE feed_catalog
  SET subscriber_count = GREATEST(0, subscriber_count - 1),
      updated_at = NOW()
  WHERE url = OLD.url;
  RETURN OLD;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger: On feed removed
CREATE TRIGGER on_feed_removed
AFTER DELETE ON feeds
FOR EACH ROW EXECUTE FUNCTION unsync_feed_from_catalog();

-- Trigger function: Update updated_at timestamp
CREATE OR REPLACE FUNCTION update_feed_catalog_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger: Auto-update updated_at on feed_catalog
CREATE TRIGGER feed_catalog_updated_at
BEFORE UPDATE ON feed_catalog
FOR EACH ROW EXECUTE FUNCTION update_feed_catalog_updated_at();

-- Enable Row Level Security
ALTER TABLE feed_catalog ENABLE ROW LEVEL SECURITY;
ALTER TABLE feed_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE feed_tags ENABLE ROW LEVEL SECURITY;
ALTER TABLE feed_catalog_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE feed_catalog_tags ENABLE ROW LEVEL SECURITY;
ALTER TABLE feed_submissions ENABLE ROW LEVEL SECURITY;

-- RLS Policies for feed_catalog (public read)
CREATE POLICY "Public can read feed catalog"
  ON feed_catalog FOR SELECT
  USING (true);

-- RLS Policies for feed_categories (public read)
CREATE POLICY "Public can read categories"
  ON feed_categories FOR SELECT
  USING (true);

-- RLS Policies for feed_tags (public read)
CREATE POLICY "Public can read tags"
  ON feed_tags FOR SELECT
  USING (true);

-- RLS Policies for feed_catalog_categories (public read)
CREATE POLICY "Public can read feed catalog categories"
  ON feed_catalog_categories FOR SELECT
  USING (true);

-- RLS Policies for feed_catalog_tags (public read)
CREATE POLICY "Public can read feed catalog tags"
  ON feed_catalog_tags FOR SELECT
  USING (true);

-- RLS Policies for feed_submissions
CREATE POLICY "Users can submit feeds"
  ON feed_submissions FOR INSERT
  WITH CHECK (auth.uid() = submitted_by);

CREATE POLICY "Users can view their own submissions"
  ON feed_submissions FOR SELECT
  USING (auth.uid() = submitted_by);
