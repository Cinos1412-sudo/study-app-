#!/bin/bash
# ============================================
# STUDY APP - INSTALLATION SCRIPT
# ============================================

echo "🚀 Création de Study App..."

mkdir -p study-app/convex
mkdir -p study-app/src/app/\(tabs\)
mkdir -p study-app/src/app/subject
mkdir -p study-app/src/app/focus
mkdir -p study-app/src/app/chat
mkdir -p study-app/src/components/ui
mkdir -p study-app/src/components/features
mkdir -p study-app/src/components/modals
mkdir -p study-app/src/hooks
mkdir -p study-app/src/services
mkdir -p study-app/src/store
mkdir -p study-app/src/utils
mkdir -p study-app/src/constants

cd study-app

cat > package.json << 'PKG'
{
  "name": "study-app",
  "version": "1.0.0",
  "main": "expo-router/entry",
  "scripts": {
    "start": "expo start",
    "android": "expo start --android",
    "ios": "expo start --ios",
    "web": "expo start --web",
    "convex": "convex dev"
  },
  "dependencies": {
    "expo": "~52.0.0",
    "expo-router": "~4.0.0",
    "expo-blur": "~14.0.0",
    "expo-linear-gradient": "~14.0.0",
    "expo-secure-store": "~14.0.0",
    "expo-notifications": "~0.29.0",
    "expo-speech": "~13.0.0",
    "expo-document-picker": "~13.0.0",
    "expo-file-system": "~18.0.0",
    "react": "18.3.1",
    "react-native": "0.76.3",
    "react-native-gesture-handler": "~2.20.0",
    "react-native-reanimated": "~3.16.0",
    "react-native-safe-area-context": "4.12.0",
    "react-native-screens": "~4.1.0",
    "@clerk/clerk-expo": "^2.0.0",
    "@clerk/clerk-react": "^5.0.0",
    "convex": "^1.17.0",
    "convex-helpers": "^0.1.0",
    "zustand": "^5.0.0",
    "lucide-react-native": "^0.460.0",
    "react-native-svg": "15.8.0",
    "react-native-mmkv": "^2.12.0"
  },
  "devDependencies": {
    "@babel/core": "^7.25.0",
    "@types/react": "~18.3.0",
    "typescript": "^5.3.0"
  }
}
PKG

cat > tsconfig.json << 'TSC'
{
  "extends": "expo/tsconfig.base",
  "compilerOptions": {
    "strict": true,
    "baseUrl": ".",
    "paths": {
      "@/*": ["src/*"],
      "@convex/*": ["convex/*"]
    }
  },
  "include": ["src/**/*", "convex/**/*"]
}
TSC

cat > convex.json << 'CVX'
{
  "functions": "convex/",
  "authInfo": {
    "clerk": {
      "issuerDomain": "your-clerk-domain.clerk.accounts.dev"
    }
  }
}
CVX

cat > app.json << 'APP'
{
  "expo": {
    "name": "StudyApp",
    "slug": "study-app",
    "version": "1.0.0",
    "scheme": "studyapp",
    "orientation": "portrait",
    "icon": "./assets/icon.png",
    "userInterfaceStyle": "automatic",
    "splash": {
      "image": "./assets/splash.png",
      "resizeMode": "contain",
      "backgroundColor": "#0a0a0f"
    },
    "assetBundlePatterns": ["**/*"],
    "ios": {
      "supportsTablet": true,
      "bundleIdentifier": "com.yourname.studyapp",
      "infoPlist": {
        "UIBackgroundModes": ["audio"]
      }
    },
    "android": {
      "adaptiveIcon": {
        "foregroundImage": "./assets/adaptive-icon.png",
        "backgroundColor": "#0a0a0f"
      },
      "package": "com.yourname.studyapp"
    },
    "plugins": [
      "expo-router",
      "expo-secure-store",
      "expo-notifications"
    ]
  }
}
APP

echo "✅ Config créée"

cat > convex/schema.ts << 'SCH'
import { defineSchema, defineTable } from "convex/server";
import { v } from "convex/values"; 
export default defineSchema({
  users: defineTable({
    clerkId: v.string(),
    email: v.string(),
    name: v.optional(v.string()),
    avatarUrl: v.optional(v.string()),
    dailyGoal: v.optional(v.number()),
    streak: v.optional(v.number()),
    lastStudyDate: v.optional(v.number()),
    createdAt: v.number(),
  }).index("by_clerkId", ["clerkId"]).index("by_email", ["email"]),

  subjects: defineTable({
    userId: v.id("users"),
    name: v.string(),
    color: v.string(),
    icon: v.optional(v.string()),
    description: v.optional(v.string()),
    createdAt: v.number(),
  }).index("by_userId", ["userId"]),

  contents: defineTable({
    userId: v.id("users"),
    subjectId: v.optional(v.id("subjects")),
    title: v.string(),
    type: v.union(v.literal("pdf"), v.literal("image"), v.literal("text"), v.literal("audio")),
    content: v.optional(v.string()),
    storageUrl: v.optional(v.string()),
    extractedText: v.optional(v.string()),
    createdAt: v.number(),
  }).index("by_userId", ["userId"]).index("by_subjectId", ["subjectId"]),

  notes: defineTable({
    userId: v.id("users"),
    subjectId: v.optional(v.id("subjects")),
    title: v.string(),
    content: v.string(),
    tags: v.optional(v.array(v.string())),
    isPinned: v.optional(v.boolean()),
    createdAt: v.number(),
    updatedAt: v.number(),
  }).index("by_userId", ["userId"]).index("by_subjectId", ["subjectId"]),

  flashcards: defineTable({
    userId: v.id("users"),
    subjectId: v.optional(v.id("subjects")),
    front: v.string(),
    back: v.string(),
    interval: v.number(),
    repetitions: v.number(),
    easeFactor: v.number(),
    nextReview: v.number(),
    lastReviewed: v.optional(v.number()),
    status: v.union(v.literal("new"), v.literal("learning"), v.literal("review"), v.literal("mastered")),
    createdAt: v.number(),
  }).index("by_userId", ["userId"]).index("by_subjectId", ["subjectId"]).index("by_nextReview", ["nextReview"]),

  quizzes: defineTable({
    userId: v.id("users"),
    subjectId: v.optional(v.id("subjects")),
    title: v.string(),
    questions: v.array(v.object({
      question: v.string(),
      options: v.array(v.string()),
      correctIndex: v.number(),
      explanation: v.optional(v.string()),
    })),
    generatedBy: v.union(v.literal("user"), v.literal("ai")),
    createdAt: v.number(),
  }).index("by_userId", ["userId"]),

  quizResults: defineTable({
    userId: v.id("users"),
    quizId: v.id("quizzes"),
    score: v.number(),
    totalQuestions: v.number(),
    answers: v.array(v.object({
      questionIndex: v.number(),
      selectedIndex: v.number(),
      isCorrect: v.boolean(),
    })),
    timeSpent: v.optional(v.number()),
    createdAt: v.number(),
  }).index("by_userId", ["userId"]).index("by_quizId", ["quizId"]),

  studySessions: defineTable({
    userId: v.id("users"),
    subjectId: v.optional(v.id("subjects")),
    startTime: v.number(),
    endTime: v.optional(v.number()),
    duration: v.optional(v.number()),
    type: v.union(v.literal("focus"), v.literal("review"), v.literal("quiz"), v.literal("reading")),
    notes: v.optional(v.string()),
    createdAt: v.number(),
  }).index("by_userId", ["userId"]).index("by_startTime", ["startTime"]),

  botConversations: defineTable({
    userId: v.id("users"),
    subjectId: v.optional(v.id("subjects")),
    botType: v.union(v.literal("gemini"), v.literal("perplexity"), v.literal("claude")),
    title: v.string(),
    messages: v.array(v.object({
      role: v.union(v.literal("user"), v.literal("assistant")),
      content: v.string(),
      timestamp: v.number(),
    })),
    createdAt: v.number(),
    updatedAt: v.number(),
  }).index("by_userId", ["userId"]),

  achievements: defineTable({
    userId: v.id("users"),
    type: v.string(),
    name: v.string(),
    description: v.string(),
    icon: v.string(),
    unlockedAt: v.number(),
  }).index("by_userId", ["userId"]),

  notifications: defineTable({
    userId: v.id("users"),
    title: v.string(),
    body: v.string(),
    type: v.union(v.literal("reminder"), v.literal("achievement"), v.literal("streak")),
    read: v.boolean(),
    scheduledAt: v.number(),
    createdAt: v.number(),
  }).index("by_userId", ["userId"]).index("by_scheduledAt", ["scheduledAt"]),
});
SCH

cat > convex/auth.ts << 'AUTH'
import { v } from "convex/values";
import { query } from "./_generated/server";

export const getUserByClerkId = query({
  args: { clerkId: v.string() },
  handler: async (ctx, args) => {
    return await ctx.db
      .query("users")
      .withIndex("by_clerkId", (q) => q.eq("clerkId", args.clerkId))
      .unique();
  },
});
AUTH

cat > convex/users.ts << 'USR'
import { v } from "convex/values";
import { query, mutation } from "./_generated/server";

export const getMe = query({
  args: {},
  handler: async (ctx) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return null;
    return await ctx.db
      .query("users")
      .withIndex("by_clerkId", (q) => q.eq("clerkId", identity.subject))
      .unique();
  },
});

export const createOrUpdate = mutation({
  args: {
    clerkId: v.string(),
    email: v.string(),
    name: v.optional(v.string()),
    avatarUrl: v.optional(v.string()),
  },
  handler: async (ctx, args) => {
    const existing = await ctx.db
      .query("users")
      .withIndex("by_clerkId", (q) => q.eq("clerkId", args.clerkId))
      .unique();
    if (existing) {
      return await ctx.db.patch(existing._id, {
        name: args.name ?? existing.name,
        avatarUrl: args.avatarUrl ?? existing.avatarUrl,
      });
    }
    return await ctx.db.insert("users", {
      clerkId: args.clerkId,
      email: args.email,
      name: args.name,
      avatarUrl: args.avatarUrl,
      dailyGoal: 60,
      streak: 0,
      lastStudyDate: undefined,
      createdAt: Date.now(),
    });
  },
});
USR

