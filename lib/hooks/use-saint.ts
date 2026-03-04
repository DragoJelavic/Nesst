"use client";

import { useQuery } from "@tanstack/react-query";
import { addDays } from "date-fns";
import { createClient } from "@/lib/supabase/client";
import type { Saint } from "@/lib/types";

export function useSaint(offsetDays: number = 0) {
  const supabase = createClient();
  const target = addDays(new Date(), offsetDays);

  return useQuery<Saint | null>({
    queryKey: ["saint", `${target.getMonth() + 1}-${target.getDate()}`],
    queryFn: async () => {
      const { data } = await supabase
        .from("saints")
        .select("*")
        .eq("feast_month", target.getMonth() + 1)
        .eq("feast_day", target.getDate())
        .maybeSingle();
      return data as Saint | null;
    },
  });
}
