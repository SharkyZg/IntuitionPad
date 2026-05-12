import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { jsonResponse, preflight } from "../_shared/cors.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return preflight();
  if (req.method !== "POST") return jsonResponse({ error: "Method not allowed" }, 405);

  const supabaseURL = Deno.env.get("SUPABASE_URL");
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!supabaseURL || !serviceRoleKey) {
    return jsonResponse({ error: "Supabase service credentials are not configured" }, 500);
  }

  const authorization = req.headers.get("Authorization") ?? "";
  const supabase = createClient(supabaseURL, serviceRoleKey, {
    global: { headers: { Authorization: authorization } },
  });

  const { data: userResult, error: userError } = await supabase.auth.getUser();
  if (userError || !userResult.user) return jsonResponse({ error: "Unauthorized" }, 401);

  const body = await req.json();
  const { data, error } = await supabase
    .from("ai_hints")
    .insert({
      page_id: body.pageID,
      tutor_session_id: body.tutorSessionID ?? null,
      user_id: userResult.user.id,
      kind: body.kind,
      spoken_text: body.spokenText,
      written_text: body.writtenText,
      confidence: body.confidence,
      anchor_x: body.anchorX ?? 560,
      anchor_y: body.anchorY ?? 180,
    })
    .select()
    .single();

  if (error) return jsonResponse({ error: error.message }, 400);
  return jsonResponse(data, 201);
});
