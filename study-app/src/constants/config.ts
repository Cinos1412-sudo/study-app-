export const API_KEYS = { GEMINI: process.env.EXPO_PUBLIC_GEMINI_KEY ?? "", PERPLEXITY: process.env.EXPO_PUBLIC_PERPLEXITY_KEY ?? "", CLAUDE: process.env.EXPO_PUBLIC_CLAUDE_KEY ?? "", ELEVENLABS: process.env.EXPO_PUBLIC_ELEVENLABS_KEY ?? "" };
export const QUOTAS = { gemini: { daily: 1500, used: 0 }, perplexity: { daily: 100, used: 0 }, claude: { daily: 50, used: 0 }, elevenLabs: { monthly: 10000, used: 0 } };
export const APP_CONFIG = { dailyGoalDefault: 60, maxFlashcardsPerSession: 50, maxQuizQuestions: 20, audioQuality: "high" };
