import { useState } from "react";
import { useAction } from "convex/react";
import { api } from "@convex/_generated/api";

export const useElevenLabs = () => {
  const [loading, setLoading] = useState(false);
  const [audio, setAudio] = useState<string | null>(null);
  const tts = useAction(api.elevenLabsActions.textToSpeech);

  const generateSpeech = async (text: string) => {
    setLoading(true);
    try {
      const result = await tts({ text });
      setAudio(result.audioBase64);
      return result.audioBase64;
    } catch (err) {
      console.error("TTS Error:", err);
      return null;
    } finally {
      setLoading(false);
    }
  };

  return { generateSpeech, audio, loading };
};
