import { v } from "convex/values";
import { query, mutation } from "./_generated/server";

export const list = query({
  args: {},
  handler: async (ctx) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return [];
    const user = await ctx.db.query("users").withIndex("by_clerkId", (q) => q.eq("clerkId", identity.subject)).unique();
    if (!user) return [];
    return await ctx.db.query("notifications").withIndex("by_userId_createdAt", (q) => q.eq("userId", user._id)).order("desc").collect();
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
