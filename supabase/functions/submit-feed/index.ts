import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

Deno.serve(async (req: Request) => {
  // Handle CORS preflight
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    // Create Supabase client
    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const supabaseKey = Deno.env.get("SUPABASE_ANON_KEY")!;

    // Get authorization header (optional)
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

    // Parse request body
    const { url, note, suggested_category, email } = await req.json();

    if (!url) {
      return new Response(
        JSON.stringify({ error: "URL is required", message: "URL is required" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Validate URL format
    try {
      new URL(url);
    } catch {
      return new Response(
        JSON.stringify({ error: "Invalid URL", message: "Please provide a valid URL" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Validate it's a valid RSS/Atom feed
    try {
      const feedResponse = await fetch(url, {
        headers: {
          "User-Agent": "Real Headlines RSS Reader/1.0",
          "Accept": "application/rss+xml, application/atom+xml, application/xml, text/xml",
        },
      });

      if (!feedResponse.ok) {
        return new Response(
          JSON.stringify({ error: "Invalid feed", message: "Could not fetch the feed URL" }),
          { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
        );
      }

      const content = await feedResponse.text();

      // Basic validation - check if it contains RSS or Atom markers
      const isRss = content.includes("<rss") || content.includes("<channel>");
      const isAtom = content.includes("<feed") && content.includes("xmlns");

      if (!isRss && !isAtom) {
        return new Response(
          JSON.stringify({ error: "Invalid feed", message: "URL does not appear to be a valid RSS or Atom feed" }),
          { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
        );
      }
    } catch (fetchError) {
      return new Response(
        JSON.stringify({ error: "Invalid feed", message: "Could not fetch the feed URL" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Check if already submitted
    const { data: existingSubmission } = await supabase
      .from("feed_submissions")
      .select("id, status")
      .eq("url", url)
      .order("created_at", { ascending: false })
      .limit(1)
      .single();

    if (existingSubmission) {
      if (existingSubmission.status === "pending") {
        return new Response(
          JSON.stringify({ message: "This feed has already been submitted and is pending review" }),
          { headers: { ...corsHeaders, "Content-Type": "application/json" } }
        );
      }
      if (existingSubmission.status === "approved") {
        return new Response(
          JSON.stringify({ message: "This feed has already been approved and should appear in the catalog" }),
          { headers: { ...corsHeaders, "Content-Type": "application/json" } }
        );
      }
      // If rejected, allow resubmission
    }

    // Check if already in catalog
    const { data: existingCatalog } = await supabase
      .from("feed_catalog")
      .select("id")
      .eq("url", url)
      .single();

    if (existingCatalog) {
      return new Response(
        JSON.stringify({ message: "This feed is already in our catalog!" }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Insert submission
    const { data: submission, error: insertError } = await supabase
      .from("feed_submissions")
      .insert({
        url,
        submitted_by: userId,
        submitter_email: email || null,
        submitter_note: note || null,
        suggested_category: suggested_category || null,
        status: "pending",
      })
      .select()
      .single();

    if (insertError) {
      console.error("Error inserting submission:", insertError);
      return new Response(
        JSON.stringify({ error: "Failed to submit", message: insertError.message }),
        { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    return new Response(
      JSON.stringify({
        success: true,
        message: "Feed submitted successfully! We'll review it soon.",
        submission_id: submission.id,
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
