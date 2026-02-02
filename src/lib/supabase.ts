import { createClient } from '@supabase/supabase-js';
import { PUBLIC_SUPABASE_URL, PUBLIC_SUPABASE_ANON_KEY } from '$env/static/public';

export const supabase = createClient(PUBLIC_SUPABASE_URL, PUBLIC_SUPABASE_ANON_KEY);

// Types for our database tables
export interface Feed {
	id: string;
	user_id: string;
	url: string;
	title: string | null;
	description: string | null;
	site_url: string | null;
	last_fetched_at: string | null;
	created_at: string;
}

export interface Article {
	id: string;
	feed_id: string;
	guid: string;
	original_title: string;
	rewritten_title: string | null;
	link: string;
	content: string | null;
	summary: string | null;
	author: string | null;
	published_at: string | null;
	created_at: string;
}

export interface UserArticleState {
	user_id: string;
	article_id: string;
	is_read: boolean;
	read_at: string | null;
	is_starred: boolean;
}

// Extended article type with read state
export interface ArticleWithState extends Article {
	is_read: boolean;
	is_starred: boolean;
	feed_title?: string;
}

export interface FeedWithUnreadCount extends Feed {
	unread_count: number;
}

// Feed Discovery Types
export interface FeedCatalog {
	id: string;
	url: string;
	title: string | null;
	description: string | null;
	site_url: string | null;
	favicon_url: string | null;
	subscriber_count: number;
	is_indie_human: boolean;
	indie_human_signals: IndieHumanSignals | null;
	last_fetched_at: string | null;
	created_at: string;
	updated_at: string;
}

export interface IndieHumanSignals {
	score: number;
	personal_domain: boolean;
	single_author: boolean;
	update_frequency_ok: boolean;
	not_major_publication: boolean;
	small_site_indicators: boolean;
}

export interface FeedCategory {
	id: string;
	name: string;
	slug: string;
	description: string | null;
	icon: string | null;
	display_order: number;
}

export interface FeedTag {
	id: string;
	name: string;
	slug: string;
	usage_count: number;
}

export interface DiscoveryFeed extends FeedCatalog {
	categories: FeedCategory[];
	tags: FeedTag[];
	is_subscribed: boolean;
}

export interface FeedSubmission {
	id: string;
	url: string;
	submitted_by: string | null;
	submitter_email: string | null;
	submitter_note: string | null;
	suggested_category: string | null;
	status: 'pending' | 'approved' | 'rejected';
	reviewed_at: string | null;
	reviewer_note: string | null;
	created_at: string;
}
