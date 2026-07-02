import { useState, useCallback } from "react";
import { QUOTAS } from "@/constants/config";

type QuotaValue = { daily: number; used: number } | { monthly: number; used: number };

export const useQuotaManager = () => {
  const [quotas, setQuotas] = useState<{ [key: string]: QuotaValue }>(QUOTAS);

  const useQuota = useCallback((service: keyof typeof QUOTAS) => {
    setQuotas((prev) => ({ ...prev, [service]: { ...prev[service], used: prev[service].used + 1 } }));
  }, []);

  const checkQuota = useCallback((service: keyof typeof QUOTAS) => {
    const quota = quotas[service];
    const limit = ("daily" in quota ? quota.daily : quota.monthly) as number;
    return quota.used < limit;
  }, [quotas]);

  return { quotas, useQuota, checkQuota };
};
