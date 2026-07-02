import { v } from "convex/values";
import { action } from "./_generated/server";

const ELEVENLABS_API_KEY = process.env.ELEVENLABS_API_KEY;
const VOICE_ID = "21m00Tcm4TlvDq8ikWAM";

export const textToSpeech = action({
  args: { text: v.string(), voiceId: v.optional(v.string()) },
  handler: async (_ctx, args) => {
    if (!ELEVENLABS_API_KEY) throw new Error("ElevenLabs API key not configured");
    const response = await fetch(
      `https://api.elevenlabs.io/v1/text-to-speech/${args.voiceId ?? VOICE_ID}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json", "xi-api-key": ELEVENLABS_API_KEY },
        body: JSON.stringify({
          text: args.text,
          model_id: "eleven_turbo_v2",
          voice_settings: { stability: 0.5, similarity_boost: 0.5 },
        }),
      }
    );
    if (!response.ok) throw new Error(`ElevenLabs API error: ${response.status}`);
    const audioBuffer = await response.arrayBuffer();
    const base64 = Buffer.from(audioBuffer).toString("base64");
    return { audioBase64: base64, format: "mp3" };
  },
});
