import { jsonResponse, preflight } from "../_shared/cors.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return preflight();
  if (req.method !== "POST") return jsonResponse({ error: "Method not allowed" }, 405);

  const apiKey = Deno.env.get("OPENAI_API_KEY");
  if (!apiKey) return jsonResponse({ error: "OPENAI_API_KEY is not configured" }, 500);

  const model = Deno.env.get("OPENAI_ANALYSIS_MODEL") ?? "gpt-5.2";
  const body = await req.json();

  const prompt = [
    "You are a university physics tutor for IntuitionPad.",
    "Return only JSON with: interpretation, confidence, detectedMistake, nextHint.",
    "nextHint must include kind, spokenText, and writtenText.",
    "Give hints first. Do not reveal a full solution unless the learner explicitly asks.",
    "If recognition confidence is low, use kind confirmation.",
    "",
    `Problem: ${body.problemStatement ?? ""}`,
    `Learner utterance: ${body.learnerUtterance ?? ""}`,
    `Recent strokes JSON: ${JSON.stringify(body.recentStrokes ?? []).slice(0, 12000)}`,
  ].join("\n");

  const openAIResponse = await fetch("https://api.openai.com/v1/responses", {
    method: "POST",
    headers: {
      Authorization: `Bearer ${apiKey}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      model,
      input: prompt,
      text: {
        format: {
          type: "json_schema",
          name: "work_analysis",
          schema: {
            type: "object",
            additionalProperties: false,
            required: ["interpretation", "confidence", "detectedMistake", "nextHint"],
            properties: {
              interpretation: { type: "string" },
              confidence: { type: "number", minimum: 0, maximum: 1 },
              detectedMistake: { type: ["string", "null"] },
              nextHint: {
                type: "object",
                additionalProperties: false,
                required: ["kind", "spokenText", "writtenText"],
                properties: {
                  kind: { type: "string", enum: ["nudge", "correction", "example", "confirmation"] },
                  spokenText: { type: "string" },
                  writtenText: { type: "string" },
                },
              },
            },
          },
        },
      },
    }),
  });

  const payload = await openAIResponse.json().catch(() => ({}));
  if (!openAIResponse.ok) {
    return jsonResponse({ error: "Analysis failed", details: payload }, openAIResponse.status);
  }

  const text = payload.output_text ?? payload.output?.[0]?.content?.[0]?.text;
  if (!text) return jsonResponse({ error: "Analysis response did not include JSON text", details: payload }, 502);

  return jsonResponse(JSON.parse(text));
});
