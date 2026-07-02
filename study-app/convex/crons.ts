import { cronJobs } from "convex/server";

const crons = cronJobs();

// Crons are not yet configured with actions
// TODO: Create internal actions to handle notification creation for scheduled jobs

export default crons;
