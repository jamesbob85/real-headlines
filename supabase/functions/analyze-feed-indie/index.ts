import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

// Known major publication domains
const PUBLICATION_DOMAINS = [
  "nytimes.com", "washingtonpost.com", "theguardian.com", "bbc.com", "bbc.co.uk",
  "cnn.com", "foxnews.com", "reuters.com", "apnews.com", "nbcnews.com",
  "abcnews.go.com", "cbsnews.com", "usatoday.com", "wsj.com", "ft.com",
  "bloomberg.com", "businessinsider.com", "forbes.com", "fortune.com",
  "techcrunch.com", "theverge.com", "wired.com", "arstechnica.com",
  "engadget.com", "gizmodo.com", "mashable.com", "cnet.com", "zdnet.com",
  "vice.com", "vox.com", "buzzfeed.com", "huffpost.com", "slate.com",
  "theatlantic.com", "newyorker.com", "economist.com", "time.com",
  "espn.com", "sports.yahoo.com", "si.com", "bleacherreport.com",
  "variety.com", "hollywoodreporter.com", "deadline.com", "ew.com",
  "politico.com", "thehill.com", "axios.com", "npr.org", "pbs.org",
];

// Platform domains (not personal blogs but hosted content)
const PLATFORM_DOMAINS = [
  "medium.com", "substack.com", "wordpress.com", "blogger.com", "blogspot.com",
  "tumblr.com", "ghost.io", "squarespace.com", "wix.com", "weebly.com",
  "typepad.com", "livejournal.com", "dev.to", "hashnode.dev", "beehiiv.com",
];

interface IndieHumanSignals {
  score: number;
  personal_domain: boolean;
  single_author: boolean;
  update_frequency_ok: boolean;
  not_major_publication: boolean;
  small_site_indicators: boolean;
  details: Record<string, any>;
}

function extractDomain(url: string): string {
  try {
    const parsed = new URL(url);
    return parsed.hostname.replace(/^www\./, "");
  } catch {
    return "";
  }
}

function isInDomainList(domain: string, list: string[]): boolean {
  return list.some(d => domain === d || domain.endsWith(`.${d}`));
}

async function analyzeFeed(
  feedUrl: string,
  siteUrl: string | null,
  articles: Array<{ author: string | null; published_at: string | null }>
): Promise<IndieHumanSignals> {
  const signals: IndieHumanSignals = {
    score: 0,
    personal_domain: false,
    single_author: false,
    update_frequency_ok: false,
    not_major_publication: false,
    small_site_indicators: false,
    details: {},
  };

  const domain = extractDomain(siteUrl || feedUrl);

  // Check if personal domain (+25 points)
  const isPublication = isInDomainList(domain, PUBLICATION_DOMAINS);
  const isPlatform = isInDomainList(domain, PLATFORM_DOMAINS);

  if (!isPublication && !isPlatform) {
    signals.personal_domain = true;
    signals.score += 25;
    signals.details.domain_type = "personal";
  } else if (isPlatform) {
    // Platforms get partial credit - they could still be indie
    signals.score += 10;
    signals.details.domain_type = "platform";
  } else {
    signals.details.domain_type = "publication";
  }

  // Check if not major publication (+15 points)
  if (!isPublication) {
    signals.not_major_publication = true;
    signals.score += 15;
  }

  // Check single author (+25 points)
  const authorCounts = new Map<string, number>();
  articles.forEach(article => {
    const author = article.author?.trim().toLowerCase() || "unknown";
    authorCounts.set(author, (authorCounts.get(author) || 0) + 1);
  });

  const totalArticles = articles.length;
  if (totalArticles > 0) {
    const topAuthor = Array.from(authorCounts.entries()).sort((a, b) => b[1] - a[1])[0];
    const topAuthorPercentage = topAuthor ? (topAuthor[1] / totalArticles) * 100 : 0;

    signals.details.author_count = authorCounts.size;
    signals.details.top_author_percentage = topAuthorPercentage;

    // If 80%+ of articles have same author, it's likely single-author
    if (topAuthorPercentage >= 80 || authorCounts.size <= 2) {
      signals.single_author = true;
      signals.score += 25;
    }
  } else {
    // No articles yet, give benefit of doubt
    signals.score += 10;
  }

  // Check update frequency (+20 points)
  // Indie blogs typically post 1-10 times per month, not 50/day like news sites
  if (totalArticles > 0) {
    const sortedDates = articles
      .map(a => a.published_at)
      .filter((d): d is string => d !== null)
      .sort();

    if (sortedDates.length >= 2) {
      const firstDate = new Date(sortedDates[0]);
      const lastDate = new Date(sortedDates[sortedDates.length - 1]);
      const daysDiff = Math.max(1, (lastDate.getTime() - firstDate.getTime()) / (1000 * 60 * 60 * 24));
      const postsPerDay = sortedDates.length / daysDiff;
      const postsPerMonth = postsPerDay * 30;

      signals.details.posts_per_month = Math.round(postsPerMonth * 10) / 10;

      // Indie blogs: 1-20 posts per month is typical
      if (postsPerMonth >= 0.5 && postsPerMonth <= 20) {
        signals.update_frequency_ok = true;
        signals.score += 20;
      } else if (postsPerMonth < 0.5) {
        // Very infrequent is still likely indie
        signals.update_frequency_ok = true;
        signals.score += 15;
      }
      // High frequency (>20/month) suggests news site, no points
    } else {
      // Not enough data, give partial credit
      signals.score += 10;
    }
  } else {
    signals.score += 10;
  }

  // Small site indicators (+15 points)
  // This would ideally check for ad networks, complex tracking, etc.
  // For now, we approximate based on other signals
  if (signals.personal_domain && signals.single_author) {
    signals.small_site_indicators = true;
    signals.score += 15;
  } else if (signals.personal_domain || signals.single_author) {
    signals.score += 7;
  }

  return signals;
}

