import { useQuery } from "convex/react";
import { api } from "@convex/_generated/api";

export const useStudySession = () => {
  const todayStats = useQuery(api.studySessions.getTodayStats);
  return { todayStats: todayStats ?? { sessions: 0, minutes: 0 } };
};