cat > convex/subjects.ts << 'SUB'
import { v } from "convex/values";
import { query, mutation } from "./_generated/server";

export const list = query({
  args: {},
  handler: async (ctx) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return [];
    const user = await ctx.db
      .query("users")
      .withIndex("by_clerkId", (q) => q.eq("clerkId", identity.subject))
      .unique();
    if (!user) return [];
    return await ctx.db
      .query("subjects")
      .withIndex("by_userId", (q) => q.eq("userId", user._id))
      .collect();
  },
});

export const create = mutation({
  args: {
    name: v.string(),
    color: v.string(),
    icon: v.optional(v.string()),
    description: v.optional(v.string()),
  },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) throw new Error("Not authenticated");
    const user = await ctx.db
      .query("users")
      .withIndex("by_clerkId", (q) => q.eq("clerkId", identity.subject))
      .unique();
    if (!user) throw new Error("User not found");
    return await ctx.db.insert("subjects", {
      userId: user._id,
      name: args.name,
      color: args.color,
      icon: args.icon,
      description: args.description,
      createdAt: Date.now(),
    });
  },
});
SUB

echo "✅ Schema + Auth + Users + Subjects créés"
cat > convex/flashcards.ts << 'FLC'
import { v } from "convex/values";
import { query, mutation } from "./_generated/server";

function calculateSM2(rep: number, ef: number, int: number, q: number) {
  let nRep = rep, nEF = ef, nInt = int;
  if (q >= 3) {
    if (nRep === 0) nInt = 1;
    else if (nRep === 1) nInt = 6;
    else nInt = Math.round(nInt * nEF);
    nRep += 1;
  } else {
    nRep = 0; nInt = 1;
  }
  nEF = Math.max(1.3, nEF + 0.1 - (5 - q) * (0.08 + (5 - q) * 0.02));
  return { repetitions: nRep, easeFactor: nEF, interval: nInt };
}

export const list = query({
  args: { subjectId: v.optional(v.id("subjects")) },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return [];
    const user = await ctx.db.query("users").withIndex("by_clerkId", (q) => q.eq("clerkId", identity.subject)).unique();
    if (!user) return [];
    if (args.subjectId) {
      return await ctx.db.query("flashcards").withIndex("by_subjectId", (q) => q.eq("subjectId", args.subjectId)).collect();
    }
    return await ctx.db.query("flashcards").withIndex("by_userId", (q) => q.eq("userId", user._id)).collect();
  },
});

export const getDue = query({
  args: {},
  handler: async (ctx) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return [];
    const user = await ctx.db.query("users").withIndex("by_clerkId", (q) => q.eq("clerkId", identity.subject)).unique();
    if (!user) return [];
    const now = Date.now();
    return await ctx.db.query("flashcards").withIndex("by_userId", (q) => q.eq("userId", user._id)).filter((q) => q.lt(q.field("nextReview"), now)).collect();
  },
});

export const create = mutation({
  args: { subjectId: v.optional(v.id("subjects")), front: v.string(), back: v.string() },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) throw new Error("Not authenticated");
    const user = await ctx.db.query("users").withIndex("by_clerkId", (q) => q.eq("clerkId", identity.subject)).unique();
    if (!user) throw new Error("User not found");
    return await ctx.db.insert("flashcards", {
      userId: user._id, subjectId: args.subjectId, front: args.front, back: args.back,
      interval: 0, repetitions: 0, easeFactor: 2.5, nextReview: Date.now(),
      lastReviewed: undefined, status: "new", createdAt: Date.now(),
    });
  },
});

export const review = mutation({
  args: { id: v.id("flashcards"), quality: v.number() },
  handler: async (ctx, args) => {
    const card = await ctx.db.get(args.id);
    if (!card) throw new Error("Card not found");
    const res = calculateSM2(card.repetitions, card.easeFactor, card.interval, args.quality);
    const status = res.repetitions === 0 ? "learning" : res.repetitions >= 5 ? "mastered" : "review";
    await ctx.db.patch(args.id, {
      interval: res.interval, repetitions: res.repetitions, easeFactor: res.easeFactor,
      nextReview: Date.now() + res.interval * 24 * 60 * 60 * 1000,
      lastReviewed: Date.now(), status,
    });
  },
});
FLC

cat > convex/quizzes.ts << 'QUZ'
import { v } from "convex/values";
import { query, mutation } from "./_generated/server";

export const list = query({
  args: { subjectId: v.optional(v.id("subjects")) },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return [];
    const user = await ctx.db.query("users").withIndex("by_clerkId", (q) => q.eq("clerkId", identity.subject)).unique();
    if (!user) return [];
    return await ctx.db.query("quizzes").withIndex("by_userId", (q) => q.eq("userId", user._id)).collect();
  },
});

export const create = mutation({
  args: {
    subjectId: v.optional(v.id("subjects")),
    title: v.string(),
    questions: v.array(v.object({
      question: v.string(),
      options: v.array(v.string()),
      correctIndex: v.number(),
      explanation: v.optional(v.string()),
    })),
    generatedBy: v.union(v.literal("user"), v.literal("ai")),
  },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) throw new Error("Not authenticated");
    const user = await ctx.db.query("users").withIndex("by_clerkId", (q) => q.eq("clerkId", identity.subject)).unique();
    if (!user) throw new Error("User not found");
    return await ctx.db.insert("quizzes", {
      userId: user._id, subjectId: args.subjectId, title: args.title,
      questions: args.questions, generatedBy: args.generatedBy, createdAt: Date.now(),
    });
  },
});

export const submitResult = mutation({
  args: {
    quizId: v.id("quizzes"), score: v.number(), totalQuestions: v.number(),
    answers: v.array(v.object({
      questionIndex: v.number(), selectedIndex: v.number(), isCorrect: v.boolean(),
    })),
    timeSpent: v.optional(v.number()),
  },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) throw new Error("Not authenticated");
    const user = await ctx.db.query("users").withIndex("by_clerkId", (q) => q.eq("clerkId", identity.subject)).unique();
    if (!user) throw new Error("User not found");
    return await ctx.db.insert("quizResults", {
      userId: user._id, quizId: args.quizId, score: args.score,
      totalQuestions: args.totalQuestions, answers: args.answers,
      timeSpent: args.timeSpent, createdAt: Date.now(),
    });
  },
});
QUZ

cat > convex/studySessions.ts << 'SES'
import { v } from "convex/values";
import { query, mutation } from "./_generated/server";

export const list = query({
  args: {},
  handler: async (ctx) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return [];
    const user = await ctx.db.query("users").withIndex("by_clerkId", (q) => q.eq("clerkId", identity.subject)).unique();
    if (!user) return [];
    return await ctx.db.query("studySessions").withIndex("by_userId", (q) => q.eq("userId", user._id)).order("desc").collect();
  },
});

export const start = mutation({
  args: { subjectId: v.optional(v.id("subjects")), type: v.union(v.literal("focus"), v.literal("review"), v.literal("quiz"), v.literal("reading")) },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) throw new Error("Not authenticated");
    const user = await ctx.db.query("users").withIndex("by_clerkId", (q) => q.eq("clerkId", identity.subject)).unique();
    if (!user) throw new Error("User not found");
    return await ctx.db.insert("studySessions", {
      userId: user._id, subjectId: args.subjectId, startTime: Date.now(),
      endTime: undefined, duration: undefined, type: args.type, notes: undefined, createdAt: Date.now(),
    });
  },
});

export const end = mutation({
  args: { id: v.id("studySessions"), notes: v.optional(v.string()) },
  handler: async (ctx, args) => {
    const session = await ctx.db.get(args.id);
    if (!session) throw new Error("Session not found");
    const endTime = Date.now();
    const duration = Math.round((endTime - session.startTime) / 60000);
    await ctx.db.patch(args.id, { endTime, duration, notes: args.notes });
    const user = await ctx.db.get(session.userId);
    if (user) {
      const today = new Date().toDateString();
      const lastDate = user.lastStudyDate ? new Date(user.lastStudyDate).toDateString() : null;
      if (lastDate !== today) {
        const yesterday = new Date();
        yesterday.setDate(yesterday.getDate() - 1);
        const newStreak = lastDate === yesterday.toDateString() ? (user.streak ?? 0) + 1 : 1;
        await ctx.db.patch(user._id, { streak: newStreak, lastStudyDate: Date.now() });
      }
    }
  },
});

export const getTodayStats = query({
  args: {},
  handler: async (ctx) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return { sessions: 0, minutes: 0 };
    const user = await ctx.db.query("users").withIndex("by_clerkId", (q) => q.eq("clerkId", identity.subject)).unique();
    if (!user) return { sessions: 0, minutes: 0 };
    const startOfDay = new Date();
    startOfDay.setHours(0, 0, 0, 0);
    const sessions = await ctx.db.query("studySessions").withIndex("by_userId", (q) => q.eq("userId", user._id)).filter((q) => q.gt(q.field("startTime"), startOfDay.getTime())).collect();
    const minutes = sessions.reduce((acc, s) => acc + (s.duration ?? 0), 0);
    return { sessions: sessions.length, minutes };
  },
});
SES

cat > convex/botConversations.ts << 'BOT'
import { v } from "convex/values";
import { query, mutation } from "./_generated/server";

export const list = query({
  args: {},
  handler: async (ctx) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return [];
    const user = await ctx.db.query("users").withIndex("by_clerkId", (q) => q.eq("clerkId", identity.subject)).unique();
    if (!user) return [];
    return await ctx.db.query("botConversations").withIndex("by_userId", (q) => q.eq("userId", user._id)).order("desc").collect();
  },
});

