# Real Headlines - Project Progress

## Project Overview
A web-based RSS reader that rewrites clickbait headlines using Claude AI. Built with SvelteKit, Supabase, and Tailwind CSS.

## Development Process: Test-Driven Development (TDD)
For all feature development, we follow this process:
1. **Write tests first** - Define expected behavior before implementation
2. **Implement feature** - Write code to pass the tests
3. **Verify against tests** - Run tests to confirm behavior
4. **Update PROGRESS.md** - Document changes and any remaining issues

## Current Status: MVP + Feed Discovery Feature

### Completed Features

#### 1. Project Setup
- [x] SvelteKit 2.x with TypeScript
- [x] Tailwind CSS 4.x for styling
- [x] Supabase project created (`fknsifjvinyccdvadisx`)
- [x] Environment variables configured

#### 2. Database Schema
- [x] `feeds` table with RLS policies
- [x] `articles` table with RLS policies (SELECT, INSERT, UPDATE)
- [x] `user_article_states` table for read/unread tracking
- [x] Proper foreign keys and unique constraints

#### 3. Authentication
- [x] Magic link authentication via Supabase Auth
- [x] Login page with email input
- [x] Loading states during authentication
- [x] Success message after sending magic link
- [x] Auth guards on protected routes
- [x] Sign out functionality

#### 4. Edge Functions (Deployed to Supabase)
- [x] `fetch-feed` (v4) - Fetches and parses RSS/Atom feeds
  - Uses `fast-xml-parser` for Deno compatibility
  - Handles both RSS and Atom formats
  - Inserts articles with upsert (handles duplicates)
- [x] `rewrite-headline` (v2) - Claude AI headline rewriter
  - Maverick "gobbledygook memo" philosophy prompt
  - "Sighted Sub - Sank Same" gold standard for clarity
  - Bans jargon: "amid," "dynamics," "stakeholders," "landscape," etc.
  - Requires `ANTHROPIC_API_KEY` secret to be set

#### 5. UI Components
- [x] Three-panel responsive layout (feeds | articles | reading)
- [x] Mobile single-panel navigation with back buttons
- [x] FeedList component with unread counts
- [x] ArticleList component with refresh functionality
- [x] ReadingView component for article content
- [x] AddFeedModal for adding new feeds
- [x] "Clarified" badge for rewritten headlines
- [x] Mobile header with app name and sign out
- [x] **Dual headline display** - Shows both clarified and original headlines
  - ArticleCard: Clarified headline as primary, original struck-through below
  - ReadingView: Clarified headline prominent, original in bordered box
  - Small checkmark indicator for articles with clarified headlines

#### 6. Core Functionality
- [x] Add feeds by URL
- [x] View all articles or filter by feed
- [x] Mark articles as read automatically when viewed
- [x] Mark articles as unread manually
- [x] Refresh feeds to fetch new articles
- [x] **Automatic headline rewriting**
  - Triggers after feed refresh (fire-and-forget, non-blocking)
  - Lazy rewriting when viewing an article without a clarified headline
- [x] **Star/Save articles**
  - Star button on each article card
  - Star button in reading view header
  - Toggle starred state (stored in `user_article_states.is_starred`)
  - State persists and syncs between list and reading views
- [x] **Keyboard shortcuts**
  - `j` - Next article
  - `k` - Previous article
  - `o` / `Enter` - Open selected article
  - `s` - Star/unstar selected article
  - `r` - Refresh feed
  - `Escape` - Go back / close modals
  - `?` - Show keyboard shortcuts help
  - Shortcuts disabled when typing in input fields

#### 7. Feed Discovery System
- [x] **Public Feed Catalog** - Auto-populated from user-added feeds
  - `feed_catalog` table with subscriber counts
  - Auto-sync triggers when users add/remove feeds
  - Full-text search on title and description
- [x] **Categories & Tags**
  - 8 predefined categories: News, Tech, Science, Culture, Business, Sports, Entertainment, Indie Blogs
  - Flexible tagging system with usage counts
  - Junction tables for many-to-many relationships
- [x] **"Indie Human" Badge** - Detects personal blogs
  - Heuristics scoring: personal domain, single author, update frequency, not major publication
  - Score >= 60 qualifies as indie human
  - Signals stored in JSONB for transparency
- [x] **Discovery UI**
  - `DiscoveryModal` - Full modal with search, filters, and feed grid
  - `FeedDiscoveryCard` - Card with favicon, description, subscriber count, badges
  - `DiscoveryCategoryNav` - Sidebar with Popular, New, Indie, and category filters
  - `SubmitFeedModal` - User feed submissions for review
- [x] **Edge Functions**
  - `get-discovery-feeds` - Query with filters for category, search, indie, sorting
  - `submit-feed` - Validates RSS/Atom URL and creates submission
  - `analyze-feed-indie` - Runs indie human heuristics on feeds
- [x] **One-click Subscribe** - Subscribe directly from discovery modal

#### 8. Testing
- [x] Playwright E2E tests
- [x] Auth tests: login flow, loading states, success messages
- [x] Desktop layout tests: panels, modals, article display
- [x] Mobile layout tests: navigation, responsive behavior
- [x] Mock authenticated user setup for testing
- [x] Headline display tests (`tests/headline-display.spec.ts`)
  - ArticleCard dual headline display
  - ReadingView dual headline display
  - Clarified indicator visibility
- [x] Star/save tests (`tests/star-save.spec.ts`)
  - Star button visibility in article cards and reading view
  - Toggle starred state on click
  - State persists when opening article in reading view
