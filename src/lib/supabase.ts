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
}

// Extended article type with read state
export interface ArticleWithState extends Article {
	is_read: boolean;
	feed_title?: string;
}

export interface FeedWithUnreadCount extends Feed {
	unread_count: number;
}