export const create = mutation({
  args: { botType: v.union(v.literal("gemini"), v.literal("perplexity"), v.literal("claude")), title: v.string(), subjectId: v.optional(v.id("subjects")) },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) throw new Error("Not authenticated");
    const user = await ctx.db.query("users").withIndex("by_clerkId", (q) => q.eq("clerkId", identity.subject)).unique();
    if (!user) throw new Error("User not found");
    return await ctx.db.insert("botConversations", {
      userId: user._id, subjectId: args.subjectId, botType: args.botType,
      title: args.title, messages: [], createdAt: Date.now(), updatedAt: Date.now(),
    });
  },
});

export const addMessage = mutation({
  args: { id: v.id("botConversations"), role: v.union(v.literal("user"), v.literal("assistant")), content: v.string() },
  handler: async (ctx, args) => {
    const conv = await ctx.db.get(args.id);
    if (!conv) throw new Error("Conversation not found");
    const messages = [...conv.messages, { role: args.role, content: args.content, timestamp: Date.now() }];
    await ctx.db.patch(args.id, { messages, updatedAt: Date.now() });
  },
});
BOT

echo "✅ Flashcards + Quizzes + Sessions + Bots créés"
cat > convex/geminiActions.ts << 'GEM'
import { v } from "convex/values";
import { action } from "./_generated/server";

const GEMINI_API_KEY = process.env.GEMINI_API_KEY;

export const generateContent = action({
  args: { prompt: v.string(), context: v.optional(v.string()) },
  handler: async (_ctx, args) => {
    if (!GEMINI_API_KEY) throw new Error("Gemini API key not configured");
    const response = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=${GEMINI_API_KEY}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          contents: [{ parts: [{ text: args.context ? `Context: ${args.context}\n\n${args.prompt}` : args.prompt }] }]
        }),
      }
    );
    if (!response.ok) throw new Error(`Gemini API error: ${response.status}`);
    const data = await response.json();
    return data.candidates?.[0]?.content?.parts?.[0]?.text ?? "No response";
  },
});

export const generateFlashcards = action({
  args: { text: v.string() },
  handler: async (_ctx, args) => {
    const prompt = `Generate flashcards from this text. Return ONLY a JSON array of objects with "front" and "back" fields. Text: ${args.text}`;
    const result = await generateContent.handler(_ctx, { prompt });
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
    const result = await generateContent.handler(_ctx, { prompt });
    try {
      const jsonMatch = result.match(/\[[\s\S]*\]/);
      return jsonMatch ? JSON.parse(jsonMatch[0]) : [];
    } catch { return []; }
  },
});
GEM

cat > convex/elevenLabsActions.ts << 'ELV'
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
ELV

cat > convex/multiBotActions.ts << 'MUL'
import { v } from "convex/values";
import { action } from "./_generated/server";

const PERPLEXITY_API_KEY = process.env.PERPLEXITY_API_KEY;
const ANTHROPIC_API_KEY = process.env.ANTHROPIC_API_KEY;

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

async function handleGemini(ctx, message, history) {
  const { generateContent } = await import("./geminiActions");
  const context = history?.map(h => `${h.role}: ${h.content}`).join("\n");
  return await generateContent.handler(ctx, { prompt: message, context });
}

async function handlePerplexity(_ctx, message, _history) {
  if (!PERPLEXITY_API_KEY) throw new Error("Perplexity API key not configured");
  const response = await fetch("https://api.perplexity.ai/chat/completions", {
    method: "POST",
    headers: { "Content-Type": "application/json", "Authorization": `Bearer ${PERPLEXITY_API_KEY}` },
    body: JSON.stringify({ model: "llama-3.1-sonar-small-128k-online", messages: [{ role: "user", content: message }] }),
  });
  const data = await response.json();
  return data.choices?.[0]?.message?.content ?? "No response";
}

async function handleClaude(_ctx, message, history) {
  if (!ANTHROPIC_API_KEY) throw new Error("Anthropic API key not configured");
  const messages = history?.map(h => ({ role: h.role, content: h.content })) ?? [];
  messages.push({ role: "user", content: message });
  const response = await fetch("https://api.anthropic.com/v1/messages", {
    method: "POST",
    headers: { "Content-Type": "application/json", "x-api-key": ANTHROPIC_API_KEY, "anthropic-version": "2023-06-01" },
    body: JSON.stringify({ model: "claude-3-haiku-20240307", max_tokens: 1024, messages }),
  });
  const data = await response.json();
  return data.content?.[0]?.text ?? "No response";
}
MUL

cat > convex/documentProcessor.ts << 'DOC'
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
DOC

cat > convex/notifications.ts << 'NOT'
import { v } from "convex/values";
import { query, mutation } from "./_generated/server";

export const list = query({
  args: {},
  handler: async (ctx) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return [];
    const user = await ctx.db.query("users").withIndex("by_clerkId", (q) => q.eq("clerkId", identity.subject)).unique();
    if (!user) return [];
    return await ctx.db.query("notifications").withIndex("by_userId", (q) => q.eq("userId", user._id)).order("desc").collect();
  },
});

export const markRead = mutation({
  args: { id: v.id("notifications") },
  handler: async (ctx, args) => { await ctx.db.patch(args.id, { read: true }); },
});

export const create = mutation({
  args: { title: v.string(), body: v.string(), type: v.union(v.literal("reminder"), v.literal("achievement"), v.literal("streak")), scheduledAt: v.optional(v.number()) },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) throw new Error("Not authenticated");
    const user = await ctx.db.query("users").withIndex("by_clerkId", (q) => q.eq("clerkId", identity.subject)).unique();
    if (!user) throw new Error("User not found");
    return await ctx.db.insert("notifications", {
      userId: user._id, title: args.title, body: args.body, type: args.type,
      read: false, scheduledAt: args.scheduledAt ?? Date.now(), createdAt: Date.now(),
    });
  },
});
NOT

cat > convex/crons.ts << 'CRN'
import { cronJobs } from "./_generated/api";

cronJobs.daily("daily-study-reminder", { hourUTC: 9, minuteUTC: 0 }, async (ctx) => {
  await ctx.runAction(internal.notifications.create, {
    title: "Time to study!", body: "Don't break your streak. Start a session now.", type: "reminder",
  });
});

cronJobs.weekly("weekly-report", { hourUTC: 10, minuteUTC: 0, dayOfWeek: "sunday" }, async (ctx) => {
  await ctx.runAction(internal.notifications.create, {
    title: "Weekly Study Report", body: "Check out your progress this week!", type: "reminder",
  });
});
CRN

echo "✅ AI Actions + Notifications + Crons créés"
cat > src/constants/colors.ts << 'COL'
export const Colors = {
  bg: { primary: "#0a0a0f", secondary: "#12121f", tertiary: "#1a1a2e", elevated: "#23233a" },
  glass: { white: "rgba(255,255,255,0.08)", whiteStrong: "rgba(255,255,255,0.15)", border: "rgba(255,255,255,0.12)", borderStrong: "rgba(255,255,255,0.25)", highlight: "rgba(255,255,255,0.35)" },
  accent: { teal: "#4ECDC4", coral: "#FF6B6B", sky: "#45B7D1", mint: "#96CEB4", gold: "#FFD93D", lavender: "#A78BFA", rose: "#FB7185" },
  text: { primary: "#FFFFFF", secondary: "rgba(255,255,255,0.7)", tertiary: "rgba(255,255,255,0.45)", inverse: "#0a0a0f" },
  gradients: { teal: ["#4ECDC4","#45B7D1"] as const, coral: ["#FF6B6B","#FF8E8E"] as const, sunset: ["#FF6B6B","#FFD93D"] as const, aurora: ["#4ECDC4","#A78BFA","#FF6B6B"] as const, glass: ["rgba(255,255,255,0.1)","rgba(255,255,255,0.05)"] as const },
  success: "#4ECDC4", warning: "#FFD93D", error: "#FF6B6B", info: "#45B7D1",
};

export const Shadows = {
  glass: { shadowColor: "#000", shadowOffset: { width: 0, height: 8 }, shadowOpacity: 0.4, shadowRadius: 24, elevation: 12 },
  soft: { shadowColor: "#000", shadowOffset: { width: 0, height: 4 }, shadowOpacity: 0.2, shadowRadius: 12, elevation: 6 },
  glow: (color: string) => ({ shadowColor: color, shadowOffset: { width: 0, height: 0 }, shadowOpacity: 0.5, shadowRadius: 20, elevation: 0 }),
};
COL

cat > src/constants/config.ts << 'CFG'
export const API_KEYS = { GEMINI: process.env.EXPO_PUBLIC_GEMINI_KEY ?? "", PERPLEXITY: process.env.EXPO_PUBLIC_PERPLEXITY_KEY ?? "", CLAUDE: process.env.EXPO_PUBLIC_CLAUDE_KEY ?? "", ELEVENLABS: process.env.EXPO_PUBLIC_ELEVENLABS_KEY ?? "" };
export const QUOTAS = { gemini: { daily: 1500, used: 0 }, perplexity: { daily: 100, used: 0 }, claude: { daily: 50, used: 0 }, elevenLabs: { monthly: 10000, used: 0 } };
export const APP_CONFIG = { dailyGoalDefault: 60, maxFlashcardsPerSession: 50, maxQuizQuestions: 20, audioQuality: "high" };
CFG

cat > src/components/ui/LiquidGlass.tsx << 'LQD'
import React from "react";
import { View, ViewStyle, StyleProp, StyleSheet, AccessibilityInfo } from "react-native";
import { LinearGradient } from "expo-linear-gradient";
import { BlurView } from "expo-blur";
import { Colors, Shadows } from "@/constants/colors";

