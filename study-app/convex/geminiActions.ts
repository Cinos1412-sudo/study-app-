import { v } from "convex/values";
import { action } from "./_generated/server";

const GEMINI_API_KEY = process.env.GEMINI_API_KEY;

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

export const generateContent = action({
  args: { prompt: v.string(), context: v.optional(v.string()) },
  handler: async (_ctx, args) => {
    return await callGemini(args.prompt, args.context);
  },
});

export const generateFlashcards = action({
  args: { text: v.string() },
  handler: async (_ctx, args) => {
    const prompt = `Generate flashcards from this text. Return ONLY a JSON array of objects with "front" and "back" fields. Text: ${args.text}`;
    const result = await callGemini(prompt);
    try {
      const jsonMatch = result.match(/\[[\s\S]*\]/);
      return jsonMatch ? JSON.parse(jsonMatch[0]) : [];
    } catch { return []; }
  },
});

export const generateQuiz = action({
  args: { text: v.string(), questionCount: v.optional(v.number()) },
  handler: async (_ctx, args) => {
    const count = args.questionCount ?? 5;
    const prompt = `Generate a ${count}-question multiple choice quiz from this text. Return ONLY a JSON array of objects with "question", "options" (array of 4 strings), "correctIndex" (0-3), and "explanation". Text: ${args.text}`;
    const result = await callGemini(prompt);
    try {
      const jsonMatch = result.match(/\[[\s\S]*\]/);
      return jsonMatch ? JSON.parse(jsonMatch[0]) : [];
    } catch { return []; }
  },
});
