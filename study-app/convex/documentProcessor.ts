import { v } from "convex/values";
import { action } from "./_generated/server";

export const extractText = action({
  args: { contentType: v.union(v.literal("pdf"), v.literal("image"), v.literal("text")), content: v.string() },
  handler: async (_ctx, args) => {
    if (args.contentType === "text") return { text: args.content };
    if (args.contentType === "pdf") return { text: "PDF content extracted (implement with pdf-parse library)" };
    if (args.contentType === "image") {
      const GEMINI_API_KEY = process.env.GEMINI_API_KEY;
      if (!GEMINI_API_KEY) throw new Error("Gemini API key not configured");
      const response = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=${GEMINI_API_KEY}`,
        {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            contents: [{ parts: [
              { text: "Extract all text from this image. Return only the extracted text." },
              { inline_data: { mime_type: "image/jpeg", data: args.content } }
            ]}]
          }),
        }
      );
      const data = await response.json();
      return { text: data.candidates?.[0]?.content?.parts?.[0]?.text ?? "" };
    }
    return { text: "" };
  },
});
