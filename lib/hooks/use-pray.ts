"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { createClient } from "@/lib/supabase/client";

export function usePray(userId: string | null, coupleId: string | null) {
  const supabase = createClient();
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async () => {
      if (!userId || !coupleId) return;
      await supabase.from("prayer_completions").insert({
        user_id: userId,
        couple_id: coupleId,
        prayer_type: "saint",
        prayer_ref: "saint_of_the_day",
      });
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["prayed-today", userId] });
      queryClient.invalidateQueries({ queryKey: ["prayer-streak", userId] });
      queryClient.invalidateQueries({ queryKey: ["couple-prayer-days", coupleId] });
    },
  });
}
