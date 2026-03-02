"use client";

import { useEffect } from "react";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { createClient } from "@/lib/supabase/client";
import { todayDateString } from "@/lib/utils/dates";

export function usePrayerStreak(userId: string | null) {
  const supabase = createClient();

  return useQuery<number>({
    queryKey: ["prayer-streak", userId],
    queryFn: async () => {
      if (!userId) return 0;
      const { data } = await supabase.rpc("get_prayer_streak", { p_user_id: userId });
      return (data as number) ?? 0;
    },
    enabled: !!userId,
  });
}

export function useCouplePrayerDays(coupleId: string | null) {
  const supabase = createClient();

  return useQuery<number>({
    queryKey: ["couple-prayer-days", coupleId],
    queryFn: async () => {
      if (!coupleId) return 0;
      const { data } = await supabase.rpc("get_couple_prayer_days_this_week", {
        p_couple_id: coupleId,
      });
      return (data as number) ?? 0;
    },
    enabled: !!coupleId,
  });
}

export function useHasPrayedToday(userId: string | null) {
  const supabase = createClient();
  const queryClient = useQueryClient();
  const today = todayDateString();

  const query = useQuery<boolean>({
    queryKey: ["prayed-today", userId, today],
    queryFn: async () => {
      if (!userId) return false;
      const { count } = await supabase
        .from("prayer_completions")
        .select("id", { count: "exact", head: true })
        .eq("user_id", userId)
        .eq("prayer_type", "saint")
        .gte("completed_at", today);
      return (count ?? 0) > 0;
    },
    enabled: !!userId,
  });

  useEffect(() => {
    if (!userId) return;
    const channel = supabase
      .channel("prayer-completions-realtime")
      .on(
        "postgres_changes",
        { event: "INSERT", schema: "public", table: "prayer_completions", filter: `user_id=eq.${userId}` },
        () => {
          queryClient.invalidateQueries({ queryKey: ["prayed-today", userId] });
          queryClient.invalidateQueries({ queryKey: ["prayer-streak", userId] });
        }
      )
      .subscribe();
    return () => { supabase.removeChannel(channel); };
  }, [userId, supabase, queryClient]);

  return query;
}
