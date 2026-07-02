import { v } from "convex/values";
import { query, mutation } from "./_generated/server";
import { getLocalUser } from "./auth";

export const list = query({
  args: {},
  handler: async (ctx) => {
    const user = await getLocalUser(ctx);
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
    const user = await getLocalUser(ctx);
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