interface Props { children: React.ReactNode; style?: StyleProp<ViewStyle>; accentColor?: string; intensity?: "low"|"medium"|"high"; borderGlow?: boolean; innerHighlight?: boolean; }
export const LiquidGlass: React.FC<Props> = ({ children, style, accentColor, intensity="medium", borderGlow=true, innerHighlight=true }) => {
  const [reduceTransparency, setReduceTransparency] = React.useState(false);
  React.useEffect(() => { AccessibilityInfo.isReduceTransparencyEnabled().then(setReduceTransparency); }, []);
  if (reduceTransparency) return <View style={[styles.fallback, { backgroundColor: Colors.bg.tertiary }, style]}>{children}</View>;
  const op = { low: { bg: 0.04, border: 0.08, blur: 30 }, medium: { bg: 0.08, border: 0.15, blur: 50 }, high: { bg: 0.15, border: 0.3, blur: 80 } }[intensity];
  return (
    <View style={[styles.container, style]}>
      <BlurView intensity={op.blur} tint="dark" style={StyleSheet.absoluteFill} experimentalBlurMethod="dimezisBlurView" />
      <View style={[styles.surface, { backgroundColor: `rgba(255,255,255,${op.bg})`, borderColor: accentColor ? `${accentColor}40` : `rgba(255,255,255,${op.border})`, borderWidth: 1.5 }, accentColor && borderGlow ? Shadows.glow(accentColor) : Shadows.glass]}>
        {innerHighlight && <LinearGradient colors={[`rgba(255,255,255,${op.border})`, "rgba(255,255,255,0)", "rgba(255,255,255,0)", `rgba(255,255,255,${op.border*0.5})`]} locations={[0,0.25,0.75,1]} start={{x:0,y:0}} end={{x:1,y:1}} style={StyleSheet.absoluteFill} />}
        {innerHighlight && <View style={[styles.meniscus, { backgroundColor: `rgba(255,255,255,${op.border*2})`, opacity: 0.5 }]} />}
        {accentColor && borderGlow && <View style={[StyleSheet.absoluteFill, { borderRadius: 24, borderWidth: 1, borderColor: accentColor, opacity: 0.3 }]} />}
        <View style={styles.content}>{children}</View>
      </View>
    </View>
  );
};
const styles = StyleSheet.create({ container: { position: "relative", overflow: "hidden" }, fallback: { borderRadius: 24, padding: 20 }, surface: { borderRadius: 24, overflow: "hidden", position: "relative" }, meniscus: { position: "absolute", top: 0, left: "20%", right: "20%", height: 1.5, borderRadius: 1 }, content: { padding: 20, zIndex: 10 } });
LQD

cat > src/components/ui/Button.tsx << 'BTN'
import React from "react";
import { Pressable, Text, StyleSheet, ActivityIndicator } from "react-native";
import { LiquidGlass } from "./LiquidGlass";
import { Colors } from "@/constants/colors";

interface Props { title: string; onPress: () => void; variant?: "primary"|"secondary"|"ghost"; loading?: boolean; disabled?: boolean; }
export const Button: React.FC<Props> = ({ title, onPress, variant="primary", loading, disabled }) => {
  const isPrimary = variant === "primary";
  return (
    <Pressable onPress={onPress} disabled={disabled || loading}>
      <LiquidGlass intensity={isPrimary ? "high" : "low"} accentColor={isPrimary ? Colors.accent.teal : undefined} borderGlow={isPrimary} style={{ opacity: disabled ? 0.5 : 1 }}>
        <Text style={[styles.text, isPrimary && styles.primary]}>{loading ? <ActivityIndicator color={Colors.text.primary} /> : title}</Text>
      </LiquidGlass>
    </Pressable>
  );
};
const styles = StyleSheet.create({ text: { color: Colors.text.primary, fontSize: 16, fontWeight: "600", textAlign: "center", paddingVertical: 12 }, primary: { color: Colors.accent.teal } });
BTN

cat > src/components/ui/Card.tsx << 'CRD'
import React from "react";
import { View, Text, StyleSheet } from "react-native";
import { LiquidGlass } from "./LiquidGlass";
import { Colors } from "@/constants/colors";

interface Props { title?: string; subtitle?: string; children?: React.ReactNode; accentColor?: string; }
export const Card: React.FC<Props> = ({ title, subtitle, children, accentColor }) => (
  <LiquidGlass intensity="medium" accentColor={accentColor}>
    {title && <Text style={styles.title}>{title}</Text>}
    {subtitle && <Text style={styles.subtitle}>{subtitle}</Text>}
    {children}
  </LiquidGlass>
);
const styles = StyleSheet.create({ title: { color: Colors.text.primary, fontSize: 16, fontWeight: "700", marginBottom: 4 }, subtitle: { color: Colors.text.tertiary, fontSize: 13, marginBottom: 12 } });
CRD

cat > src/components/ui/Input.tsx << 'INP'
import React from "react";
import { TextInput, TextInputProps, StyleSheet } from "react-native";
import { LiquidGlass } from "./LiquidGlass";
import { Colors } from "@/constants/colors";

export const Input: React.FC<TextInputProps> = (props) => (
  <LiquidGlass intensity="low" borderGlow={false} innerHighlight={false}>
    <TextInput placeholderTextColor={Colors.text.tertiary} style={styles.input} {...props} />
  </LiquidGlass>
);
const styles = StyleSheet.create({ input: { color: Colors.text.primary, fontSize: 16, paddingVertical: 12, paddingHorizontal: 16 } });
INP

cat > src/components/ui/ProgressRing.tsx << 'PRG'
import React from "react";
import { View, Text, StyleSheet } from "react-native";
import Svg, { Circle } from "react-native-svg";
import { Colors } from "@/constants/colors";

interface Props { progress: number; size?: number; strokeWidth?: number; color?: string; children?: React.ReactNode; }
export const ProgressRing: React.FC<Props> = ({ progress, size=80, strokeWidth=8, color=Colors.accent.teal, children }) => {
  const radius = (size - strokeWidth) / 2;
  const circumference = radius * 2 * Math.PI;
  const offset = circumference - progress * circumference;
  return (
    <View style={[styles.container, { width: size, height: size }]}>
      <Svg width={size} height={size} style={StyleSheet.absoluteFill}>
        <Circle cx={size/2} cy={size/2} r={radius} stroke="rgba(255,255,255,0.1)" strokeWidth={strokeWidth} fill="none" />
        <Circle cx={size/2} cy={size/2} r={radius} stroke={color} strokeWidth={strokeWidth} fill="none" strokeDasharray={circumference} strokeDashoffset={offset} strokeLinecap="round" rotation="-90" originX={size/2} originY={size/2} />
      </Svg>
      <View style={styles.content}>{children}</View>
    </View>
  );
};
const styles = StyleSheet.create({ container: { justifyContent: "center", alignItems: "center" }, content: { position: "absolute", justifyContent: "center", alignItems: "center" } });
PRG

cat > src/components/features/FlashcardReview.tsx << 'FLR'
import React, { useState } from "react";
import { View, Text, Pressable, StyleSheet, Animated } from "react-native";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { Button } from "@/components/ui/Button";
import { Colors } from "@/constants/colors";
import { useFlashcards } from "@/hooks/useFlashcards";

export const FlashcardReview: React.FC<{ subjectId?: string }> = ({ subjectId }) => {
  const { dueCards, reviewCard } = useFlashcards(subjectId);
  const [currentIndex, setCurrentIndex] = useState(0);
  const [flipped, setFlipped] = useState(false);
  const flipAnim = useState(new Animated.Value(0))[0];

  const currentCard = dueCards[currentIndex];
  const flip = () => { Animated.spring(flipAnim, { toValue: flipped ? 0 : 1, useNativeDriver: true, friction: 8 }).start(); setFlipped(!flipped); };
  const handleReview = (quality: number) => { if (currentCard) reviewCard(currentCard._id, quality); setFlipped(false); flipAnim.setValue(0); setCurrentIndex(p => p + 1); };

  if (!currentCard) return <LiquidGlass intensity="medium" style={styles.empty}><Text style={styles.emptyText}>All caught up! 🎉</Text></LiquidGlass>;

  const frontInt = flipAnim.interpolate({ inputRange: [0,1], outputRange: ["0deg","180deg"] });
  const backInt = flipAnim.interpolate({ inputRange: [0,1], outputRange: ["180deg","360deg"] });

  return (
    <View style={styles.container}>
      <View style={styles.progress}><Text style={styles.progressText}>{currentIndex + 1} / {dueCards.length}</Text></View>
      <Pressable onPress={flip}>
        <Animated.View style={{ transform: [{ rotateY: frontInt }] }}>
          <LiquidGlass intensity="high" accentColor={Colors.accent.teal}><View style={styles.card}><Text style={styles.cardText}>{currentCard.front}</Text><Text style={styles.hint}>Tap to flip</Text></View></LiquidGlass>
        </Animated.View>
        <Animated.View style={[StyleSheet.absoluteFill, { transform: [{ rotateY: backInt }] }, flipped ? styles.visible : styles.hidden]} pointerEvents={flipped ? "auto" : "none"}>
          <LiquidGlass intensity="high" accentColor={Colors.accent.coral}><View style={styles.card}><Text style={styles.cardText}>{currentCard.back}</Text></View></LiquidGlass>
        </Animated.View>
      </Pressable>
      {flipped && (
        <View style={styles.buttons}>
          <Button title="Again (1)" onPress={() => handleReview(1)} variant="ghost" />
          <Button title="Hard (3)" onPress={() => handleReview(3)} variant="secondary" />
          <Button title="Good (4)" onPress={() => handleReview(4)} variant="primary" />
          <Button title="Easy (5)" onPress={() => handleReview(5)} variant="primary" />
        </View>
      )}
    </View>
  );
};
const styles = StyleSheet.create({ container: { flex: 1, padding: 20 }, progress: { alignItems: "center", marginBottom: 20 }, progressText: { color: Colors.text.secondary, fontSize: 14, fontWeight: "600" }, card: { minHeight: 200, justifyContent: "center", alignItems: "center", padding: 24 }, cardText: { color: Colors.text.primary, fontSize: 20, fontWeight: "600", textAlign: "center" }, hint: { color: Colors.text.tertiary, fontSize: 12, marginTop: 16 }, buttons: { flexDirection: "row", justifyContent: "space-between", marginTop: 24, gap: 8 }, empty: { padding: 40, alignItems: "center", margin: 20 }, emptyText: { color: Colors.text.primary, fontSize: 18, fontWeight: "700" }, hidden: { opacity: 0 }, visible: { opacity: 1 } });
FLR

