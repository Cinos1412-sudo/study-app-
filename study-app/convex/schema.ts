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
  }).index("by_userId", ["userId"]).index("by_startTime", ["startTime"]).index("by_userId_startTime", ["userId", "startTime"]),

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
  }).index("by_userId", ["userId"]).index("by_userId_updatedAt", ["userId", "updatedAt"]),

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
  }).index("by_userId", ["userId"]).index("by_scheduledAt", ["scheduledAt"]).index("by_userId_createdAt", ["userId", "createdAt"]),
});