Deno.serve(async (req: Request) => {
  // Handle CORS preflight
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    // Create Supabase client with service role for admin operations
    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const supabaseServiceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const supabase = createClient(supabaseUrl, supabaseServiceKey);

    // Parse request body
    const { feed_catalog_id, url } = await req.json();

    if (!feed_catalog_id && !url) {
      return new Response(
        JSON.stringify({ error: "feed_catalog_id or url is required" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Get feed catalog entry
    let catalogEntry;
    if (feed_catalog_id) {
      const { data, error } = await supabase
        .from("feed_catalog")
        .select("*")
        .eq("id", feed_catalog_id)
        .single();

      if (error || !data) {
        return new Response(
          JSON.stringify({ error: "Feed catalog entry not found" }),
          { status: 404, headers: { ...corsHeaders, "Content-Type": "application/json" } }
        );
      }
      catalogEntry = data;
    } else {
      const { data, error } = await supabase
        .from("feed_catalog")
        .select("*")
        .eq("url", url)
        .single();

      if (error || !data) {
        return new Response(
          JSON.stringify({ error: "Feed catalog entry not found" }),
          { status: 404, headers: { ...corsHeaders, "Content-Type": "application/json" } }
        );
      }
      catalogEntry = data;
    }

    // Get articles from feeds with this URL
    const { data: feeds } = await supabase
      .from("feeds")
      .select("id")
      .eq("url", catalogEntry.url)
      .limit(10);

    const feedIds = feeds?.map(f => f.id) || [];

    let articles: Array<{ author: string | null; published_at: string | null }> = [];
    if (feedIds.length > 0) {
      const { data: articlesData } = await supabase
        .from("articles")
        .select("author, published_at")
        .in("feed_id", feedIds)
        .order("published_at", { ascending: false })
        .limit(50);

      articles = articlesData || [];
    }

    // Analyze the feed
    const signals = await analyzeFeed(
      catalogEntry.url,
      catalogEntry.site_url,
      articles
    );

    // Update catalog entry
    const isIndieHuman = signals.score >= 60;

    const { error: updateError } = await supabase
      .from("feed_catalog")
      .update({
        is_indie_human: isIndieHuman,
        indie_human_signals: signals,
      })
      .eq("id", catalogEntry.id);

    if (updateError) {
      console.error("Error updating catalog:", updateError);
    }

    return new Response(
      JSON.stringify({
        success: true,
        feed_catalog_id: catalogEntry.id,
        is_indie_human: isIndieHuman,
        signals,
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