echo "✅ Constants + UI + Features créés"
cat > 'src/app/(tabs)/notes.tsx' << 'NOT'
import React, { useState } from "react";
import { View, Text, FlatList, Pressable, StyleSheet } from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { NoteEditor } from "@/components/features/NoteEditor";
import { Colors } from "@/constants/colors";
import { useNotes } from "@/hooks/useNotes";

export default function NotesScreen() {
  const { notes, createNote } = useNotes();
  const [editing, setEditing] = useState(false);

  return (
    <SafeAreaView style={styles.container} edges={["top"]}>
      <Text style={styles.title}>Notes</Text>
      {editing ? (
        <NoteEditor onSave={(title, content) => { createNote({ title, content }); setEditing(false); }} />
      ) : (
        <>
          <Pressable onPress={() => setEditing(true)}>
            <LiquidGlass intensity="medium" style={styles.newNote}>
              <Text style={styles.newNoteText}>+ New Note</Text>
            </LiquidGlass>
          </Pressable>
          <FlatList
            data={notes}
            keyExtractor={(item) => item._id}
            renderItem={({ item }) => (
              <LiquidGlass intensity="low" style={styles.note}>
                <Text style={styles.noteTitle}>{item.title}</Text>
                <Text style={styles.notePreview} numberOfLines={2}>{item.content}</Text>
              </LiquidGlass>
            )}
          />
        </>
      )}
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: Colors.bg.primary, padding: 20 },
  title: { color: Colors.text.primary, fontSize: 28, fontWeight: "800", marginBottom: 20 },
  newNote: { padding: 16, alignItems: "center", marginBottom: 16 },
  newNoteText: { color: Colors.accent.teal, fontSize: 16, fontWeight: "600" },
  note: { padding: 16, marginBottom: 12 },
  noteTitle: { color: Colors.text.primary, fontSize: 16, fontWeight: "700", marginBottom: 4 },
  notePreview: { color: Colors.text.tertiary, fontSize: 14 },
});
NOT

cat > 'src/app/(tabs)/ai.tsx' << 'AI'
import React, { useState } from "react";
import { View, Text, Pressable, FlatList, StyleSheet } from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { BotSelector } from "@/components/features/BotSelector";
import { QuotaIndicator } from "@/components/features/QuotaIndicator";
import { Colors } from "@/constants/colors";
import { useRouter } from "expo-router";
import { useMutation, useQuery } from "convex/react";
import { api } from "@convex/api";

export default function AIScreen() {
  const router = useRouter();
  const [selectedBot, setSelectedBot] = useState("gemini");
  const conversations = useQuery(api.botConversations.list);
  const createConversation = useMutation(api.botConversations.create);

  const startChat = async () => {
    const id = await createConversation({ botType: selectedBot as any, title: `New ${selectedBot} chat` });
    router.push(`/chat/${id}`);
  };

  return (
    <SafeAreaView style={styles.container} edges={["top"]}>
      <Text style={styles.title}>AI Space</Text>
      <BotSelector selected={selectedBot} onSelect={setSelectedBot} />
      <Pressable onPress={startChat}>
        <LiquidGlass intensity="high" accentColor={Colors.accent.teal} style={styles.newChat}>
          <Text style={styles.newChatText}>Start New Chat</Text>
        </LiquidGlass>
      </Pressable>
      <Text style={styles.section}>Recent Conversations</Text>
      <FlatList
        data={conversations ?? []}
        keyExtractor={(item) => item._id}
        renderItem={({ item }) => (
          <Pressable onPress={() => router.push(`/chat/${item._id}`)}>
            <LiquidGlass intensity="low" style={styles.conversation}>
              <Text style={styles.convTitle}>{item.title}</Text>
              <Text style={styles.convBot}>{item.botType}</Text>
            </LiquidGlass>
          </Pressable>
        )}
      />
      <QuotaIndicator />
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: Colors.bg.primary, padding: 20 },
  title: { color: Colors.text.primary, fontSize: 28, fontWeight: "800", marginBottom: 16 },
  newChat: { padding: 16, alignItems: "center", marginVertical: 16 },
  newChatText: { color: Colors.accent.teal, fontSize: 16, fontWeight: "700" },
  section: { color: Colors.text.secondary, fontSize: 14, fontWeight: "600", marginBottom: 12 },
  conversation: { padding: 16, marginBottom: 8 },
  convTitle: { color: Colors.text.primary, fontSize: 15, fontWeight: "600" },
  convBot: { color: Colors.text.tertiary, fontSize: 12, marginTop: 4, textTransform: "capitalize" },
});
AI

cat > 'src/app/(tabs)/library.tsx' << 'LIB'
import React from "react";
import { View, Text, FlatList, Pressable, StyleSheet } from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { Colors } from "@/constants/colors";
import { useSubjects } from "@/hooks/useSubjects";
import { useRouter } from "expo-router";

export default function LibraryScreen() {
  const { subjects } = useSubjects();
  const router = useRouter();

  return (
    <SafeAreaView style={styles.container} edges={["top"]}>
      <Text style={styles.title}>Library</Text>
      <FlatList
        data={subjects}
        numColumns={2}
        keyExtractor={(item) => item._id}
        columnWrapperStyle={styles.row}
        renderItem={({ item }) => (
          <Pressable style={styles.subjectWrapper} onPress={() => router.push(`/subject/${item._id}`)}>
            <LiquidGlass intensity="medium" accentColor={item.color} style={styles.subject}>
              <View style={[styles.icon, { backgroundColor: item.color }]} />
              <Text style={styles.subjectName}>{item.name}</Text>
              <Text style={styles.subjectDesc} numberOfLines={2}>{item.description}</Text>
            </LiquidGlass>
          </Pressable>
        )}
      />
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: Colors.bg.primary, padding: 20 },
  title: { color: Colors.text.primary, fontSize: 28, fontWeight: "800", marginBottom: 20 },
  row: { gap: 12 },
  subjectWrapper: { flex: 1, marginBottom: 12 },
  subject: { padding: 16, alignItems: "center" },
  icon: { width: 48, height: 48, borderRadius: 24, marginBottom: 12 },
  subjectName: { color: Colors.text.primary, fontSize: 16, fontWeight: "700", textAlign: "center" },
  subjectDesc: { color: Colors.text.tertiary, fontSize: 12, textAlign: "center", marginTop: 4 },
});
LIB

cat > 'src/app/(tabs)/profile.tsx' << 'PRO'
import React from "react";
import { View, Text, Pressable, StyleSheet } from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { Colors } from "@/constants/colors";
import { useAuth } from "@/hooks/useAuth";
import { useStudySession } from "@/hooks/useStudySession";

export default function ProfileScreen() {
  const { user, signOut } = useAuth();
  const { todayStats } = useStudySession();

  return (
    <SafeAreaView style={styles.container} edges={["top"]}>
      <Text style={styles.title}>Profile</Text>
      <LiquidGlass intensity="high" style={styles.profileCard}>
        <View style={styles.avatar}>
          <Text style={styles.avatarText}>{user?.name?.charAt(0) ?? "?"}</Text>
        </View>
        <Text style={styles.name}>{user?.name ?? "Student"}</Text>
        <Text style={styles.email}>{user?.email}</Text>
      </LiquidGlass>
      <View style={styles.stats}>
        <StatCard title="Streak" value={`${user?.streak ?? 0} days`} />
        <StatCard title="Today" value={`${todayStats.minutes}m`} />
      </View>
      <Pressable onPress={() => signOut?.()}>
        <LiquidGlass intensity="low" style={styles.logout}>
          <Text style={styles.logoutText}>Sign Out</Text>
        </LiquidGlass>
      </Pressable>
    </SafeAreaView>
  );
}

function StatCard({ title, value }: { title: string; value: string }) {
  return (
    <LiquidGlass intensity="medium" style={styles.statCard}>
      <Text style={styles.statTitle}>{title}</Text>
      <Text style={styles.statValue}>{value}</Text>
    </LiquidGlass>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: Colors.bg.primary, padding: 20 },
  title: { color: Colors.text.primary, fontSize: 28, fontWeight: "800", marginBottom: 20 },
  profileCard: { padding: 24, alignItems: "center", marginBottom: 20 },
  avatar: { width: 80, height: 80, borderRadius: 40, backgroundColor: Colors.accent.teal, justifyContent: "center", alignItems: "center", marginBottom: 12 },
  avatarText: { color: Colors.text.inverse, fontSize: 32, fontWeight: "800" },
  name: { color: Colors.text.primary, fontSize: 20, fontWeight: "700" },
  email: { color: Colors.text.tertiary, fontSize: 14, marginTop: 4 },
  stats: { flexDirection: "row", gap: 12, marginBottom: 20 },
  statCard: { flex: 1, padding: 16, alignItems: "center" },
  statTitle: { color: Colors.text.secondary, fontSize: 12, fontWeight: "600" },
  statValue: { color: Colors.text.primary, fontSize: 24, fontWeight: "800", marginTop: 4 },
  logout: { padding: 16, alignItems: "center" },
  logoutText: { color: Colors.error, fontSize: 16, fontWeight: "600" },
});
PRO

cat > src/app/subject/[id].tsx << 'SUBJ'
import React from "react";
import { View, Text, ScrollView, StyleSheet } from "react-native";
import { useLocalSearchParams } from "expo-router";
import { SafeAreaView } from "react-native-safe-area-context";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { FlashcardReview } from "@/components/features/FlashcardReview";
import { NoteEditor } from "@/components/features/NoteEditor";
import { Colors } from "@/constants/colors";
import { useSubjects } from "@/hooks/useSubjects";
import { useNotes } from "@/hooks/useNotes";

