"use client";

import { useQuery } from "@tanstack/react-query";
import { createClient } from "@/lib/supabase/client";
import type { Saint } from "@/lib/types";

export function useSaint() {
  const supabase = createClient();
  const now = new Date();

  return useQuery<Saint | null>({
    queryKey: ["saint", `${now.getMonth() + 1}-${now.getDate()}`],
    queryFn: async () => {
      const { data } = await supabase
        .from("saints")
        .select("*")
        .eq("feast_month", now.getMonth() + 1)
        .eq("feast_day", now.getDate())
        .maybeSingle();
      return data as Saint | null;
    },
  });
}
