import { corsHeaders, jsonResponse, preflight } from "../_shared/cors.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return preflight();
  if (req.method !== "POST") return jsonResponse({ error: "Method not allowed" }, 405);

  const apiKey = Deno.env.get("OPENAI_API_KEY");
  if (!apiKey) return jsonResponse({ error: "OPENAI_API_KEY is not configured" }, 500);

  const model = Deno.env.get("OPENAI_REALTIME_MODEL") ?? "gpt-realtime-2";
  const safetyIdentifier = req.headers.get("openai-safety-identifier") ?? crypto.randomUUID();
  const body = await req.json().catch(() => ({}));

  const sessionConfig = {
    session: {
      type: "realtime",
      model,
      instructions: body.prompt,
      audio: {
        output: {
          voice: "marin",
        },
      },
    },
  };

  const openAIResponse = await fetch("https://api.openai.com/v1/realtime/client_secrets", {
    method: "POST",
    headers: {
      Authorization: `Bearer ${apiKey}`,
      "Content-Type": "application/json",
      "OpenAI-Safety-Identifier": safetyIdentifier,
    },
    body: JSON.stringify(sessionConfig),
  });

  const payload = await openAIResponse.json().catch(() => ({}));
  if (!openAIResponse.ok) {
    return jsonResponse({ error: "Failed to create realtime session", details: payload }, openAIResponse.status);
  }

  return new Response(JSON.stringify(payload), {
    status: 200,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
});