- [x] Keyboard shortcuts tests (`tests/keyboard-shortcuts.spec.ts`)
  - j/k navigation between articles
  - o/Enter to open selected article
  - s to toggle star
  - r to refresh
  - ? to show help modal
  - Escape to close help modal
  - Shortcuts disabled in input fields
- [x] Feed discovery tests (`tests/discovery.spec.ts`)
  - Discovery modal open/close
  - Category navigation and filtering
  - Search with debounce
  - Indie Blogs filter
  - Submit feed modal
  - Subscribe button states
  - Empty state display

### Known Issues / Not Yet Implemented

#### Quality Improvements Needed
1. **Headline rewrite quality** - Rewrites aren't always obviously better than originals
   - Many headlines are already clear and don't need rewriting
   - Need smarter detection of actual clickbait vs. normal headlines
   - Prompt may need refinement with more specific examples
   - Consider only rewriting headlines that score above a "clickbait threshold"

#### Technical Debt
1. **Local file out of sync**
   - `/supabase/functions/fetch-feed/index.ts` local file still has old DOMParser code
   - Deployed version (v4) uses fast-xml-parser correctly
   - Should sync local file with deployed version

#### Future Enhancements (from original plan)
- [ ] Offline support with Dexie.js (IndexedDB caching)
- [ ] Real-time updates for new articles
- [ ] Folders/categories for organizing feeds
- [x] Star/save articles for later
- [ ] Search across all articles
- [ ] OPML import/export
- [x] Keyboard shortcuts
- [ ] PWA install prompt
- [ ] Background sync for feed refresh
- [ ] Starred articles view (filter to show only starred)
- [x] Feed discovery system
- [ ] Admin dashboard for feed submission review
- [ ] Auto-categorization of feeds using AI
- [ ] Feed recommendations based on subscriptions

### Technical Details

#### Supabase Project
- **Project ID**: `fknsifjvinyccdvadisx`
- **URL**: `https://fknsifjvinyccdvadisx.supabase.co`
- **Region**: (check dashboard)

#### Database Tables
```sql
-- Core Tables
-- feeds: User's RSS feed subscriptions
-- articles: Parsed articles from feeds
-- user_article_states: Read/unread/starred state per user per article

-- Feed Discovery Tables (added 2026-02-02)
-- feed_catalog: Public directory of all feeds with subscriber counts
-- feed_categories: Predefined categories (News, Tech, Science, etc.)
-- feed_tags: Flexible tagging system
-- feed_catalog_categories: Junction table for feed-category relationships
-- feed_catalog_tags: Junction table for feed-tag relationships
-- feed_submissions: User-submitted feeds pending review
```

#### Edge Functions
| Function | Version | Status | Description |
|----------|---------|--------|-------------|
| fetch-feed | v6 | Active | Fetch and parse RSS/Atom feeds |
| rewrite-headline | v7 | Active | Claude AI headline rewriter |
| get-discovery-feeds | v1 | Active | Query feed catalog with filters |
| submit-feed | v1 | Active | User feed submissions |
| analyze-feed-indie | v1 | Active | Indie Human detection heuristics |

#### Key Files
- `/src/routes/+page.svelte` - Main app page
- `/src/routes/auth/login/+page.svelte` - Login page
- `/src/lib/components/` - UI components
  - `DiscoveryModal.svelte` - Feed discovery modal
  - `FeedDiscoveryCard.svelte` - Discovery feed card
  - `DiscoveryCategoryNav.svelte` - Category navigation
  - `SubmitFeedModal.svelte` - Feed submission form
- `/src/lib/supabase.ts` - Supabase client and types
- `/src/lib/stores/auth.ts` - Auth state management
- `/supabase/functions/` - Edge functions
- `/supabase/migrations/` - Database migrations
- `/tests/` - Playwright E2E tests (59 tests)

### Running the Project

```bash
# Install dependencies
npm install

# Start dev server
npm run dev

# Run tests
npm test

# Run tests with UI
npm run test:ui
```

### Environment Variables Required
```
PUBLIC_SUPABASE_URL=https://fknsifjvinyccdvadisx.supabase.co
PUBLIC_SUPABASE_ANON_KEY=<anon-key>
```

### Feed Catalog Seeded
The feed discovery catalog has been seeded with **500 popular feeds** across all categories:
- **104 Indie Blogs** - Personal blogs by individual writers (Julia Evans, Dan Luu, Paul Graham, etc.)
- **396 Publication/Organization Feeds** - Major outlets across News, Tech, Science, Culture, Business, Sports, Entertainment

Top feeds by subscriber count include: Hacker News, TechCrunch, Nature, GitHub Blog, The Verge, NASA, ESPN, WIRED, and Daring Fireball.

### Next Session TODO
1. **Test feed discovery in production** - Verify the discovery flow works end-to-end
   - Test subscribe from discovery modal
   - Verify subscriber counts update correctly
2. **Admin dashboard for feed submissions** - Review and approve user-submitted feeds
3. **Auto-run indie analysis** - Call `analyze-feed-indie` when feeds are added to catalog
4. **Improve rewrite quality** - Current rewrites aren't obviously better in many cases
5. Add error handling for failed feed fetches in UI
6. **Assign categories to seeded feeds** - Currently feeds are in catalog but not linked to categories

### Future: "What It Means" Context Feature
Groundwork for a future enhancement:
- Add `context_summary TEXT` column to articles table
- Create `generate-context` edge function
- Add collapsible "What this means" section in ReadingView
- Explain why the headline matters, who's affected, etc.

---
Last Updated: 2026-02-02