export default function SubjectScreen() {
  const { id } = useLocalSearchParams();
  const { subjects } = useSubjects();
  const { createNote } = useNotes(id as string);
  const subject = subjects.find((s) => s._id === id);

  if (!subject) return null;

  return (
    <SafeAreaView style={styles.container} edges={["top"]}>
      <ScrollView>
        <Text style={[styles.title, { color: subject.color }]}>{subject.name}</Text>
        <LiquidGlass intensity="medium" style={styles.section}>
          <Text style={styles.sectionTitle}>Flashcards</Text>
          <FlashcardReview subjectId={id as string} />
        </LiquidGlass>
        <LiquidGlass intensity="low" style={styles.section}>
          <Text style={styles.sectionTitle}>Quick Note</Text>
          <NoteEditor onSave={(title, content) => { createNote({ title, content, subjectId: id as any }); }} />
        </LiquidGlass>
      </ScrollView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: Colors.bg.primary },
  title: { fontSize: 28, fontWeight: "800", padding: 20 },
  section: { margin: 20, marginTop: 0, padding: 16 },
  sectionTitle: { color: Colors.text.primary, fontSize: 18, fontWeight: "700", marginBottom: 16 },
});
SUBJ

cat > src/app/chat/[id].tsx << 'CHT'
import React from "react";
import { View, StyleSheet } from "react-native";
import { useLocalSearchParams } from "expo-router";
import { SafeAreaView } from "react-native-safe-area-context";
import { ChatBot } from "@/components/features/ChatBot";
import { Colors } from "@/constants/colors";

export default function ChatScreen() {
  const { id } = useLocalSearchParams();
  return (
    <SafeAreaView style={styles.container} edges={["top"]}>
      <ChatBot conversationId={id as string} />
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: Colors.bg.primary },
});
CHT

cat > src/app/+not-found.tsx << 'NFD'
import React from "react";
import { View, Text, StyleSheet } from "react-native";
import { Link } from "expo-router";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { Colors } from "@/constants/colors";

export default function NotFoundScreen() {
  return (
    <View style={styles.container}>
      <LiquidGlass intensity="high">
        <Text style={styles.title}>404</Text>
        <Text style={styles.subtitle}>Page not found</Text>
        <Link href="/" style={styles.link}><Text style={styles.linkText}>Go Home</Text></Link>
      </LiquidGlass>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: Colors.bg.primary, justifyContent: "center", alignItems: "center", padding: 20 },
  title: { color: Colors.text.primary, fontSize: 48, fontWeight: "800" },
  subtitle: { color: Colors.text.secondary, fontSize: 18, marginVertical: 12 },
  link: { marginTop: 20 },
  linkText: { color: Colors.accent.teal, fontSize: 16, fontWeight: "600" },
});
NFD

cat > src/hooks/useSubjects.ts << 'HKSU'
import { useQuery, useMutation } from "convex/react";
import { api } from "@convex/api";

export const useSubjects = () => {
  const subjects = useQuery(api.subjects.list);
  const create = useMutation(api.subjects.create);
  return { subjects: subjects ?? [], createSubject: create };
};
HKSU

cat > src/hooks/useNotes.ts << 'HKNO'
import { useQuery, useMutation } from "convex/react";
import { api } from "@convex/api";

export const useNotes = (subjectId?: string) => {
  const notes = useQuery(api.notes.list, subjectId ? { subjectId: subjectId as any } : {});
  const create = useMutation(api.notes.create);
  const update = useMutation(api.notes.update);
  const remove = useMutation(api.notes.remove);
  return { notes: notes ?? [], createNote: create, updateNote: update, removeNote: remove };
};
HKNO

cat > src/hooks/useFlashcards.ts << 'HKFL'
import { useQuery, useMutation } from "convex/react";
import { api } from "@convex/api";

export const useFlashcards = (subjectId?: string) => {
  const flashcards = useQuery(api.flashcards.list, subjectId ? { subjectId: subjectId as any } : {});
  const dueCards = useQuery(api.flashcards.getDue);
  const create = useMutation(api.flashcards.create);
  const review = useMutation(api.flashcards.review);
  return { flashcards: flashcards ?? [], dueCards: dueCards ?? [], createFlashcard: create, reviewCard: review };
};
HKFL

cat > src/hooks/useElevenLabs.ts << 'HKEL'
import { useState } from "react";
import { useMutation } from "convex/react";
import { api } from "@convex/api";

export const useElevenLabs = () => {
  const [loading, setLoading] = useState(false);
  const [audio, setAudio] = useState<string | null>(null);
  const tts = useMutation(api.elevenLabsActions.textToSpeech);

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
HKEL

cat > src/hooks/useQuotaManager.ts << 'HKQU'
import { useState, useCallback } from "react";
import { QUOTAS } from "@/constants/config";

export const useQuotaManager = () => {
  const [quotas, setQuotas] = useState(QUOTAS);

  const useQuota = useCallback((service: keyof typeof QUOTAS) => {
    setQuotas((prev) => ({ ...prev, [service]: { ...prev[service], used: prev[service].used + 1 } }));
  }, []);

  const checkQuota = useCallback((service: keyof typeof QUOTAS) => {
    return quotas[service].used < quotas[service].limit;
  }, [quotas]);

  return { quotas, useQuota, checkQuota };
};
HKQU

cat > src/services/storage.ts << 'STO'
import * as SecureStore from "expo-secure-store";

export const Storage = {
  async set(key: string, value: string) { await SecureStore.setItemAsync(key, value); },
  async get(key: string) { return await SecureStore.getItemAsync(key); },
  async remove(key: string) { await SecureStore.deleteItemAsync(key); },
};
STO

cat > src/services/sync.ts << 'SYN'
import { useEffect } from "react";
import { useNetInfo } from "@react-native-community/netinfo";

export const useSync = () => {
  const netInfo = useNetInfo();
  useEffect(() => { if (netInfo.isConnected) console.log("Back online - syncing..."); }, [netInfo.isConnected]);
  return { isOnline: netInfo.isConnected };
};
SYN

cat > src/store/useStore.ts << 'STR'
import { create } from "zustand";

interface AppState {
  currentSubject: string | null;
  setCurrentSubject: (id: string | null) => void;
  theme: "dark" | "light";
  toggleTheme: () => void;
}

export const useStore = create<AppState>((set) => ({
  currentSubject: null,
  setCurrentSubject: (id) => set({ currentSubject: id }),
  theme: "dark",
  toggleTheme: () => set((state) => ({ theme: state.theme === "dark" ? "light" : "dark" })),
}));
STR

cat > src/utils/sm2.ts << 'SM2'
export interface SM2Card {
  interval: number;
  repetitions: number;
  easeFactor: number;
}

export function calculateSM2(card: SM2Card, quality: number): SM2Card {
  let interval = card.interval;
  let repetitions = card.repetitions;
  let easeFactor = card.easeFactor;

  if (quality >= 3) {
    if (repetitions === 0) interval = 1;
    else if (repetitions === 1) interval = 6;
    else interval = Math.round(interval * easeFactor);
    repetitions += 1;
  } else {
    repetitions = 0;
    interval = 1;
  }

  easeFactor = Math.max(1.3, easeFactor + 0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02));

  return { interval, repetitions, easeFactor };
}
SM2

cat > src/utils/date.ts << 'DAT'
export function formatDuration(minutes: number): string {
  if (minutes < 60) return `${minutes}m`;
  const h = Math.floor(minutes / 60);
  const m = minutes % 60;
  return m > 0 ? `${h}h ${m}m` : `${h}h`;
}

