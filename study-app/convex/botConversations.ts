import { v } from "convex/values";
import { query, mutation } from "./_generated/server";
import { getLocalUser } from "./auth";

export const list = query({
  args: {},
  handler: async (ctx) => {
    const user = await getLocalUser(ctx);
    return await ctx.db.query("botConversations").withIndex("by_userId_updatedAt", (q) => q.eq("userId", user._id)).order("desc").collect();
  },
});

export const getById = query({
  args: { id: v.id("botConversations") },
  handler: async (ctx, args) => {
    return await ctx.db.get(args.id);
  },
});

export const create = mutation({
  args: { botType: v.union(v.literal("gemini"), v.literal("perplexity"), v.literal("claude")), title: v.string(), subjectId: v.optional(v.id("subjects")) },
  handler: async (ctx, args) => {
    const user = await getLocalUser(ctx);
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
