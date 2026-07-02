import { v } from "convex/values";
import { query, mutation } from "./_generated/server";
import { getLocalUser } from "./auth";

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
    const user = await getLocalUser(ctx);
    if (args.subjectId) {
      return await ctx.db.query("flashcards").withIndex("by_subjectId", (q) => q.eq("subjectId", args.subjectId)).collect();
    }
    return await ctx.db.query("flashcards").withIndex("by_userId", (q) => q.eq("userId", user._id)).collect();
  },
});

export const getDue = query({
  args: {},
  handler: async (ctx) => {
    const user = await getLocalUser(ctx);
    const now = Date.now();
    return await ctx.db.query("flashcards").withIndex("by_userId", (q) => q.eq("userId", user._id)).filter((q) => q.lt(q.field("nextReview"), now)).collect();
  },
});

export const create = mutation({
  args: { subjectId: v.optional(v.id("subjects")), front: v.string(), back: v.string() },
  handler: async (ctx, args) => {
    const user = await getLocalUser(ctx);
    return await ctx.db.insert("flashcards", {
      userId: user._1, subjectId: args.subjectId, front: args.front, back: args.back,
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
