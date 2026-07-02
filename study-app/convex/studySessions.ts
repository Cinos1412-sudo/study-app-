import { v } from "convex/values";
import { query, mutation } from "./_generated/server";
import { getLocalUser } from "./auth";

export const list = query({
  args: {},
  handler: async (ctx) => {
    const user = await getLocalUser(ctx);
    return await ctx.db.query("studySessions").withIndex("by_userId_startTime", (q) => q.eq("userId", user._id)).order("desc").collect();
  },
});

export const start = mutation({
  args: { subjectId: v.optional(v.id("subjects")), type: v.union(v.literal("focus"), v.literal("review"), v.literal("quiz"), v.literal("reading")) },
  handler: async (ctx, args) => {
    const user = await getLocalUser(ctx);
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
