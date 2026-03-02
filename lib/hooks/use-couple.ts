"use client";

import { useCallback, useState } from "react";
import { useQueryClient } from "@tanstack/react-query";
import { createClient } from "@/lib/supabase/client";
import { S } from "@/lib/strings";

function generateInviteCode(): string {
  const chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
  let code = "";
  for (let i = 0; i < 6; i++) {
    code += chars[Math.floor(Math.random() * chars.length)];
  }
  return code;
}

export function useCouple(userId: string | undefined) {
  const supabase = createClient();
  const queryClient = useQueryClient();
  const [partnerJoined, setPartnerJoined] = useState(false);

  const createCouple = useCallback(async () => {
    if (!userId) return null;
    const code = generateInviteCode();
    const { data, error } = await supabase
      .from("couples")
      .insert({ invite_code: code, partner1_id: userId })
      .select()
      .single();
    if (error) throw error;

    await supabase
      .from("profiles")
      .update({ couple_id: data.id })
      .eq("id", userId);

    queryClient.invalidateQueries({ queryKey: ["auth", "profile"] });
    return data;
  }, [supabase, userId, queryClient]);

  const joinCouple = useCallback(
    async (code: string) => {
      if (!userId) return;
      const { error } = await supabase.rpc("join_couple", {
        p_invite_code: code.toUpperCase(),
        p_user_id: userId,
      });
      if (error) {
        if (error.message.includes("already") || error.code === "23505") {
          throw new Error(S.codeUsed);
        }
        throw new Error(S.invalidCode);
      }
      queryClient.invalidateQueries({ queryKey: ["auth", "profile"] });
    },
    [supabase, userId, queryClient]
  );

  const updateProfile = useCallback(
    async (name: string, gender: "M" | "F") => {
      if (!userId) return;
      await supabase
        .from("profiles")
        .update({ name, gender })
        .eq("id", userId);
      queryClient.invalidateQueries({ queryKey: ["auth", "profile"] });
    },
    [supabase, userId, queryClient]
  );

  const watchForPartner = useCallback(
    (coupleId: string) => {
      const channel = supabase
        .channel(`couple-${coupleId}`)
        .on(
          "postgres_changes",
          {
            event: "UPDATE",
            schema: "public",
            table: "couples",
            filter: `id=eq.${coupleId}`,
          },
          (payload) => {
            if (payload.new.partner2_id) {
              setPartnerJoined(true);
            }
          }
        )
        .subscribe();

      return () => {
        supabase.removeChannel(channel);
      };
    },
    [supabase]
  );

  return {
    createCouple,
    joinCouple,
    updateProfile,
    watchForPartner,
    partnerJoined,
  };
}
