import { v } from "convex/values";
import { action, ActionCtx } from "./_generated/server";

type HistoryItem = { role: string; content: string };

const GEMINI_API_KEY = process.env.GEMINI_API_KEY;
const PERPLEXITY_API_KEY = process.env.PERPLEXITY_API_KEY;
const ANTHROPIC_API_KEY = process.env.ANTHROPIC_API_KEY;

async function callGemini(prompt: string, context?: string): Promise<string> {
  if (!GEMINI_API_KEY) throw new Error("Gemini API key not configured");
  const response = await fetch(
    `https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=${GEMINI_API_KEY}`,
    {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        contents: [{ parts: [{ text: context ? `Context: ${context}\n\n${prompt}` : prompt }] }]
      }),
    }
  );
  if (!response.ok) throw new Error(`Gemini API error: ${response.status}`);
  const data = await response.json();
  return data.candidates?.[0]?.content?.parts?.[0]?.text ?? "No response";
}

export const chat = action({
  args: {
    botType: v.union(v.literal("gemini"), v.literal("perplexity"), v.literal("claude")),
    message: v.string(),
    history: v.optional(v.array(v.object({ role: v.string(), content: v.string() }))),
  },
  handler: async (ctx, args) => {
    switch (args.botType) {
      case "gemini": return await handleGemini(ctx, args.message, args.history);
      case "perplexity": return await handlePerplexity(ctx, args.message, args.history);
      case "claude": return await handleClaude(ctx, args.message, args.history);
      default: throw new Error("Unknown bot type");
    }
  },
});

async function handleGemini(_ctx: ActionCtx, message: string, history?: HistoryItem[]) {
  const context = history?.map(h => `${h.role}: ${h.content}`).join("\n");
  return await callGemini(message, context);
}

async function handlePerplexity(_ctx: ActionCtx, message: string, _history?: HistoryItem[]) {
  if (!PERPLEXITY_API_KEY) throw new Error("Perplexity API key not configured");
  const response = await fetch("https://api.perplexity.ai/chat/completions", {
    method: "POST",
    headers: { "Content-Type": "application/json", "Authorization": `Bearer ${PERPLEXITY_API_KEY}` },
    body: JSON.stringify({ model: "llama-3.1-sonar-small-128k-online", messages: [{ role: "user", content: message }] }),
  });
  const data = await response.json();
  return data.choices?.[0]?.message?.content ?? "No response";
}

async function handleClaude(_ctx: ActionCtx, message: string, history?: HistoryItem[]) {
  if (!ANTHROPIC_API_KEY) throw new Error("Anthropic API key not configured");
  const messages: Array<{ role: string; content: string }> = history?.map(h => ({ role: h.role, content: h.content })) ?? [];
  messages.push({ role: "user", content: message });
  const response = await fetch("https://api.anthropic.com/v1/messages", {
    method: "POST",
    headers: { "Content-Type": "application/json", "x-api-key": ANTHROPIC_API_KEY, "anthropic-version": "2023-06-01" },
    body: JSON.stringify({ model: "claude-3-haiku-20240307", max_tokens: 1024, messages }),
  });
  const data = await response.json();
  return data.content?.[0]?.text ?? "No response";
}
