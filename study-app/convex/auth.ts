import { v } from "convex/values";
import { query } from "./_generated/server";

const LOCAL_GUEST_ID = "local-guest";

export const getUserByClerkId = query({
  args: { clerkId: v.string() },
  handler: async (ctx, args) => {
    return await ctx.db
      .query("users")
      .withIndex("by_clerkId", (q) => q.eq("clerkId", args.clerkId))
      .unique();
  },
});

export async function getLocalUser(ctx: any) {
  const identity = typeof ctx.auth?.getUserIdentity === "function" ? await ctx.auth.getUserIdentity() : null;
  const clerkId = identity?.subject ?? LOCAL_GUEST_ID;
  let user = await ctx.db.query("users").withIndex("by_clerkId", (q) => q.eq("clerkId", clerkId)).unique();
  if (user) return user;

  return await ctx.db.insert("users", {
    clerkId,
    email: identity?.email ?? "guest@study-app.local",
    name: identity?.name ?? "Guest Student",
    avatarUrl: undefined,
    dailyGoal: 60,
    streak: 0,
    lastStudyDate: undefined,
    createdAt: Date.now(),
  });
}
