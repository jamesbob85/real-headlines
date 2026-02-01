import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

interface Article {
  id: string;
  original_title: string;
  rewritten_title: string | null;
  summary: string | null;
}

async function rewriteHeadline(
  title: string,
  summary: string | null,
  anthropicApiKey: string
): Promise<string> {
  const prompt = `You are a headline editor who removes clickbait and sensationalism while preserving the actual news content.

Given this headline${summary ? " and summary" : ""}:
Headline: "${title}"${summary ? `\nSummary: "${summary}"` : ""}

Rewrite the headline to be:
1. Clear and informative - tell readers what actually happened
2. Neutral in tone - no emotional manipulation
3. Accurate - don't add claims not supported by the original
4. Concise - aim for similar length to original

If the headline is already clear and not clickbait, return it unchanged.
Only return the rewritten headline, nothing else.`;

  const response = await fetch("https://api.anthropic.com/v1/messages", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      "x-api-key": anthropicApiKey,
      "anthropic-version": "2023-06-01",
    },
    body: JSON.stringify({
      model: "claude-3-5-haiku-20241022",
      max_tokens: 150,
      messages: [
        {
          role: "user",
          content: prompt,
        },
      ],
    }),
  });

  if (!response.ok) {
    const error = await response.text();
    throw new Error(`Anthropic API error: ${error}`);
  }

  const data = await response.json();
  const rewritten = data.content[0]?.text?.trim();

  if (!rewritten) {
    throw new Error("No response from Claude");
  }

  // Remove quotes if Claude wrapped the response
  return rewritten.replace(/^["']|["']$/g, "");
}

Deno.serve(async (req: Request) => {
  // Handle CORS preflight
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    // Get API key
    const anthropicApiKey = Deno.env.get("ANTHROPIC_API_KEY");
    if (!anthropicApiKey) {
      return new Response(
        JSON.stringify({ error: "Anthropic API key not configured" }),
        { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Get authorization header
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return new Response(
        JSON.stringify({ error: "Missing authorization header" }),
        { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Create Supabase client
    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const supabaseServiceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const supabase = createClient(supabaseUrl, supabaseServiceKey);

    // Parse request body
    const { feedId, articleId } = await req.json();

    let articles: Article[] = [];

    if (articleId) {
      // Rewrite specific article
      const { data, error } = await supabase
        .from("articles")
        .select("id, original_title, rewritten_title, summary")
        .eq("id", articleId)
        .is("rewritten_title", null)
        .single();

      if (error || !data) {
        return new Response(
          JSON.stringify({ error: "Article not found or already rewritten" }),
          { status: 404, headers: { ...corsHeaders, "Content-Type": "application/json" } }
        );
      }
      articles = [data];
    } else if (feedId) {
      // Rewrite all unrewritten articles in feed
      const { data, error } = await supabase
        .from("articles")
        .select("id, original_title, rewritten_title, summary")
        .eq("feed_id", feedId)
        .is("rewritten_title", null)
        .order("created_at", { ascending: false })
        .limit(20); // Limit to avoid timeout

      if (error) {
        return new Response(
          JSON.stringify({ error: "Failed to fetch articles" }),
          { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
        );
      }
      articles = data || [];
    } else {
      return new Response(
        JSON.stringify({ error: "feedId or articleId is required" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Rewrite headlines
    const results = [];
    for (const article of articles) {
      try {
        const rewritten = await rewriteHeadline(
          article.original_title,
          article.summary,
          anthropicApiKey
        );

        // Update article with rewritten title
        await supabase
          .from("articles")
          .update({ rewritten_title: rewritten })
          .eq("id", article.id);

        results.push({
          id: article.id,
          original: article.original_title,
          rewritten,
          success: true,
        });
      } catch (error) {
        console.error(`Failed to rewrite article ${article.id}:`, error);
        results.push({
          id: article.id,
          original: article.original_title,
          error: error instanceof Error ? error.message : "Unknown error",
          success: false,
        });
      }
    }

    return new Response(
      JSON.stringify({
        success: true,
        processed: results.length,
        results,
      }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  } catch (error) {
    console.error("Error:", error);
    return new Response(
      JSON.stringify({ error: error instanceof Error ? error.message : "Unknown error" }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});
