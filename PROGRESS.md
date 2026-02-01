# Real Headlines - Project Progress

## Project Overview
A web-based RSS reader that rewrites clickbait headlines using Claude AI. Built with SvelteKit, Supabase, and Tailwind CSS.

## Current Status: MVP Functional (with minor issues)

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
- [x] `rewrite-headline` (v1) - Placeholder for Claude API integration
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

#### 6. Core Functionality
- [x] Add feeds by URL
- [x] View all articles or filter by feed
- [x] Mark articles as read automatically when viewed
- [x] Mark articles as unread manually
- [x] Refresh feeds to fetch new articles

#### 7. Testing
- [x] Playwright E2E tests (24 tests passing)
- [x] Auth tests: login flow, loading states, success messages
- [x] Desktop layout tests: panels, modals, article display
- [x] Mobile layout tests: navigation, responsive behavior
- [x] Mock authenticated user setup for testing

### Known Issues / Not Yet Implemented

#### Immediate Fixes Needed
1. **Headline Rewriting Not Active**
   - The `rewrite-headline` Edge Function is deployed but needs `ANTHROPIC_API_KEY` secret
   - Set via: `supabase secrets set ANTHROPIC_API_KEY=sk-ant-...`

2. **Local file out of sync**
   - `/supabase/functions/fetch-feed/index.ts` local file still has old DOMParser code
   - Deployed version (v4) uses fast-xml-parser correctly
   - Should sync local file with deployed version

#### Future Enhancements (from original plan)
- [ ] Offline support with Dexie.js (IndexedDB caching)
- [ ] Real-time updates for new articles
- [ ] Folders/categories for organizing feeds
- [ ] Star/save articles for later
- [ ] Search across all articles
- [ ] OPML import/export
- [ ] Keyboard shortcuts
- [ ] PWA install prompt
- [ ] Background sync for feed refresh

### Technical Details

#### Supabase Project
- **Project ID**: `fknsifjvinyccdvadisx`
- **URL**: `https://fknsifjvinyccdvadisx.supabase.co`
- **Region**: (check dashboard)

#### Database Tables
```sql
-- feeds: User's RSS feed subscriptions
-- articles: Parsed articles from feeds
-- user_article_states: Read/unread state per user per article
```

#### Edge Functions
| Function | Version | Status | JWT Verify |
|----------|---------|--------|------------|
| fetch-feed | v4 | Active | Disabled |
| rewrite-headline | v1 | Active | Disabled |

#### Key Files
- `/src/routes/+page.svelte` - Main app page
- `/src/routes/auth/login/+page.svelte` - Login page
- `/src/lib/components/` - UI components
- `/src/lib/supabase.ts` - Supabase client and types
- `/src/lib/stores/auth.ts` - Auth state management
- `/tests/` - Playwright E2E tests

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

### Next Session TODO
1. Set `ANTHROPIC_API_KEY` secret in Supabase for headline rewriting
2. Sync local Edge Function files with deployed versions
3. Test headline rewriting end-to-end
4. Consider adding Dexie.js for offline support
5. Add error handling for failed feed fetches in UI

---
Last Updated: 2025-01-31
