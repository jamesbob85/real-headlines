import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

interface DiscoveryFeed {
  id: string;
  url: string;
  title: string | null;
  description: string | null;
  site_url: string | null;
  favicon_url: string | null;
  subscriber_count: number;
  is_indie_human: boolean;
  indie_human_signals: any;
  last_fetched_at: string | null;
  created_at: string;
  updated_at: string;
  categories: Array<{ id: string; name: string; slug: string; icon: string | null }>;
  tags: Array<{ id: string; name: string; slug: string }>;
  is_subscribed: boolean;
}

Deno.serve(async (req: Request) => {
  // Handle CORS preflight
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    // Create Supabase client
    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const supabaseKey = Deno.env.get("SUPABASE_ANON_KEY")!;

    // Get authorization header (optional for discovery)
    const authHeader = req.headers.get("Authorization");
    const supabase = createClient(supabaseUrl, supabaseKey, {
      global: { headers: authHeader ? { Authorization: authHeader } : {} },
    });

    // Get user if authenticated
    let userId: string | null = null;
    if (authHeader) {
      const { data: { user } } = await supabase.auth.getUser();
      userId = user?.id || null;
    }

    // Parse query parameters
    const url = new URL(req.url);
    const search = url.searchParams.get("search");
    const categoryId = url.searchParams.get("category");
    const tagSlug = url.searchParams.get("tag");
    const sort = url.searchParams.get("sort") || "popular";
    const indie = url.searchParams.get("indie") === "true";
    const limit = Math.min(parseInt(url.searchParams.get("limit") || "50"), 100);
    const offset = parseInt(url.searchParams.get("offset") || "0");

    // Build query
    let query = supabase
      .from("feed_catalog")
      .select(`
        id,
        url,
        title,
        description,
        site_url,
        favicon_url,
        subscriber_count,
        is_indie_human,
        indie_human_signals,
        last_fetched_at,
        created_at,
        updated_at
      `)
      .gt("subscriber_count", 0); // Only show feeds with at least 1 subscriber

    // Apply filters
    if (search) {
      query = query.or(`title.ilike.%${search}%,description.ilike.%${search}%`);
    }

    if (indie) {
      query = query.eq("is_indie_human", true);
    }

    // Apply sorting
    if (sort === "new") {
      query = query.order("created_at", { ascending: false });
    } else {
      // Default to popular
      query = query.order("subscriber_count", { ascending: false });
    }

    // Apply pagination
    query = query.range(offset, offset + limit - 1);

    const { data: feedsData, error: feedsError } = await query;

    if (feedsError) {
      console.error("Error fetching feeds:", feedsError);
      return new Response(
        JSON.stringify({ error: "Failed to fetch feeds", message: feedsError.message }),
        { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Get feed IDs for category/tag filtering
    const feedIds = feedsData?.map(f => f.id) || [];

    // Filter by category if specified
    let filteredFeedIds = feedIds;
    if (categoryId && feedIds.length > 0) {
      const { data: categoryFeeds } = await supabase
        .from("feed_catalog_categories")
        .select("feed_catalog_id")
        .eq("category_id", categoryId)
        .in("feed_catalog_id", feedIds);

      filteredFeedIds = categoryFeeds?.map(cf => cf.feed_catalog_id) || [];
    }

    // Filter by tag if specified
    if (tagSlug && filteredFeedIds.length > 0) {
      // First get tag ID
      const { data: tagData } = await supabase
        .from("feed_tags")
        .select("id")
        .eq("slug", tagSlug)
        .single();

      if (tagData) {
        const { data: tagFeeds } = await supabase
          .from("feed_catalog_tags")
          .select("feed_catalog_id")
          .eq("tag_id", tagData.id)
          .in("feed_catalog_id", filteredFeedIds);

        filteredFeedIds = tagFeeds?.map(tf => tf.feed_catalog_id) || [];
      }
    }

    // Get categories for each feed
    const { data: feedCategories } = await supabase
      .from("feed_catalog_categories")
      .select(`
        feed_catalog_id,
        feed_categories (
          id,
          name,
          slug,
          icon
        )
      `)
      .in("feed_catalog_id", feedIds);

    // Get tags for each feed
    const { data: feedTags } = await supabase
      .from("feed_catalog_tags")
      .select(`
        feed_catalog_id,
        feed_tags (
          id,
          name,
          slug
        )
      `)
      .in("feed_catalog_id", feedIds);

    // Get user's subscriptions if authenticated
    let userFeedUrls: Set<string> = new Set();
    if (userId) {
      const { data: userFeeds } = await supabase
        .from("feeds")
        .select("url")
        .eq("user_id", userId);

      userFeedUrls = new Set(userFeeds?.map(f => f.url) || []);
    }

    // Build category and tag maps
    const categoryMap = new Map<string, Array<{ id: string; name: string; slug: string; icon: string | null }>>();
    feedCategories?.forEach(fc => {
      if (!categoryMap.has(fc.feed_catalog_id)) {
        categoryMap.set(fc.feed_catalog_id, []);
      }
      if (fc.feed_categories) {
        categoryMap.get(fc.feed_catalog_id)!.push(fc.feed_categories as any);
      }
    });

    const tagMap = new Map<string, Array<{ id: string; name: string; slug: string }>>();
    feedTags?.forEach(ft => {
      if (!tagMap.has(ft.feed_catalog_id)) {
        tagMap.set(ft.feed_catalog_id, []);
      }
      if (ft.feed_tags) {
        tagMap.get(ft.feed_catalog_id)!.push(ft.feed_tags as any);
      }
    });

    // Build response
    const feeds: DiscoveryFeed[] = (feedsData || [])
      .filter(feed => filteredFeedIds.includes(feed.id))
      .map(feed => ({
        ...feed,
        categories: categoryMap.get(feed.id) || [],
        tags: tagMap.get(feed.id) || [],
        is_subscribed: userFeedUrls.has(feed.url),
      }));

    return new Response(
      JSON.stringify({ feeds, total: feeds.length }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  } catch (error) {
    console.error("Error:", error);
    return new Response(
      JSON.stringify({ error: "Internal error", message: error instanceof Error ? error.message : "Unknown error" }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});
