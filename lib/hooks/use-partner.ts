"use client";

import { useQuery } from "@tanstack/react-query";
import { createClient } from "@/lib/supabase/client";
import type { Profile } from "@/lib/types";

export function usePartner(userId: string | null, coupleId: string | null) {
  const supabase = createClient();

  return useQuery<Profile | null>({
    queryKey: ["partner", coupleId, userId],
    queryFn: async () => {
      if (!coupleId || !userId) return null;

      const { data: couple } = await supabase
        .from("couples")
        .select("partner1_id, partner2_id")
        .eq("id", coupleId)
        .single();

      if (!couple) return null;

      const partnerId =
        couple.partner1_id === userId
          ? couple.partner2_id
          : couple.partner1_id;

      if (!partnerId) return null;

      const { data: profile } = await supabase
        .from("profiles")
        .select("*")
        .eq("id", partnerId)
        .single();

      return (profile as Profile) ?? null;
    },
    enabled: !!coupleId && !!userId,
  });
}
