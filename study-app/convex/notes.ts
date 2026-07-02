import { v } from "convex/values";
import { query, mutation } from "./_generated/server";
import { getLocalUser } from "./auth";

export const list = query({
  args: { subjectId: v.optional(v.id("subjects")) },
  handler: async (ctx, args) => {
    const user = await getLocalUser(ctx);
    if (args.subjectId) {
      return await ctx.db
        .query("notes")
        .withIndex("by_subjectId", (q) => q.eq("subjectId", args.subjectId))
        .collect();
    }
    return await ctx.db
      .query("notes")
      .withIndex("by_userId", (q) => q.eq("userId", user._id))
      .collect();
  },
});

export const create = mutation({
  args: {
    subjectId: v.optional(v.id("subjects")),
    title: v.string(),
    content: v.string(),
  },
  handler: async (ctx, args) => {
    const user = await getLocalUser(ctx);
    return await ctx.db.insert("notes", {
      userId: user._id,
      subjectId: args.subjectId,
      title: args.title,
      content: args.content,
      tags: [],
      isPinned: false,
      createdAt: Date.now(),
      updatedAt: Date.now(),
    });
  },
});

export const update = mutation({
  args: {
    id: v.id("notes"),
    title: v.optional(v.string()),
    content: v.optional(v.string()),
  },
  handler: async (ctx, args) => {
    const note = await ctx.db.get(args.id);
    if (!note) throw new Error("Note not found");
    return await ctx.db.patch(args.id, {
      title: args.title ?? note.title,
      content: args.content ?? note.content,
      updatedAt: Date.now(),
    });
  },
});

export const remove = mutation({
  args: { id: v.id("notes") },
  handler: async (ctx, args) => {
    await ctx.db.delete(args.id);
  },
});
