/* eslint-disable */
/**
 * Generated `api` utility.
 *
 * THIS CODE IS AUTOMATICALLY GENERATED.
 *
 * To regenerate, run `npx convex dev`.
 * @module
 */

import type * as auth from "../auth.js";
import type * as botConversations from "../botConversations.js";
import type * as crons from "../crons.js";
import type * as documentProcessor from "../documentProcessor.js";
import type * as elevenLabsActions from "../elevenLabsActions.js";
import type * as flashcards from "../flashcards.js";
import type * as geminiActions from "../geminiActions.js";
import type * as multiBotActions from "../multiBotActions.js";
import type * as notes from "../notes.js";
import type * as notifications from "../notifications.js";
import type * as quizzes from "../quizzes.js";
import type * as studySessions from "../studySessions.js";
import type * as subjects from "../subjects.js";
import type * as users from "../users.js";

import type {
  ApiFromModules,
  FilterApi,
  FunctionReference,
} from "convex/server";

declare const fullApi: ApiFromModules<{
  auth: typeof auth;
  botConversations: typeof botConversations;
  crons: typeof crons;
  documentProcessor: typeof documentProcessor;
  elevenLabsActions: typeof elevenLabsActions;
  flashcards: typeof flashcards;
  geminiActions: typeof geminiActions;
  multiBotActions: typeof multiBotActions;
  notes: typeof notes;
  notifications: typeof notifications;
  quizzes: typeof quizzes;
  studySessions: typeof studySessions;
  subjects: typeof subjects;
  users: typeof users;
}>;

/**
 * A utility for referencing Convex functions in your app's public API.
 *
 * Usage:
 * ```js
 * const myFunctionReference = api.myModule.myFunction;
 * ```
 */
export declare const api: FilterApi<
  typeof fullApi,
  FunctionReference<any, "public">
>;

/**
 * A utility for referencing Convex functions in your app's internal API.
 *
 * Usage:
 * ```js
 * const myFunctionReference = internal.myModule.myFunction;
 * ```
 */
export declare const internal: FilterApi<
  typeof fullApi,
  FunctionReference<any, "internal">
>;

export declare const components: {};