export function formatDate(timestamp: number): string {
  return new Date(timestamp).toLocaleDateString("en-US", { month: "short", day: "numeric" });

DAT

cat > src/utils/format.ts << 'FMT'
export function truncate(str: string, length: number): string {
  return str.length > length ? str.substring(0, length) + "..." : str;
}

export function capitalize(str: string): string {
  return str.charAt(0).toUpperCase() + str.slice(1);
}
FMT

cat > src/components/features/StudyChart.tsx << 'STC'
import React from "react";
import { View, Text, StyleSheet, Dimensions } from "react-native";
import Svg, { Rect, Defs, LinearGradient, Stop } from "react-native-svg";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { Colors } from "@/constants/colors";

const { width: SCREEN_W } = Dimensions.get("window");
const CHART_W = SCREEN_W - 80;
const CHART_H = 140;
const BAR_W = 28;
const GAP = (CHART_W - 7 * BAR_W) / 6;

const DAYS = ["M", "T", "W", "T", "F", "S", "S"];
const VALUES = [45, 70, 30, 85, 60, 90, 40];
const MAX = 100;

export const StudyChart: React.FC = () => {
  return (
    <LiquidGlass intensity="medium" accentColor={Colors.accent.gold} style={styles.container}>
      <Text style={styles.title}>Weekly Focus</Text>
      <View style={styles.chartArea}>
        <Svg width={CHART_W} height={CHART_H}>
          <Defs>
            <LinearGradient id="barGrad" x1="0" y1="0" x2="0" y2="1">
              <Stop offset="0%" stopColor="rgba(255,255,255,0.4)" />
              <Stop offset="50%" stopColor="rgba(255,255,255,0.15)" />
              <Stop offset="100%" stopColor="rgba(255,255,255,0.05)" />
            </LinearGradient>
            <LinearGradient id="topGlow" x1="0" y1="0" x2="0" y2="1">
              <Stop offset="0%" stopColor="rgba(255,255,255,0.6)" />
              <Stop offset="100%" stopColor="rgba(255,255,255,0)" />
            </LinearGradient>
          </Defs>
          {VALUES.map((val, i) => {
            const h = (val / MAX) * (CHART_H - 30);
            const x = i * (BAR_W + GAP);
            const y = CHART_H - h - 20;
            return (
              <React.Fragment key={i}>
                <Rect x={x} y={y} width={BAR_W} height={h} rx={BAR_W / 2} fill="url(#barGrad)" stroke="rgba(255,255,255,0.2)" strokeWidth={1} />
                <Rect x={x + 2} y={y} width={BAR_W - 4} height={6} rx={3} fill="url(#topGlow)" />
              </React.Fragment>
            );
          })}
        </Svg>
        <View style={styles.labels}>
          {DAYS.map((day, i) => <Text key={i} style={styles.label}>{day}</Text>)}
        </View>
      </View>
      <View style={styles.stats}>
        <View><Text style={styles.statValue}>7.2h</Text><Text style={styles.statLabel}>Avg/day</Text></View>
        <View><Text style={styles.statValue}>90%</Text><Text style={styles.statLabel}>Completion</Text></View>
        <View><Text style={styles.statValue}>12</Text><Text style={styles.statLabel}>Streak</Text></View>
      </View>
    </LiquidGlass>
  );
};

const styles = StyleSheet.create({
  container: { marginHorizontal: 20, marginVertical: 10 },
  title: { color: Colors.text.primary, fontSize: 18, fontWeight: "700", marginBottom: 16, letterSpacing: -0.5 },
  chartArea: { alignItems: "center" },
  labels: { flexDirection: "row", width: CHART_W, justifyContent: "space-between", marginTop: 8, paddingHorizontal: BAR_W / 2 - 6 },
  label: { color: Colors.text.tertiary, fontSize: 12, fontWeight: "600", width: 20, textAlign: "center" },
  stats: { flexDirection: "row", justifyContent: "space-around", marginTop: 20, paddingTop: 16, borderTopWidth: 1, borderTopColor: "rgba(255,255,255,0.08)" },
  statValue: { color: Colors.text.primary, fontSize: 20, fontWeight: "700", textAlign: "center" },
  statLabel: { color: Colors.text.tertiary, fontSize: 12, marginTop: 4, textAlign: "center" },
});
STC

cat > src/components/features/QuizPlayer.tsx << 'QZP'
import React, { useState } from "react";
import { View, Text, Pressable, StyleSheet } from "react-native";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { Button } from "@/components/ui/Button";
import { Colors } from "@/constants/colors";

interface Question {
  question: string;
  options: string[];
  correctIndex: number;
  explanation?: string;
}

export const QuizPlayer: React.FC<{ questions: Question[]; onComplete: (score: number, answers: any[]) => void }> = ({ questions, onComplete }) => {
  const [currentIndex, setCurrentIndex] = useState(0);
  const [selected, setSelected] = useState<number | null>(null);
  const [showResult, setShowResult] = useState(false);
  const [score, setScore] = useState(0);
  const [answers, setAnswers] = useState<any[]>([]);

  const current = questions[currentIndex];

  const handleSelect = (index: number) => {
    if (showResult) return;
    setSelected(index);
    setShowResult(true);
    const isCorrect = index === current.correctIndex;
    if (isCorrect) setScore(s => s + 1);
    setAnswers(prev => [...prev, { questionIndex: currentIndex, selectedIndex: index, isCorrect }]);
  };

  const handleNext = () => {
    if (currentIndex < questions.length - 1) {
      setCurrentIndex(i => i + 1);
      setSelected(null);
      setShowResult(false);
    } else {
      onComplete(score + (selected === current.correctIndex ? 1 : 0), answers);
    }
  };

  const getOptionStyle = (index: number) => {
    if (!showResult) return styles.option;
    if (index === current.correctIndex) return [styles.option, styles.correct];
    if (index === selected) return [styles.option, styles.wrong];
    return [styles.option, styles.disabled];
  };

  return (
    <View style={styles.container}>
      <Text style={styles.progress}>Question {currentIndex + 1}/{questions.length}</Text>
      <LiquidGlass intensity="medium" style={styles.questionCard}>
        <Text style={styles.questionText}>{current.question}</Text>
      </LiquidGlass>
      <View style={styles.options}>
        {current.options.map((opt, i) => (
          <Pressable key={i} onPress={() => handleSelect(i)} disabled={showResult}>
            <LiquidGlass intensity="low" accentColor={showResult ? (i === current.correctIndex ? Colors.success : i === selected ? Colors.error : undefined) : undefined} style={getOptionStyle(i)}>
              <Text style={styles.optionText}>{opt}</Text>
            </LiquidGlass>
          </Pressable>
        ))}
      </View>
      {showResult && (
        <View>
          {current.explanation && <LiquidGlass intensity="low" style={styles.explanation}><Text style={styles.explanationText}>{current.explanation}</Text></LiquidGlass>}
          <Button title="Next" onPress={handleNext} variant="primary" />
        </View>
      )}
    </View>
  );
};

const styles = StyleSheet.create({
  container: { flex: 1, padding: 20 },
  progress: { color: Colors.text.secondary, fontSize: 14, fontWeight: "600", marginBottom: 16 },
  questionCard: { marginBottom: 20, padding: 20 },
  questionText: { color: Colors.text.primary, fontSize: 18, fontWeight: "600" },
  options: { gap: 12 },
  option: { padding: 16 },
  optionText: { color: Colors.text.primary, fontSize: 16 },
  correct: { borderColor: Colors.success },
  wrong: { borderColor: Colors.error },
  disabled: { opacity: 0.5 },
  explanation: { marginVertical: 16, padding: 16 },
  explanationText: { color: Colors.text.secondary, fontSize: 14 },
});
QZP

cat > src/components/features/NoteEditor.tsx << 'NED'
import React, { useState } from "react";
import { View, TextInput, StyleSheet } from "react-native";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { Button } from "@/components/ui/Button";
import { Colors } from "@/constants/colors";

export const NoteEditor: React.FC<{ initialTitle?: string; initialContent?: string; onSave: (title: string, content: string) => void }> = ({ initialTitle = "", initialContent = "", onSave }) => {
  const [title, setTitle] = useState(initialTitle);
  const [content, setContent] = useState(initialContent);

  return (
    <View style={styles.container}>
      <LiquidGlass intensity="low" style={styles.input}>
        <TextInput placeholder="Title" placeholderTextColor={Colors.text.tertiary} value={title} onChangeText={setTitle} style={styles.titleInput} />
      </LiquidGlass>
      <LiquidGlass intensity="low" style={[styles.input, styles.contentInput]}>
        <TextInput placeholder="Start writing..." placeholderTextColor={Colors.text.tertiary} value={content} onChangeText={setContent} multiline textAlignVertical="top" style={styles.contentInputField} />
      </LiquidGlass>
      <Button title="Save Note" onPress={() => onSave(title, content)} variant="primary" disabled={!title.trim()} />
    </View>
  );
};

const styles = StyleSheet.create({
  container: { flex: 1, padding: 20, gap: 16 },
  input: { padding: 0 },
  titleInput: { color: Colors.text.primary, fontSize: 20, fontWeight: "700", padding: 16 },
  contentInput: { flex: 1 },
  contentInputField: { color: Colors.text.primary, fontSize: 16, padding: 16, flex: 1, minHeight: 200 },
});
NED

cat > src/components/features/ChatBot.tsx << 'CHB'
import React, { useState, useRef } from "react";
import { View, Text, TextInput, ScrollView, Pressable, StyleSheet, KeyboardAvoidingView, Platform } from "react-native";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { Button } from "@/components/ui/Button";
import { Colors } from "@/constants/colors";
import { useMutation, useQuery } from "convex/react";
import { api } from "@convex/api";

export const ChatBot: React.FC<{ conversationId?: string; botType?: string }> = ({ conversationId, botType = "gemini" }) => {
  const [message, setMessage] = useState("");
  const [sending, setSending] = useState(false);
  const scrollRef = useRef<ScrollView>(null);

  const conversation = useQuery(api.botConversations.getById, conversationId ? { id: conversationId as any } : "skip");
  const addMessage = useMutation(api.botConversations.addMessage);
  const chatAction = useMutation(api.multiBotActions.chat);

  const handleSend = async () => {
    if (!message.trim() || !conversationId) return;
    setSending(true);
    const userMsg = message.trim();
    setMessage("");
    await addMessage({ id: conversationId as any, role: "user", content: userMsg });
    try {
      const history = conversation?.messages.map((m: any) => ({ role: m.role, content: m.content }));
      const response = await chatAction({ botType: botType as any, message: userMsg, history });
      await addMessage({ id: conversationId as any, role: "assistant", content: response });
    } catch (err) {
      await addMessage({ id: conversationId as any, role: "assistant", content: "Sorry, I encountered an error. Please try again." });
    } finally {
      setSending(false);
    }
  };

  return (
    <KeyboardAvoidingView behavior={Platform.OS === "ios" ? "padding" : "height"} style={styles.container}>
      <ScrollView ref={scrollRef} style={styles.messages} onContentSizeChange={() => scrollRef.current?.scrollToEnd({ animated: true })}>
        {conversation?.messages.map((msg: any, i: number) => (
          <View key={i} style={[styles.messageRow, msg.role === "user" ? styles.userRow : styles.botRow]}>
            <LiquidGlass intensity={msg.role === "user" ? "medium" : "low"} accentColor={msg.role === "user" ? Colors.accent.teal : undefined} style={[styles.messageBubble, msg.role === "user" ? styles.userBubble : styles.botBubble]}>
              <Text style={styles.messageText}>{msg.content}</Text>
            </LiquidGlass>
          </View>
        ))}
      </ScrollView>
      <View style={styles.inputArea}>
        <LiquidGlass intensity="low" style={styles.input}>
          <TextInput placeholder="Ask anything..." placeholderTextColor={Colors.text.tertiary} value={message} onChangeText={setMessage} style={styles.inputField} multiline />
        </LiquidGlass>
        <Button title="Send" onPress={handleSend} variant="primary" loading={sending} />
      </View>
    </KeyboardAvoidingView>
  );
};

const styles = StyleSheet.create({
  container: { flex: 1 },
  messages: { flex: 1, padding: 16 },
  messageRow: { marginBottom: 12 },
  userRow: { alignItems: "flex-end" },
  botRow: { alignItems: "flex-start" },
  messageBubble: { maxWidth: "80%", padding: 12 },
  userBubble: { borderBottomRightRadius: 4 },
  botBubble: { borderBottomLeftRadius: 4 },
  messageText: { color: Colors.text.primary, fontSize: 15, lineHeight: 22 },
  inputArea: { flexDirection: "row", padding: 12, gap: 8, alignItems: "flex-end" },
  input: { flex: 1 },
  inputField: { color: Colors.text.primary, fontSize: 16, padding: 12, maxHeight: 100 },
});
CHB

cat > src/components/features/PodcastPlayer.tsx << 'POD'
import React, { useState, useEffect } from "react";
import { View, Text, Pressable, StyleSheet } from "react-native";
import { Audio } from "expo-av";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { ProgressRing } from "@/components/ui/ProgressRing";
import { Colors } from "@/constants/colors";

export const PodcastPlayer: React.FC<{ audioBase64?: string }> = ({ audioBase64 }) => {
  const [sound, setSound] = useState<Audio.Sound | null>(null);
  const [isPlaying, setIsPlaying] = useState(false);
  const [position, setPosition] = useState(0);
  const [duration, setDuration] = useState(0);

  useEffect(() => { return sound ? () => { sound.unloadAsync(); } : undefined; }, [sound]);

  const playAudio = async () => {
    if (sound) { await sound.playAsync(); setIsPlaying(true); return; }
    if (!audioBase64) return;
    const { sound: newSound } = await Audio.Sound.createAsync(
      { uri: `data:audio/mp3;base64,${audioBase64}` },
      { shouldPlay: true },
      onPlaybackStatusUpdate
    );
    setSound(newSound);
    setIsPlaying(true);
  };

  const pauseAudio = async ()=> {
    if (sound) {
      await sound.pauseAsync();
      setIsPlaying(false);
    }
  };

  const onPlaybackStatusUpdate = (status: any) => {
    if (status.isLoaded) {
      setPosition(status.positionMillis);
      setDuration(status.durationMillis ?? 0);
    }
  };

  const progress = duration > 0 ? position / duration : 0;

  return (
    <LiquidGlass intensity="high" accentColor={Colors.accent.lavender}>
      <View style={styles.container}>
        <Text style={styles.title}>Study Podcast</Text>

        <View style={styles.player}>
          <ProgressRing progress={progress} size={120} color={Colors.accent.lavender}>
            <Text style={styles.time}>
              {Math.floor(position / 1000)}s
            </Text>
          </ProgressRing>

          <View style={styles.controls}>
            <Pressable onPress={() => sound?.setPositionAsync(Math.max(0, position - 10000))}>
              <SkipBack size={24} color={Colors.text.primary} />
            </Pressable>

            <Pressable onPress={isPlaying ? pauseAudio : playAudio}>
              <LiquidGlass intensity="high" accentColor={Colors.accent.lavender}>
                {isPlaying ? (
                  <Pause size={32} color={Colors.text.primary} />
                ) : (
                  <Play size={32} color={Colors.text.primary} />
                )}
              </LiquidGlass>
            </Pressable>

            <Pressable onPress={() => sound?.setPositionAsync(Math.min(duration, position + 10000))}>
              <SkipForward size={24} color={Colors.text.primary} />
            </Pressable>
          </View>
        </View>
      </View>
    </LiquidGlass>
  );
};

const styles = StyleSheet.create({
  container: {
    padding: 24,
    alignItems: "center",
  },
  title: {
    color: Colors.text.primary,
    fontSize: 18,
    fontWeight: "700",
    marginBottom: 20,
  },
  player: {
    alignItems: "center",
    gap: 20,
  },
  time: {
    color: Colors.text.primary,
    fontSize: 16,
    fontWeight: "600",
  },
  controls: {
    flexDirection: "row",
    alignItems: "center",
    gap: 24,
  },
});

import React from "react";
import { View, Text, Pressable, StyleSheet } from "react-native";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { Colors } from "@/constants/colors";

const BOTS = [
  { id: "gemini", name: "Gemini", desc: "Creative & fast", color: Colors.accent.sky },
  { id: "perplexity", name: "Perplexity", desc: "Web sources", color: Colors.accent.gold },
  { id: "claude", name: "Claude", desc: "Deep reasoning", color: Colors.accent.rose },
];

export const BotSelector: React.FC<{
  selected: string;
  onSelect: (bot: string) => void;
}> = ({ selected, onSelect }) => (
  <View style={styles.container}>
    {BOTS.map((bot) => (
      <Pressable key={bot.id} onPress={() => onSelect(bot.id)}>
        <LiquidGlass
          intensity={selected === bot.id ? "high" : "low"}
          accentColor={selected === bot.id ? bot.color : undefined}
          borderGlow={selected === bot.id}
          style={styles.bot}
        >
          <Text style={[styles.name, selected === bot.id && { color: bot.color }]}>
            {bot.name}
          </Text>
          <Text style={styles.desc}>{bot.desc}</Text>
        </LiquidGlass>
      </Pressable>
    ))}
  </View>
);

const styles = StyleSheet.create({
  container: {
    flexDirection: "row",
    gap: 8,
    padding: 16,
  },
  bot: {
    flex: 1,
    padding: 12,
    alignItems: "center",
  },
  name: {
    color: Colors.text.primary,
    fontSize: 14,
    fontWeight: "700",
  },
  desc: {
    color: Colors.text.tertiary,
    fontSize: 11,
    marginTop: 4,
  },
});

import React from "react";
import { View, Text, StyleSheet } from "react-native";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { Colors } from "@/constants/colors";
import { useQuotaManager } from "@/hooks/useQuotaManager";

export const QuotaIndicator: React.FC = () => {
  const { quotas } = useQuotaManager();

  return (
    <LiquidGlass intensity="low" style={styles.container}>
      <Text style={styles.title}>API Quotas</Text>
      {Object.entries(quotas).map(([key, value]) => (
        <View key={key} style={styles.row}>
          <Text style={styles.label}>{key}</Text>
          <View style={styles.bar}>
            <View
              style={[
                styles.fill,
                {
                  width: `${(value.used / value.limit) * 100}%`,
                  backgroundColor:
                    value.used / value.limit > 0.8 ? Colors.error : Colors.accent.teal,
                },
              ]}
            />
          </View>
          <Text style={styles.value}>
            {value.used}/{value.limit}
          </Text>
        </View>
      ))}
    </LiquidGlass>
  );
};

const styles = StyleSheet.create({
  container: {
    padding: 16,
    margin: 16,
  },
  title: {
    color: Colors.text.primary,
    fontSize: 16,
    fontWeight: "700",
    marginBottom: 12,
  },
  row: {
    flexDirection: "row",
    alignItems: "center",
    marginBottom: 8,
    gap: 8,
  },
  label: {
    color: Colors.text.secondary,
    fontSize: 12,
    width: 80,
  },
  bar: {
    flex: 1,
    height: 6,
    backgroundColor: "rgba(255,255,255,0.1)",
    borderRadius: 3,
    overflow: "hidden",
  },
  fill: {
    height: "100%",
    borderRadius: 3,
  },
  value: {
    color: Colors.text.tertiary,
    fontSize: 11,
    width: 50,
    textAlign: "right",
  },
});

import React from "react";
import { View, Text, StyleSheet } from "react-native";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { Colors } from "@/constants/colors";

interface Node {
  id: string;
  text: string;
  x: number;
  y: number;
  children?: Node[];
}

export const MindMap: React.FC<{ data: Node }> = ({ data }) => {
  const renderNode = (node: Node, isRoot = false) => (
    <View
      key={node.id}
      style={[
        styles.nodeContainer,
        { left: node.x, top: node.y },
      ]}
    >
      <LiquidGlass
        intensity={isRoot ? "high" : "medium"}
        accentColor={isRoot ? Colors.accent.teal : undefined}
      >
        <Text style={[styles.nodeText, isRoot && styles.rootText]}>{node.text}</Text>
      </LiquidGlass>

      {node.children?.map((child) => renderNode(child))}
    </View>
  );

  return (
    <View style={styles.container}>
      {renderNode(data, true)}
    </View>
  );
};

const styles = StyleSheet.create({
  container: {
    flex: 1,
    position: "relative",
  },
  nodeContainer: {
    position: "absolute",
    alignItems: "center",
  },
  nodeText: {
    color: Colors.text.primary,
    fontSize: 14,
    padding: 12,
  },
  rootText: {
    fontSize: 18,
    fontWeight: "700",
  },
});


import React, { useState } from "react";
import { View, TextInput, StyleSheet } from "react-native";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { Button } from "@/components/ui/Button";
import { Colors } from "@/constants/colors";

const COLORS = [
  Colors.accent.teal,
  Colors.accent.coral,
  Colors.accent.sky,
  Colors.accent.mint,
  Colors.accent.gold,
  Colors.accent.lavender,
];

export const CreateSubject: React.FC<{ onCreate: (name: string, color: string) => void }> = ({
  onCreate,
}) => {
  const [name, setName] = useState("");
  const [selectedColor, setSelectedColor] = useState(COLORS[0]);

  return (
    <View style={styles.container}>
      <TextInput
        placeholder="Subject name"
        placeholderTextColor={Colors.text.tertiary}
        value={name}
        onChangeText={setName}
        style={styles.input}
      />

      <View style={styles.colors}>
        {COLORS.map((color) => (
          <View
            key={color}
            style={[
              styles.colorDot,
              { backgroundColor: color },
              selectedColor === color && styles.selected,
            ]}
          />
        ))}
      </View>

      <Button
        title="Create"
        onPress={() => {
          if (name.trim()) onCreate(name.trim(), selectedColor);
        }}
        variant="primary"
      />
    </View>
  );
};

const styles = StyleSheet.create({
  container: {
    padding: 20,
    gap: 16,
  },
  input: {
    color: Colors.text.primary,
    fontSize: 18,
    borderBottomWidth: 1,
    borderBottomColor: Colors.glass.border,
    paddingVertical: 12,
  },
  colors: {
    flexDirection: "row",
    gap: 12,
    justifyContent: "center",
  },
  colorDot: {
    width: 32,
    height: 32,
    borderRadius: 16,
  },
  selected: {
    borderWidth: 2,
    borderColor: Colors.text.primary,
  },
});

POD


