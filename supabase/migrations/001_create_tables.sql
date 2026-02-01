-- Feeds table
CREATE TABLE feeds (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  url TEXT NOT NULL,
  title TEXT,
  description TEXT,
  site_url TEXT,
  last_fetched_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT now(),
  UNIQUE(user_id, url)
);

-- Articles table
CREATE TABLE articles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  feed_id UUID REFERENCES feeds(id) ON DELETE CASCADE,
  guid TEXT NOT NULL,
  original_title TEXT NOT NULL,
  rewritten_title TEXT,
  link TEXT NOT NULL,
  content TEXT,
  summary TEXT,
  author TEXT,
  published_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT now(),
  UNIQUE(feed_id, guid)
);

-- User article states (read/unread)
CREATE TABLE user_article_states (
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  article_id UUID REFERENCES articles(id) ON DELETE CASCADE,
  is_read BOOLEAN DEFAULT false,
  read_at TIMESTAMPTZ,
  PRIMARY KEY (user_id, article_id)
);

-- Indexes for performance
CREATE INDEX idx_feeds_user_id ON feeds(user_id);
CREATE INDEX idx_articles_feed_id ON articles(feed_id);
CREATE INDEX idx_articles_published_at ON articles(published_at DESC);
CREATE INDEX idx_user_article_states_user_id ON user_article_states(user_id);

-- Enable Row Level Security
ALTER TABLE feeds ENABLE ROW LEVEL SECURITY;
ALTER TABLE articles ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_article_states ENABLE ROW LEVEL SECURITY;

-- RLS Policies for feeds
CREATE POLICY "Users can view their own feeds"
  ON feeds FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own feeds"
  ON feeds FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own feeds"
  ON feeds FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own feeds"
  ON feeds FOR DELETE
  USING (auth.uid() = user_id);

-- RLS Policies for articles (users can view articles from their feeds)
CREATE POLICY "Users can view articles from their feeds"
  ON articles FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM feeds
      WHERE feeds.id = articles.feed_id
      AND feeds.user_id = auth.uid()
    )
  );

-- RLS Policies for user_article_states
CREATE POLICY "Users can view their own article states"
  ON user_article_states FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own article states"
  ON user_article_states FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own article states"
  ON user_article_states FOR UPDATE
  USING (auth.uid() = user_id);
