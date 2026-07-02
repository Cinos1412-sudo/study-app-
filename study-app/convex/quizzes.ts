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
