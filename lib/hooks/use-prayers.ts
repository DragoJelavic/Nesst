"use client";

import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { createClient } from "@/lib/supabase/client";
import type { Prayer } from "@/lib/types";

export function usePrayersByCategory(category: string) {
  const supabase = createClient();

  return useQuery<Prayer[]>({
    queryKey: ["prayers", category],
    queryFn: async () => {
      const { data } = await supabase
        .from("prayers")
        .select("*")
        .eq("category", category)
        .order("title");
      return (data ?? []) as Prayer[];
    },
  });
}

export function usePrayerSearch() {
  const supabase = createClient();
  const [query, setQuery] = useState("");

  const results = useQuery<Prayer[]>({
    queryKey: ["prayers", "search", query],
    queryFn: async () => {
      if (!query.trim()) return [];
      const { data } = await supabase
        .from("prayers")
        .select("*")
        .ilike("title", `%${query}%`)
        .limit(20);
      return (data ?? []) as Prayer[];
    },
    enabled: query.trim().length > 0,
  });

  return { query, setQuery, results: results.data ?? [], isSearching: results.isPending };
}

export function usePrayerById(id: string | null) {
  const supabase = createClient();

  return useQuery<Prayer | null>({
    queryKey: ["prayer", id],
    queryFn: async () => {
      if (!id) return null;
      const { data } = await supabase
        .from("prayers")
        .select("*")
        .eq("id", id)
        .maybeSingle();
      return data as Prayer | null;
    },
    enabled: !!id,
  });
}
