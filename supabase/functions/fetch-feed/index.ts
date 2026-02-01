import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { XMLParser } from "https://esm.sh/fast-xml-parser@4.3.2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

interface FeedItem {
  guid: string;
  title: string;
  link: string;
  content?: string;
  summary?: string;
  author?: string;
  pubDate?: string;
}

interface ParsedFeed {
  title: string;
  description?: string;
  link?: string;
  items: FeedItem[];
}

function getTextContent(value: any): string {
  if (!value) return "";
  if (typeof value === "string") return value.trim();
  if (typeof value === "object" && "#text" in value) return String(value["#text"]).trim();
  return String(value).trim();
}

function parseRSS(data: any): ParsedFeed {
  const channel = data.rss?.channel || data.channel;
  if (!channel) throw new Error("Invalid RSS feed: no channel element");

  const rawItems = channel.item || [];
  const itemsArray = Array.isArray(rawItems) ? rawItems : [rawItems];

  const items: FeedItem[] = itemsArray.map((item: any) => {
    const guid = getTextContent(item.guid) || getTextContent(item.link) || crypto.randomUUID();
    const title = getTextContent(item.title);
    const link = getTextContent(item.link);
    const content = getTextContent(item["content:encoded"]) || getTextContent(item.description);
    const summary = getTextContent(item.description);
    const author = getTextContent(item.author) || getTextContent(item["dc:creator"]);
    const pubDate = getTextContent(item.pubDate);

    return { guid, title, link, content, summary, author, pubDate };
  }).filter((item: FeedItem) => item.title && item.link);

  return {
    title: getTextContent(channel.title),
    description: getTextContent(channel.description),
    link: getTextContent(channel.link),
    items,
  };
}

function parseAtom(data: any): ParsedFeed {
  const feed = data.feed;
  if (!feed) throw new Error("Invalid Atom feed: no feed element");

  const rawEntries = feed.entry || [];
  const entriesArray = Array.isArray(rawEntries) ? rawEntries : [rawEntries];

  const items: FeedItem[] = entriesArray.map((entry: any) => {
    const guid = getTextContent(entry.id) || crypto.randomUUID();
    const title = getTextContent(entry.title);

    // Handle link which can be an object with href or an array
    let link = "";
    if (entry.link) {
      if (Array.isArray(entry.link)) {
        const altLink = entry.link.find((l: any) => l["@_rel"] === "alternate") || entry.link[0];
        link = altLink?.["@_href"] || getTextContent(altLink);
      } else if (typeof entry.link === "object") {
        link = entry.link["@_href"] || getTextContent(entry.link);
      } else {
        link = getTextContent(entry.link);
      }
    }

    const content = getTextContent(entry.content) || getTextContent(entry.summary);
    const summary = getTextContent(entry.summary);
    const author = entry.author ? getTextContent(entry.author.name) : "";
    const pubDate = getTextContent(entry.published) || getTextContent(entry.updated);

    return { guid, title, link, content, summary, author, pubDate };
  }).filter((item: FeedItem) => item.title && item.link);

  // Handle feed link
  let feedLink = "";
  if (feed.link) {
    if (Array.isArray(feed.link)) {
      const altLink = feed.link.find((l: any) => l["@_rel"] === "alternate") || feed.link[0];
      feedLink = altLink?.["@_href"] || "";
    } else if (typeof feed.link === "object") {
      feedLink = feed.link["@_href"] || "";
    }
  }

  return {
    title: getTextContent(feed.title),
    description: getTextContent(feed.subtitle),
    link: feedLink,
    items,
  };
}

function parseFeed(xml: string): ParsedFeed {
  const parser = new XMLParser({
    ignoreAttributes: false,
    attributeNamePrefix: "@_",
  });

  const data = parser.parse(xml);

  // Check if it's RSS or Atom
  if (data.rss || data.channel) {
    return parseRSS(data);
  } else if (data.feed) {
    return parseAtom(data);
  } else {
    throw new Error("Unknown feed format");
  }
}

function parseDate(dateStr: string | undefined): string | null {
  if (!dateStr) return null;
  try {
    const date = new Date(dateStr);
    if (isNaN(date.getTime())) return null;
    return date.toISOString();
  } catch {
    return null;
  }
}

Deno.serve(async (req: Request) => {
  // Handle CORS preflight
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    // Get authorization header
    const authHeader = req.headers.get("Authorization");

    if (!authHeader) {
      return new Response(
        JSON.stringify({ error: "Missing authorization header", message: "Missing authorization header" }),
        { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Create Supabase client with user's auth
    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const supabaseKey = Deno.env.get("SUPABASE_ANON_KEY")!;
    const supabase = createClient(supabaseUrl, supabaseKey, {
      global: { headers: { Authorization: authHeader } },
    });

    // Get user
    const { data: { user }, error: userError } = await supabase.auth.getUser();

    if (userError || !user) {
      return new Response(
        JSON.stringify({ error: "Unauthorized", message: userError?.message || "Not authenticated" }),
        { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Parse request body
    const { url, feedId } = await req.json();

    if (!url) {
      return new Response(
        JSON.stringify({ error: "URL is required", message: "URL is required" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Fetch the feed
    const feedResponse = await fetch(url, {
      headers: {
        "User-Agent": "Real Headlines RSS Reader/1.0",
        "Accept": "application/rss+xml, application/atom+xml, application/xml, text/xml",
      },
    });

    if (!feedResponse.ok) {
      return new Response(
        JSON.stringify({ error: "Failed to fetch feed", message: `Failed to fetch feed: ${feedResponse.statusText}` }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const xml = await feedResponse.text();
    const parsed = parseFeed(xml);

    // Create or update feed
    let currentFeedId = feedId;
    if (!currentFeedId) {
      // Check if feed already exists for this user
      const { data: existingFeed } = await supabase
        .from("feeds")
        .select("id")
        .eq("user_id", user.id)
        .eq("url", url)
        .single();

      if (existingFeed) {
        currentFeedId = existingFeed.id;
      } else {
        // Create new feed
        const { data: newFeed, error: feedError } = await supabase
          .from("feeds")
          .insert({
            user_id: user.id,
            url,
            title: parsed.title || new URL(url).hostname,
            description: parsed.description,
            site_url: parsed.link,
            last_fetched_at: new Date().toISOString(),
          })
          .select("id")
          .single();

        if (feedError) {
          return new Response(
            JSON.stringify({ error: "Failed to create feed", message: feedError.message }),
            { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
          );
        }
        currentFeedId = newFeed.id;
      }
    }

    // Update feed metadata
    await supabase
      .from("feeds")
      .update({
        title: parsed.title || undefined,
        description: parsed.description || undefined,
        site_url: parsed.link || undefined,
        last_fetched_at: new Date().toISOString(),
      })
      .eq("id", currentFeedId);

    // Insert articles (upsert to handle duplicates)
    const articlesToInsert = parsed.items.map((item) => ({
      feed_id: currentFeedId,
      guid: item.guid,
      original_title: item.title,
      link: item.link,
      content: item.content || null,
      summary: item.summary || null,
      author: item.author || null,
      published_at: parseDate(item.pubDate),
    }));

    if (articlesToInsert.length > 0) {
      const { error: articlesError } = await supabase
        .from("articles")
        .upsert(articlesToInsert, {
          onConflict: "feed_id,guid",
          ignoreDuplicates: true,
        });

      if (articlesError) {
        console.error("Error inserting articles:", articlesError);
      }
    }

    return new Response(
      JSON.stringify({
        success: true,
        feedId: currentFeedId,
        articlesCount: articlesToInsert.length,
      }),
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
